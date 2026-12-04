[English](README.md) | 简体中文

本仓库是使用 Antigravity Robotics 插件运行 LiteArm SE + LiteGrip 分拣的公开参考实现。
仓库以固定提交提供插件和两个 SDK 的源码快照，提供一套仿真与真机共用感知、控制代码的
分拣示例，以及单机部署和 Jetson Thor 分机部署文件。感知链路使用 SAM 3 做分割、
Qwen3.5-9B 做开放词表识别与分箱决策、GraspGen 生成 6-DoF 抓取位姿。

## 仓库结构

| 路径 | 内容 |
| --- | --- |
| [`third_party/robotics-antigravity-plugin/`](third_party/robotics-antigravity-plugin/) | Robotics 插件 `0f640d8` 快照，版本 v0.1.13。 |
| [`sdk/litearm-python/`](sdk/litearm-python/) | LiteArm Python SDK `5643e47` 快照，版本 2.1.0。 |
| [`sdk/litegrip-python/`](sdk/litegrip-python/) | LiteGrip Python SDK `6b5fdce` 快照。 |
| [`examples/sorting/`](examples/sorting/) | 共用的感知与控制代码、四个服务实现、MuJoCo 资产、`run_sim.py` 和 `run_real.py`。 |
| [`deploy/local/`](deploy/local/) | 默认单机部署，一台 CUDA 工作站。 |
| [`deploy/jetson-thor/`](deploy/jetson-thor/) | 可选分机部署：D405、SAM 3、Qwen 和 GraspGen 运行在 Jetson Thor。 |
| [`docs/media/`](docs/media/) | 下文使用的两段演示视频。 |
| [`docs/`](docs/index.zh-CN.md) | Robotics 插件的架构与安装说明。 |
| `deps.lock.yaml` | 本版本固定的快照、服务镜像和模型版本。 |

## 分拣回路

工作站运行分拣控制器、LiteArm 与 LiteGrip 驱动，以及四个本地 HTTP 服务。控制器采集
一帧 RGB-D 图像，向 SAM 3 请求物品和分拣箱掩码，让 Qwen3.5-9B 识别每个物品并选择
分拣箱，再让 GraspGen 生成抓取位姿，最后通过 SDK 执行抓取和投放。

| 本地端点 | 服务 | 职责 |
| --- | --- | --- |
| `127.0.0.1:8766` | 相机 | 独立进程提供 D405 RGB-D 图像。 |
| `127.0.0.1:8765` | SAM 3 | 分割物品和分拣箱，运行时设置 `SAM3_ENABLE_CAMERA=0`。 |
| `127.0.0.1:8767` | Qwen3.5-9B | 识别物品并选择目标箱。 |
| `127.0.0.1:8768` | GraspGen | 生成 6-DoF 抓取位姿。 |

CLI 保留 `--sam3-url`、`--camera-url`、`--qwen-url` 和 `--graspgen-url`，分机部署时
可以指向另一台主机。默认值为 `127.0.0.1`；Thor 布局见
[deploy/jetson-thor/README.zh-CN.md](deploy/jetson-thor/README.zh-CN.md)。

## 默认单机部署

验收环境是一台配有 CUDA GPU 的 Linux 工作站，D405、LiteArm SE 和 LiteGrip 都接到这台
机器。按“启动服务 → 工位标定 → `--mode probe` 预检 → 低速单件 → 多件分箱”的顺序执行。

具体步骤见 [deploy/local/README.zh-CN.md](deploy/local/README.zh-CN.md)。文档记录本版本
可用的实测驱动、CUDA、模型和显存数据，并说明哪些数值需要在你自己的工作站上测量。

## 示例视频

### SAM 3 + Qwen + GraspGen 自主桌面物品分拣

SAM 3 分割物品，Qwen 识别物品并选择分拣箱，GraspGen 生成抓取位姿。
LiteArm SE + LiteGrip 完成抓取和投放。

[查看 / 下载 MP4 原视频（含音频）](docs/media/litearm_sorting_demo.mp4)

<img src="docs/media/litearm_sorting_demo.webp" alt="真机桌面物品分拣演示" width="360">

### MuJoCo 传送带标签朝上分拣

在 MuJoCo 中搭建传送带和分拣区。标签朝上的物品直接识别分拣，
标签朝下的物品先翻面，再重新识别并放入对应分拣区。

[查看 / 下载 MP4 原视频](docs/media/sim_conveyor_sorting.mp4)

<img src="docs/media/sim_conveyor_sorting.webp" alt="MuJoCo 传送带分拣仿真演示" width="720">

真机视频录自 Jetson Thor 分机环境，不是在默认单机工作站上录制的。仿真视频为 H.264；
真机副本由 HEVC 转为 H.264，并保留音频轨。

## 仿真

仿真入口是 [`examples/sorting/run_sim.py`](examples/sorting/run_sim.py)。LiteArm 模型、
12 个物品模型、CC0 贴图和原始 SimReady 压缩包都随仓库提供，位于
[`examples/sorting/assets/`](examples/sorting/assets/) 和
[`examples/sorting/third_party/assets_simready/`](examples/sorting/third_party/assets_simready/)。
校验命令见 [examples/sorting/README.zh-CN.md](examples/sorting/README.zh-CN.md)。仿真把
MuJoCo 渲染帧发送给 SAM 3 服务，因此先启动 SAM 3；不需要 D405 相机。

## 模型与资产

仓库不随附模型权重。SAM 3 需先在 <https://github.com/facebookresearch/sam3> 申请访问后
下载；Qwen3.5-9B 从 <https://huggingface.co/Qwen/Qwen3.5-9B> 获取；GraspGen 从
<https://github.com/NVlabs/GraspGen> 获取。

仓库内仿真资产的许可如下：SimReady 物品压缩包为 CC BY 4.0，桌面、传送带和影棚贴图为
CC0 1.0，LiteArm 资产包在 `PROVENANCE.json` 中记录上游网格哈希。参见
[examples/sorting/assets/README.zh-CN.md](examples/sorting/assets/README.zh-CN.md) 和
[THIRD_PARTY_NOTICES.zh-CN.md](THIRD_PARTY_NOTICES.zh-CN.md)。

## Robotics 插件包

仓库同时保留定义插件接口的 `litearm_robotics_antigravity` Python 包及其设计说明，见
[docs/index.zh-CN.md](docs/index.zh-CN.md)、
[docs/architecture.zh-CN.md](docs/architecture.zh-CN.md) 和
[docs/setup.zh-CN.md](docs/setup.zh-CN.md)。分拣示例不导入该包，而是使用 Robotics
插件快照和两个 SDK 快照。

## 第三方代码

插件和两个 SDK 都是源码快照，各自保留上游 `LICENSE` 文件。不随仓库分发的组件列在
[THIRD_PARTY_NOTICES.zh-CN.md](THIRD_PARTY_NOTICES.zh-CN.md)。

## 许可证

Apache-2.0，见 [LICENSE](LICENSE)。
