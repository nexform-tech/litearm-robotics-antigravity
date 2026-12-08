English | [简体中文](README.zh-CN.md)

This directory holds the simulation assets used by `run_sim.py`. All asset
trees are included so the simulation does not need a separate download.

| Path | Contents | License and provenance |
| --- | --- | --- |
| `litearm/` | LiteArm SE and LiteGrip MJCF, URDF, STL and GLB. | Copied from the NexForm LiteArm asset bundle. `PROVENANCE.json` records the reference URDF and mesh SHA-256 hashes. |
| `items/` | The 12 normalized MuJoCo item models. | Built from the SimReady packages in `../third_party/assets_simready/` (CC BY 4.0) and the procedural cookie packs. |
| `real/` | Table, belt, cardboard, aluminum, foil and studio HDRI textures. | CC0 1.0. Sources and modifications are recorded in `real/SOURCES.md`. |
| `meshes/`, `textures/` | Generated table, belt, tray and cookie geometry and textures. | Project files. |

## Verify the LiteArm bundle

```bash
cd assets/litearm
sha256sum -c SHA256SUMS
```

The manifest covers the MJCF, URDF, meshes, GLB and metadata.

## Rebuild the item models

The item models are already committed. To rebuild them from the SimReady
archives, install `usd-core` and run the builder from `examples/sorting/`:

```bash
uv run --offline --with usd-core --with numpy --with trimesh \
  --with pillow --with opencv-python-headless \
  -m conveyor_sorting.cli.build_item_assets
```

The builder reads `third_party/assets_simready/` and writes `assets/items/`.

## Assets not included

Model weights are not included. SAM 3, Qwen3.5-9B and GraspGen weights must be
downloaded from their upstream projects; see
[THIRD_PARTY_NOTICES.md](../../../THIRD_PARTY_NOTICES.md).
