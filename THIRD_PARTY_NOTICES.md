# Third-party notices

The project code in this repository is licensed under Apache-2.0. See
[LICENSE](LICENSE). This file lists the upstream code shipped as fixed source
snapshots and the components that are not redistributed.

## Vendored source snapshots

| Path | Upstream | Commit | License |
| --- | --- | --- | --- |
| `third_party/robotics-antigravity-plugin/` | <https://github.com/google-deepmind/robotics-antigravity-plugin> | `0f640d86` | Apache-2.0 |
| `sdk/litearm-python/` | <https://github.com/nexform-tech/litearm-python> | `5643e477` | Apache-2.0 |
| `sdk/litegrip-python/` | <https://github.com/nexform-tech/litegrip-python> | `6b5fdce2` | Apache-2.0 |

Each snapshot keeps its upstream `LICENSE` file. Do not edit a snapshot in
place; replace the whole tree when the pinned commit changes.

## Included simulation assets

These assets are redistributed with the repository. Keep their attribution
files with any copy.

| Path | Contents | License |
| --- | --- | --- |
| `examples/sorting/assets/litearm/` | LiteArm SE and LiteGrip MJCF, URDF, meshes and GLB. | Project asset bundle. `PROVENANCE.json` records the upstream reference and mesh SHA-256 values. |
| `examples/sorting/assets/items/` | 12 normalized MuJoCo item models. | Derived from the SimReady archives, CC BY 4.0. |
| `examples/sorting/third_party/assets_simready/` | Ten NVIDIA SimReady food archives. | CC BY 4.0. The original `LICENSE.txt` is inside each archive. |
| `examples/sorting/assets/real/` | Table, belt, cardboard, aluminum, foil and studio HDRI textures. | CC0 1.0. Sources are listed in `assets/real/SOURCES.md`. |
| `examples/sorting/assets/meshes/`, `assets/textures/` | Generated table, belt, tray and cookie geometry. | Project files. |

SimReady attribution: the food item packages are distributed by NVIDIA as
SimReady assets under Creative Commons Attribution 4.0 International. The
archives are unmodified. The MuJoCo models in `assets/items/` are derived
works.

## Components not redistributed

The repository does not contain model weights, experiment run outputs, or site
calibration results. Obtain the weights from their upstream sources under their
own terms.

| Component | Where to obtain it | Notes |
| --- | --- | --- |
| SAM 3 weights | <https://github.com/facebookresearch/sam3> | Access must be requested upstream. |
| Qwen3.5-9B | <https://huggingface.co/Qwen/Qwen3.5-9B> | Download under the upstream model license. |
| GraspGen | <https://github.com/NVlabs/GraspGen> | Build or install from upstream; the checkpoint is not included. |
| MuJoCo | <https://github.com/google-deepmind/mujoco> | Installed as a Python package; Apache-2.0. |
| i2rt | <https://github.com/i2rt-robotics/i2rt> | Only needed for the YAM arm, not the LiteArm example. |
| Antigravity client | <https://antigravity.google/download> | Installed from the official distribution. |

## Demo videos

`docs/media/litearm_sorting_demo.mp4` and
`docs/media/sim_conveyor_sorting.mp4` were recorded by the project authors and
are included as documentation. The real-machine video was recorded on the
Jetson Thor split deployment.

## Reporting

If you believe a file in this repository infringes your rights, open an issue
at <https://github.com/nexform-tech/litearm-robotics-antigravity/issues>.
