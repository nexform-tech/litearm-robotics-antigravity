[English](README.md) | 简体中文

# 适配 Google Antigravity 的 LiteArm 具身开发套件 (`litearm-robotics-antigravity`)

## 基于 Antigravity + Robotics 插件开展 LiteArm 机器人开发

本仓库是 **LiteArm**（`LiteArm SE` + `LiteGrip`）对
[Google Antigravity](https://antigravity.google/) 与
[Robotics 插件](https://github.com/google-deepmind/robotics-antigravity-plugin)
的适配仓库，用于展示如何使用 **Antigravity + Robotics 插件**进行 LiteArm
机械臂的仿真、真机调试与具身应用开发。

Robotics 插件将前沿的空间推理、多模态感知与代码生成能力直接接入实时机器人控制回路。
你可以让智能体编写控制器，先在 [MuJoCo](https://mujoco.org) 仿真环境中测试验证，再将同一套感知与控制代码部署到真实的
**LiteArm SE + LiteGrip** 机械臂上运行；也可以在没有真机硬件的情况下纯仿真开发。

<p align="center">
  <img src="third_party/robotics-antigravity-plugin/plugins/robotics/assets/infographic.png" alt="Robotics 插件闭环流程：接入、感知、规划、执行与验证，在 MuJoCo 仿真与真机上共用同一套控制器" width="100%" />
</p>

## 示例项目（Examples）

### LiteArm 自主物品分拣（SAM 3 + Qwen3.5-9B + GraspGen）

本仓库提供完整的 **LiteArm SE + LiteGrip** 自主分拣示例（[`examples/sorting/`](examples/sorting/)），
仿真与真机共用同一套感知、规划与控制代码，仅设备层与启动入口不同：

- **仿真（MuJoCo）**：在 MuJoCo 中搭建移动传送带与分拣区（`examples/sorting/run_sim.py`）。标签朝上的物品直接分割识别并分拣；标签朝下的物品会先翻面、重新识别，再放入对应分拣区。
- **真机（LiteArm SE + LiteGrip）**：通过 Intel RealSense D405 RGB-D 相机采集画面，结合 SAM 3 分割、Qwen3.5-9B 识别分箱与 GraspGen 6-DoF 抓取位姿生成（`examples/sorting/run_real.py`），驱动真机完成桌面物品自主分拣。*（下方真机视频录自 Jetson Thor 分机部署环境，仿真视频为 H.264 编码。）*

MuJoCo 仿真 | 真机部署（`LiteArm SE + LiteGrip`）
:---------: | :---------------------------------:
<img src="docs/media/sim_conveyor_sorting.webp" alt="LiteArm MuJoCo 传送带分拣仿真演示" width="420" /> | <img src="docs/media/litearm_sorting_demo.webp" alt="LiteArm SE + LiteGrip 真机桌面分拣演示" width="260" />
[查看 / 下载 MP4 原视频](docs/media/sim_conveyor_sorting.mp4) | [查看 / 下载 MP4 原视频（含音频）](docs/media/litearm_sorting_demo.mp4)

完整运行步骤、感知服务启动与相机/工位标定说明见：

- 分拣示例说明：[examples/sorting/README.zh-CN.md](examples/sorting/README.zh-CN.md)
- 默认单机部署（CUDA 工作站）：[deploy/local/README.zh-CN.md](deploy/local/README.zh-CN.md)
- Jetson Thor 分机部署：[deploy/jetson-thor/README.zh-CN.md](deploy/jetson-thor/README.zh-CN.md)

## 示例提示词（Example prompts）

在 Google Antigravity 中启用 Robotics 插件并打开本仓库（LiteArm 仿真模型位于 [`examples/sorting/assets/litearm/`](examples/sorting/assets/litearm/)）后，可以直接使用以下提示词进行开发与测试：

### 纯仿真（无需真机硬件）

*   *"Generate a pelican riding a bicycle simulation in MuJoCo."*
    （在 MuJoCo 中生成鹈鹕骑自行车的物理仿真。）
*   *"Create a MuJoCo grocery sorting task using a LiteArm SE arm with LiteGrip (`examples/sorting/assets/litearm/`). Scatter groceries of different shapes and sizes across a countertop, and have the LiteArm sort them into designated bins without crushing fragile items or knocking anything over. Include randomized layouts. Show me some example successful trajectories."*
    （使用 LiteArm SE + LiteGrip 创建 MuJoCo 桌面物品分拣任务，在桌面随机摆放不同形状尺寸的物品，让 LiteArm 将它们分拣到指定料盒中，不压碎易碎品也不碰倒周围物体，并展示成功轨迹。）
*   *"Build a realistic coffee shop scene in MuJoCo with bimanual LiteArm SE robot arms, espresso machine, cups, and serving counter. Program the LiteArm robots to pick up an empty cup, place it beneath the coffee dispenser, and deliver the finished drink onto a tray. All object movements must be driven by contact from the robots."*
    （在 MuJoCo 中搭建包含双臂 LiteArm SE 机械臂、咖啡机、杯子和吧台的咖啡店场景，编程让 LiteArm 抓取空杯放到出液口下方，再将做好的饮品送到托盘上，所有物体运动必须由机械臂接触驱动。）
*   *"In simulation, build my setup from these photos: one LiteArm SE arm with LiteGrip, a moving conveyor belt, packaged items, and sorting boxes. Use the LiteArm arm to pick each item off the moving belt—flipping label-down items to re-inspect them—and place it in the matching box. Test it across several runs and show me a video."*
    （根据照片在仿真中搭建我的工位：一台带 LiteGrip 夹爪的 LiteArm SE 机械臂、一条移动传送带、若干包装物品和分拣盒；让 LiteArm 从移动传送带上抓取物品——若标签朝下则先翻面复检——放入对应的分拣盒中，连续测试多次并生成演示视频。）

### 真机控制

*   *"Bring up my real LiteArm SE arm with LiteGrip and use it to pick up the blue marker from the table. Record a video."*
    （启动真机 LiteArm SE 和 LiteGrip，抓起桌上的蓝色记号笔并录制视频。）
*   *"Bring up my real LiteArm arm and use it to wave hi. Record a video."*
    （启动真机 LiteArm 机械臂执行挥手动作并录制视频。）
*   *"Bring up my real LiteArm arm and use it to place the pen several inches deep inside the tall box without touching the walls. Record a video."*
    （启动真机 LiteArm 机械臂，将笔垂直伸入高盒内数英寸并放下，全程不碰触盒壁，并录制视频。）

## 安装指南（Installation）

### 1. 安装 [Google Antigravity](https://antigravity.google/)

前往 [antigravity.google](https://antigravity.google/) 下载并安装最新版 Google Antigravity 客户端。

### 2. 安装 Robotics 插件

方式一：通过 `agy` CLI 直接安装上游 Robotics 插件：

```bash
agy plugin install https://github.com/google-deepmind/robotics-antigravity-plugin
```

方式二：使用本仓库固定快照手动安装到 Antigravity 本地插件目录，然后重启 Google Antigravity：

```bash
git clone https://github.com/nexform-tech/litearm-robotics-antigravity.git
cd litearm-robotics-antigravity
mkdir -p ~/.gemini/config/plugins
cp -r third_party/robotics-antigravity-plugin/plugins/* ~/.gemini/config/plugins/
```

也可以通过 [`npx`](https://docs.npmjs.com/cli/commands/npx) 按需安装单个 Skill：

```bash
npx skills add google-deepmind/robotics-antigravity-plugin
```

### 3. 安装 MuJoCo Skills 与配置 API Key

如果你是从 Google Antigravity Marketplace 安装的 **Robotics** 插件，7 个 [MuJoCo](https://mujoco.org) API Skill（`mujoco-python`、`mujoco-spec-editing`、`mujoco-rendering`、`mujoco-accelerated`、`mujoco-parity`、`mujoco-studio`、`mujoco-gui`）已随插件内置。

如果是从 GitHub 或本仓库快照安装，请从官方 [MuJoCo 仓库](https://github.com/google-deepmind/mujoco/tree/main/doc/skills) 安装 MuJoCo Skills：

```bash
npx skills add google-deepmind/mujoco
```

这些 Skill 同样随 `mujoco` Python 包分发在 `pathlib.Path(mujoco.__file__).parent / 'doc' / 'skills'` 目录中。

对于需要调用 Gemini 感知模型的 Skill，运行前请配置 `GEMINI_API_KEY` 环境变量：

```bash
export GEMINI_API_KEY="your-api-key"
```

### 4. 安装 LiteArm Python 环境与 SDK

推荐使用 **Python 3.12**（与 CI 一致；包最低要求 Python `>=3.10`）：

1. **安装仓库基础环境**（在仓库根目录执行）：

   ```bash
   python3.12 -m venv .venv
   source .venv/bin/activate
   pip install -e ".[test]"
   ```

2. **安装分拣示例依赖**（用于运行 MuJoCo 仿真与真机脚本）：

   ```bash
   cd examples/sorting
   pip install -r requirements.txt
   ```

3. **安装真机 LiteArm SE + LiteGrip SDK**（仅运行真机 `run_real.py` 时需要）：

   ```bash
   pip install -e ../../sdk/litearm-python
   pip install -e ../../sdk/litegrip-python
   ```

   真机设备适配还会导入随 Antigravity 客户端分发的设备运行时（`reaf`、`gdm_robotics`、`dm_env`、`etils`）。分拣示例中的 `conveyor_sorting/perception/rgb.py` 会按 `ROBOTICS_PLUGIN_DIR` → `~/.gemini/config/plugins/robotics` → 仓库内快照 `third_party/robotics-antigravity-plugin/plugins/robotics` 的顺序自动加载 Robotics 插件。

4. **启动感知服务与标定**（运行完整分拣示例时）：

   参考 [deploy/local/README.zh-CN.md](deploy/local/README.zh-CN.md)（单机 CUDA 工作站）或 [deploy/jetson-thor/README.zh-CN.md](deploy/jetson-thor/README.zh-CN.md)（Jetson Thor 分机部署），准备 SAM 3、Qwen3.5-9B 和 GraspGen 模型权重、启动本地 HTTP 服务，并完成 D405 相机与 LiteArm 工位标定。

## 仓库结构

| 路径 | 内容 |
| --- | --- |
| [`third_party/robotics-antigravity-plugin/`](third_party/robotics-antigravity-plugin/) | 固定提交的 Robotics 插件快照（`0f640d8`，版本 v0.1.13）。 |
| [`sdk/litearm-python/`](sdk/litearm-python/) | LiteArm Python SDK 快照（`5643e47`，版本 2.1.0）。 |
| [`sdk/litegrip-python/`](sdk/litegrip-python/) | LiteGrip Python SDK 快照（`6b5fdce`）。 |
| [`examples/sorting/`](examples/sorting/) | 仿真与真机共用的感知控制代码、四个 HTTP 服务实现、LiteArm/SimReady MuJoCo 资产、`run_sim.py` 与 `run_real.py`。 |
| [`deploy/local/`](deploy/local/) | 默认单机部署（一台 CUDA 工作站）。 |
| [`deploy/jetson-thor/`](deploy/jetson-thor/) | 可选分机部署：D405、SAM 3、Qwen3.5-9B 与 GraspGen 运行在 Jetson Thor。 |
| [`src/litearm_robotics_antigravity/`](src/litearm_robotics_antigravity/) | 定义插件接口的 `litearm_robotics_antigravity` Python 包框架。 |
| [`docs/`](docs/index.zh-CN.md) | Robotics 插件架构、环境配置文档，以及位于 [`docs/media/`](docs/media/) 的演示素材。 |
| `deps.lock.yaml` | 本版本固定的快照提交、服务镜像与模型版本。 |

## 模型、资产与第三方声明

本仓库不随附模型权重，请按上游许可自行获取：

- **SAM 3**：<https://github.com/facebookresearch/sam3>（需先申请访问权限）
- **Qwen3.5-9B**：<https://huggingface.co/Qwen/Qwen3.5-9B>
- **GraspGen**：<https://github.com/NVlabs/GraspGen>

仓库内置仿真资产许可：SimReady 物品压缩包遵循 CC BY 4.0，桌面/传送带/影棚贴图遵循 CC0 1.0，LiteArm 资产包在 `PROVENANCE.json` 中记录了上游网格哈希。详见 [examples/sorting/assets/README.zh-CN.md](examples/sorting/assets/README.zh-CN.md) 与 [THIRD_PARTY_NOTICES.zh-CN.md](THIRD_PARTY_NOTICES.zh-CN.md)。

## 真机安全提示

> [!WARNING]
> 运动中的机械臂可能造成人身伤害或设备损坏。请在机械臂旁全程看守，保持工作区域净空，并将急停或断电开关放在伸手可及的位置。你需对机械臂的安全运行负全责。

## 了解更多

- 上游 Robotics 插件：[google-deepmind/robotics-antigravity-plugin](https://github.com/google-deepmind/robotics-antigravity-plugin)
- Gemini Robotics 官方介绍与演示：[deepmind.google/models/gemini-robotics](https://deepmind.google/models/gemini-robotics/)
- 插件架构与接口说明：[docs/index.zh-CN.md](docs/index.zh-CN.md)、[docs/architecture.zh-CN.md](docs/architecture.zh-CN.md)、[docs/setup.zh-CN.md](docs/setup.zh-CN.md)

## 许可证

采用 Apache-2.0 许可证，见 [LICENSE](LICENSE)。随仓库提供的插件与 SDK 快照保留各自上游 `LICENSE` 文件；第三方模型与资产遵循 [THIRD_PARTY_NOTICES.zh-CN.md](THIRD_PARTY_NOTICES.zh-CN.md) 中列出的条款。
