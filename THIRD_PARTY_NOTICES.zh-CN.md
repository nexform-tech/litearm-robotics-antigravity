[English](THIRD_PARTY_NOTICES.md) | 简体中文

# 第三方声明

本仓库中的项目代码采用 Apache-2.0 许可证，见 [LICENSE](LICENSE)。本文件列出以固定源码
快照形式随仓库提供的上游代码，以及不随仓库分发的组件。

## 随仓库提供的源码快照

| 路径 | 上游 | 提交 | 许可证 |
| --- | --- | --- | --- |
| `third_party/robotics-antigravity-plugin/` | <https://github.com/google-deepmind/robotics-antigravity-plugin> | `0f640d86` | Apache-2.0 |
| `sdk/litearm-python/` | <https://github.com/nexform-tech/litearm-python> | `5643e477` | Apache-2.0 |
| `sdk/litegrip-python/` | <https://github.com/nexform-tech/litegrip-python> | `6b5fdce2` | Apache-2.0 |

每个快照保留上游 `LICENSE` 文件。不要直接修改快照内容；固定提交变化时整体替换目录。

## 随仓库提供的仿真资产

以下资产随仓库分发。复制时保留各自的署名文件。

| 路径 | 内容 | 许可证 |
| --- | --- | --- |
| `examples/sorting/assets/litearm/` | LiteArm SE 与 LiteGrip 的 MJCF、URDF、网格和 GLB。 | 项目资产包。`PROVENANCE.json` 记录上游参考和网格 SHA-256。 |
| `examples/sorting/assets/items/` | 12 个归一化 MuJoCo 物品模型。 | 由 SimReady 压缩包派生，CC BY 4.0。 |
| `examples/sorting/third_party/assets_simready/` | 十个 NVIDIA SimReady 食品压缩包。 | CC BY 4.0。每个压缩包内保留原始 `LICENSE.txt`。 |
| `examples/sorting/assets/real/` | 桌面、传送带、纸板、铝型材、锡箔和影棚 HDRI 贴图。 | CC0 1.0。来源见 `assets/real/SOURCES.md`。 |
| `examples/sorting/assets/meshes/`、`assets/textures/` | 生成的桌面、传送带、料盒和饼干几何。 | 项目自有文件。 |

SimReady 署名：食品物品包由 NVIDIA 以 SimReady 资产形式按 Creative Commons
Attribution 4.0 International 分发。压缩包未做修改。`assets/items/` 中的 MuJoCo 模型
是派生作品。

## 不随仓库分发的组件

仓库不包含模型权重、实验运行记录或现场标定结果。模型权重请从上游按其许可证获取。

| 组件 | 获取地址 | 说明 |
| --- | --- | --- |
| SAM 3 权重 | <https://github.com/facebookresearch/sam3> | 需要先向上游申请访问。 |
| Qwen3.5-9B | <https://huggingface.co/Qwen/Qwen3.5-9B> | 按上游模型许可证下载。 |
| GraspGen | <https://github.com/NVlabs/GraspGen> | 从上游构建或安装；仓库不含检查点。 |
| MuJoCo | <https://github.com/google-deepmind/mujoco> | 以 Python 包安装，Apache-2.0。 |
| i2rt | <https://github.com/i2rt-robotics/i2rt> | 仅 YAM 机械臂需要，LiteArm 示例不用。 |
| Antigravity 客户端 | <https://antigravity.google/download> | 从官方发行版安装。 |

## 演示视频

`docs/media/litearm_sorting_demo.mp4` 和 `docs/media/sim_conveyor_sorting.mp4` 由项目
作者录制，作为文档素材随仓库提供。真机视频录自 Jetson Thor 分机部署环境。

## 问题反馈

如果你认为本仓库中的某个文件侵犯了你的权利，请在
<https://github.com/nexform-tech/litearm-robotics-antigravity/issues> 提交 issue。
