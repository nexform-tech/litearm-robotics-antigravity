[English](README.md) | 简体中文

本目录放 `run_sim.py` 使用的仿真资产。所有资产树都随仓库提供，仿真不需要另外下载。

| 路径 | 内容 | 许可证与来源 |
| --- | --- | --- |
| `litearm/` | LiteArm SE 与 LiteGrip 的 MJCF、URDF、STL 和 GLB。 | 从 NexForm LiteArm 资产包复制。`PROVENANCE.json` 记录参考 URDF 和网格的 SHA-256。 |
| `items/` | 12 个归一化 MuJoCo 物品模型。 | 由 `../third_party/assets_simready/` 中的 SimReady 包（CC BY 4.0）和程序化饼干包生成。 |
| `real/` | 桌面、传送带、纸板、铝型材、锡箔和影棚 HDRI 贴图。 | CC0 1.0。来源和修改记录见 `real/SOURCES.md`。 |
| `meshes/`、`textures/` | 生成的桌面、传送带、料盒和饼干几何与贴图。 | 项目自有文件。 |

## 校验 LiteArm 资产包

```bash
cd assets/litearm
sha256sum -c SHA256SUMS
```

清单覆盖 MJCF、URDF、网格、GLB 和元数据。

## 重新生成物品模型

物品模型已经提交。若要从 SimReady 压缩包重新生成，安装 `usd-core`，在
`examples/sorting/` 下运行：

```bash
uv run --offline --with usd-core --with numpy --with trimesh \
  --with pillow --with opencv-python-headless \
  -m conveyor_sorting.cli.build_item_assets
```

生成器读取 `third_party/assets_simready/`，写入 `assets/items/`。

## 不包含的资产

仓库不包含模型权重。SAM 3、Qwen3.5-9B 和 GraspGen 权重需从各自上游下载，见
[THIRD_PARTY_NOTICES.zh-CN.md](../../../THIRD_PARTY_NOTICES.zh-CN.md)。
