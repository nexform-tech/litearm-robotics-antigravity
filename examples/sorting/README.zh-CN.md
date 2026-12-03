[English](README.md) | 简体中文

本目录是分拣示例。同一套感知、控制器和场景代码在 MuJoCo 与工作站上运行，只有设备层和
入口不同。`run_sim.py` 驱动仿真，`run_real.py` 驱动 D405、LiteArm SE 和 LiteGrip。

## 目录

| 路径 | 内容 |
| --- | --- |
| `conveyor_sorting/perception/` | SAM 3、Qwen3.5-9B 和 GraspGen 的 HTTP 客户端、RGB-D 投影、物品与分拣箱检测。 |
| `conveyor_sorting/control/` | LiteArm 逆运动学和多物品分拣控制器。 |
| `conveyor_sorting/simulation/` | MuJoCo 场景搭建、物品目录和资产生成。 |
| `conveyor_sorting/cli/` | `sort_items_boxes_live.py`、`verify_multi_item_moving.py`、`configure_camera.py`、`calibrate_handeye_live.py` 和 `build_item_assets.py`。 |
| `litearm_sim2real/` | 标定、安全限位、抓取投放逻辑，以及仿真和真机设备适配。 |
| `services/` | 四个 HTTP 服务：相机、SAM 3、Qwen 和 GraspGen。 |
| `assets/` | LiteArm 模型、12 个物品模型、CC0 贴图和生成的网格。 |
| `third_party/assets_simready/` | 原始 SimReady 物品压缩包（CC BY 4.0）。 |
| `config/` | 物品目录、标签映射和分拣区定义。 |
| `hardware_config/d405/` | 标定文件模板和可打印的 ArUco 标定板。 |
| `tests/` | Qwen 路由和 GraspGen 位姿适配的离线测试。 |
| `run_sim.py` / `run_real.py` | 仿真和真机入口。 |

## 安装

使用 Python 3.12。以下命令在 `examples/sorting/` 下执行。

```bash
python3.12 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
```

真机路径还需要本仓库中的 LiteArm 和 LiteGrip SDK：

```bash
pip install -e ../../sdk/litearm-python
pip install -e ../../sdk/litegrip-python
```

真机设备适配会导入 Antigravity 设备运行时（`reaf`、`gdm_robotics`、`dm_env`、`etils`）。
运行 `run_real.py` 前先安装 Antigravity 客户端及其 Python 运行时；这些包不在本仓库中。
仿真入口只使用 MuJoCo。

## Robotics 插件查找

`conveyor_sorting/perception/rgb.py` 从 `rgb-object-localization` Skill 导入
`rgb_localization`。加载器按以下顺序查找：

1. 已设置的 `ROBOTICS_PLUGIN_DIR`。
2. `~/.gemini/config/plugins/robotics`。
3. 仓库内的 `third_party/robotics-antigravity-plugin/plugins/robotics`。

通过 Antigravity 安装插件，或直接使用仓库内快照时，不需要额外配置。

## 仿真

仿真资产已随仓库提供。先校验一次：

```bash
(cd assets/litearm && sha256sum -c SHA256SUMS)
(cd third_party/assets_simready && sha256sum -c SHA256SUMS)
```

仿真在 MuJoCo 中渲染传送带场景，并把渲染帧发送给 SAM 3 服务，因此先启动 SAM 3
（[deploy/local/README.zh-CN.md](../../deploy/local/README.zh-CN.md) 第 2 步）。不需要
D405 相机。SAM 3 不在 `127.0.0.1:8765` 时，把 `SAM3_SERVER_URL` 指向对应主机。

然后运行：

```bash
python run_sim.py
```

场景包含移动传送带和分拣区。标签朝上的物品直接分拣；标签朝下的物品先翻面、重新识别，
再放入对应分拣区。运行结果（视频和 JSON 报告）写入 `outputs/`。

## 真机

先启动四个服务，再标定工位。两步都在
[deploy/local/README.zh-CN.md](../../deploy/local/README.zh-CN.md) 中。标定完成后：

```bash
python run_real.py --mode probe
python run_real.py --mode real --go --max-items 1 --max-joint-speed 0.35
python run_real.py --mode real --go
```

`--mode probe` 只读取相机和感知服务，不使能电机。`--mode real` 需要同时传 `--go`。
先用单件和较低关节速度验证，再运行多件分箱。

服务地址默认是 `127.0.0.1`。分机部署时传入 `--camera-url`、`--sam3-url`、
`--qwen-url` 和 `--graspgen-url`，例如 `http://192.168.55.1:8765`。

## 标定模板

`hardware_config/d405/` 中是 `*.example.json` 模板。把需要的模板复制成不带
`.example` 的文件名再填写：

```bash
cd hardware_config/d405
cp camera_config.example.json camera_config.json
cp calib_extrinsics.example.json calib_extrinsics.json
```

然后按 [deploy/local/README.zh-CN.md](../../deploy/local/README.zh-CN.md) 执行标定命令。
示例外参是单位占位值，不能直接用于运动。

## 测试

```bash
python -m pytest tests/test_qwen_vlm_routing.py
```

`tests/test_graspgen_adapter.py` 还需要 MuJoCo 和物品资产。

## 服务

每个服务在 `services/` 下有自己的目录。启动方式和环境变量见
[`deploy/local/`](../../deploy/local/) 与
[`deploy/jetson-thor/`](../../deploy/jetson-thor/)。
