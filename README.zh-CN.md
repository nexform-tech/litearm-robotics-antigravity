[English](README.md) | 简体中文

The Robotics plugin 把前沿的空间推理、多模态感知与代码生成带进 LiteArm 的实时机器人回路。这里是该插件的开源仓：对宿主应用暴露的接口、它所在的回路，以及用于评测它的装置。

# litearm-robotics-antigravity

## 状态

早期脚手架。当前仓库只有 Python 包、测试配置与仓库标准。下面描述的插件接口、感知与推理模块、评测装置都尚未实现，各自通过独立的 PR 落地。

## 它要做什么

| 能力 | 职责 |
| --- | --- |
| 空间推理 | 把场景（相机、点云、机器人状态）变成可执行的 spatial proposal，例如抓取位姿与接近方向。 |
| 多模态感知 | 把相机等传感器输入融合成推理层可查询的场景表示。 |
| 代码生成 | 通过类型化接口把 proposal 变成机器人命令，绝不用自由文本直接驱动硬件。 |
| 实时回路 | 在宿主控制回路里运行并带明确 deadline：模型结果超时就丢弃，不拖住运动。 |

所有触碰硬件的部分都在一个小的类型化边界之后：插件只提议，宿主负责决策与执行。正是这条边界让插件可以安全地跑在运动中的机械臂旁边。

## 安装

```bash
python3.12 -m venv .venv
. .venv/bin/activate
pip install -e ".[test]"
```

## 用法

```bash
pytest
ruff check .
```

插件入口尚未实现；设计形状记录在 `docs/architecture.zh-CN.md`。

## 文档

- [文档索引](docs/index.zh-CN.md)
- [架构](docs/architecture.zh-CN.md)
- [安装与验证](docs/setup.zh-CN.md)

## 许可证

Apache-2.0，见 [LICENSE](LICENSE)。

## 相关仓库

| 仓库 | 作用 |
| --- | --- |
| [litearm-python](https://github.com/nexform-tech/litearm-python) | 机械臂 Python SDK |
| [litearm-cpp](https://github.com/nexform-tech/litearm-cpp) | 机械臂 C++ SDK |
| [litearm-graspnet](https://github.com/nexform-tech/litearm-graspnet) | 抓取规划与执行 |
| [litearm-teleop-isomorphic](https://github.com/nexform-tech/litearm-teleop-isomorphic) | 主从同构遥操 |
