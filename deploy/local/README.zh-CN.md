[English](README.md) | 简体中文

这是默认单机部署：一台配有 CUDA GPU 的 Linux 工作站，D405、LiteArm SE 和 LiteGrip
都接到这台机器。分拣控制器和四个服务在同一台机器上运行。相机服务是独立进程，SAM 3
运行时设置 `SAM3_ENABLE_CAMERA=0`，避免 librealsense 和 CUDA 上下文共用进程。

## 1. 前置条件

- 带有 NVIDIA 驱动和 CUDA GPU 的 Linux。参考运行使用 Jetson Thor 分机部署；单机布局
  的验收目标是至少 24 GB 显存的工作站。
- Python 3.12 和 `git`。
- Intel RealSense D405 接 USB 3.2，LiteArm SE 接 USB CDC，LiteGrip 接 1 Mbit/s 的
  `can0`。
- SAM 3 权重（在 <https://github.com/facebookresearch/sam3> 申请访问）、Qwen3.5-9B
  权重和 GraspGen 检查点。三者都不在本仓库中。

### 参考实测数据

| 项目 | 数值 | 测量环境 |
| --- | --- | --- |
| D405 固件 | 5.15.1.55，1280x720@30，USB 3.2 | Thor 分机运行 |
| Qwen3.5-9B BF16 | 分配 17,956 MiB，保留 18,364 MiB | Thor 分机运行 |
| GraspGen `franka_panda` | 分配 466.4 MiB | Thor 分机运行 |
| Qwen 与 GraspGen 容器基础镜像 | `nvcr.io/nvidia/pytorch:26.05-py3`，CUDA 13.2 | `examples/sorting/services/` 中的 Dockerfile |
| 工作站 GPU 与驱动 | RTX 4060，驱动 580.178.04 | 构建工作站，不是已发布的运行环境 |

Qwen 是显存占用最大的服务，GraspGen 额外占用 466 MiB。四个服务共用一张 GPU 时的
合计峰值尚未测量；不要把两项相加当成实测峰值。在第 5 步用 `nvidia-smi` 记录你自己的
数值。

**不要**把相机服务并入 SAM 3 进程。在 Thor 上，`pyrealsense2` 与活跃 CUDA 上下文
同进程会死锁。

## 2. 启动服务

在仓库根目录执行。

```bash
python3.12 -m venv .venv-services
. .venv-services/bin/activate
pip install -r examples/sorting/requirements.txt
pip install pyrealsense2 "fastapi>=0.115" "uvicorn[standard]>=0.32"
```

把 SAM 3、Qwen 推理栈和 GraspGen 安装到同一环境，或安装到由 `QWEN_PYTHON` 和
`GRASPGEN_PYTHON` 指定的独立环境：

- SAM 3：按上游安装说明操作，然后设置 `SAM3_CHECKPOINT_PATH`。
- Qwen：`pip install "transformers>=4.57.0" accelerate qwen-vl-utils`。
- GraspGen：按 <https://github.com/NVlabs/GraspGen> 安装，并把 `GRASPGEN_CONFIG`
  指向 `graspgen_franka_panda.yml` 检查点配置。

SAM 3 和 GraspGen 的具体安装步骤取决于你选择的上游版本。服务代码已经验证；这两个上游
安装没有针对每个版本逐一验证。

复制环境模板并修改模型路径：

```bash
cd deploy/local
cp env.example .env
$EDITOR .env
cd ../..
```

启动四个服务：

```bash
bash deploy/local/start_services.sh
```

脚本用 Python 启动相机和 SAM 3，然后按 `USE_DOCKER=1` 用 Python 或预构建镜像启动
Qwen 和 GraspGen，并等待各健康检查端点。

| 端点 | 检查内容 |
| --- | --- |
| `http://127.0.0.1:8766/health` | 相机报告 D405 型号和序列号。 |
| `http://127.0.0.1:8765/health` | SAM 3 报告 `camera_connected: false`。 |
| `http://127.0.0.1:8767/health` | Qwen 报告模型路径和 dtype。 |
| `http://127.0.0.1:8768/health` | GraspGen 报告 `franka_panda`。 |

停止服务：`bash deploy/local/stop_services.sh`。

## 3. 工位标定

控制器从 `examples/sorting/hardware_config/d405/` 读取标定。仓库中的文件是模板；实测
文件不进入 Git。

先启动 CAN 总线：

```bash
sudo ip link set can0 type can bitrate 1000000
sudo ip link set can0 up
cat /sys/class/net/can0/operstate
```

复制模板，再用标定工具填写：

```bash
cd examples/sorting/hardware_config/d405
cp camera_config.example.json camera_config.json
cp calib_extrinsics.example.json calib_extrinsics.json
cd ../../..
```

在 `examples/sorting/` 下执行：

```bash
python -m conveyor_sorting.cli.configure_camera \
  --config-dir hardware_config/d405
python -m conveyor_sorting.cli.calibrate_handeye_live \
  --config-dir hardware_config/d405 --record-env
python -m conveyor_sorting.cli.calibrate_handeye_live \
  --config-dir hardware_config/d405 --apply
```

`--record-env` 在电机禁用状态下写入 `robot_home.json`、`mount_plane.json`、
`place_pose.json` 和桌面高度。`--apply` 求解相机到基座的变换并写入
`calib_extrinsics.json`。

确认 `calib_extrinsics.json` 中 `"extrinsics_calibrated": true`，且 `reproj_px` 合理。
**不要**用示例中的单位外参运行运动。

## 4. 无运动预检

在 `examples/sorting/` 下执行：

```bash
python run_real.py --mode probe
```

预检读取相机、运行 SAM 3、Qwen 和 GraspGen，并把标注图和报告写入
`outputs/sorting/<timestamp>/`。确认每个物品和分拣箱的轮廓位置正确后，再使能运动。

## 5. 低速单件

在工作区放置一个物品和两个分拣箱，运行：

```bash
python run_real.py --mode real --go \
  --max-items 1 --max-joint-speed 0.35 --speed-scale 0.8
```

查看报告中的夹爪力。抬升阶段夹持力持续低于 `--min-lift-force-n`（默认 5 N）时，控制器
会中止转运。抓取稳定后再提高速度。

## 6. 多件分箱

运行完整会话：

```bash
python run_real.py --mode real --go
```

默认规则把笔放入白色箱，把杯子、瓶子和小的容器放入棕色箱。使用 `--use-qwen` 开启开放
词表路由，用 `--sort-rule`、`--box-prompt` 或 `--box-desc` 覆盖目录。每次运行在
`outputs/sorting/` 下生成带时间戳的目录，包含分阶段耗时、标注帧、拼接图和 JSON 报告。

分机部署时，把四个 `--*-url` 选项指向 Thor 主机。参见
[../jetson-thor/README.zh-CN.md](../jetson-thor/README.zh-CN.md)。

## 故障排查

- **健康检查一直失败。** 查看 `outputs/services/<name>.log`，确认 `.env` 中的模型路径
  存在且可读。
- **`can0` 处于 down。** 重新执行两条 `ip link` 命令。接口未启动时 LiteGrip 无法打开。
- **急停后机械臂报故障。** 先清除一次锁存故障，再断电重启机械臂，然后运行真机会话。
- **桌面高度不对。** D405 没有红外投射器，纯色无纹理桌面深度不稳定。使用第 3 步测得的
  `--fixed-table-z`，不要用 `--auto-table-z`。
- **CUDA 或相机卡死。** 让相机服务保持独立进程，并保持 `SAM3_ENABLE_CAMERA=0`。
