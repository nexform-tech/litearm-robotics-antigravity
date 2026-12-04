English | [简体中文](README.zh-CN.md)

This repository is the public reference for running LiteArm SE and LiteGrip
sorting with the Antigravity Robotics plugin. It ships the plugin and two SDK
snapshots at reviewed commits, a sorting example whose perception and control
code is shared by simulation and hardware, and deployment files for one
workstation or a Jetson Thor split. The perception stack is SAM 3 for
segmentation, Qwen3.5-9B for open-vocabulary recognition and box routing, and
GraspGen for 6-DoF grasp poses.

## Repository layout

| Path | Contents |
| --- | --- |
| [`third_party/robotics-antigravity-plugin/`](third_party/robotics-antigravity-plugin/) | Robotics plugin snapshot at `0f640d8`, release v0.1.13. |
| [`sdk/litearm-python/`](sdk/litearm-python/) | LiteArm Python SDK snapshot at `5643e47`, version 2.1.0. |
| [`sdk/litegrip-python/`](sdk/litegrip-python/) | LiteGrip Python SDK snapshot at `6b5fdce`. |
| [`examples/sorting/`](examples/sorting/) | Shared perception and control code, the four service implementations, MuJoCo assets, `run_sim.py` and `run_real.py`. |
| [`deploy/local/`](deploy/local/) | Default single-machine deployment on one CUDA workstation. |
| [`deploy/jetson-thor/`](deploy/jetson-thor/) | Optional split deployment: D405, SAM 3, Qwen and GraspGen on Jetson Thor. |
| [`docs/media/`](docs/media/) | The two demo videos used below. |
| [`docs/`](docs/index.md) | Robotics plug-in architecture and setup notes. |
| `deps.lock.yaml` | Pinned snapshots, service images and model revisions for this release. |

## How the sorting loop works

The workstation runs the sorting controller, the LiteArm and LiteGrip drivers,
and four local HTTP services. The controller captures one RGB-D frame, asks
SAM 3 for item and box masks, asks Qwen3.5-9B to identify each item and choose a
box, and asks GraspGen for a grasp pose. It then executes the pick and place
with the SDKs.

| Endpoint | Service | Responsibility |
| --- | --- | --- |
| `127.0.0.1:8766` | Camera | D405 RGB-D frames from an independent process. |
| `127.0.0.1:8765` | SAM 3 | Segment items and sorting boxes. Runs with `SAM3_ENABLE_CAMERA=0`. |
| `127.0.0.1:8767` | Qwen3.5-9B | Recognize items and choose the target box. |
| `127.0.0.1:8768` | GraspGen | Generate 6-DoF grasp poses. |

The CLI keeps `--sam3-url`, `--camera-url`, `--qwen-url` and `--graspgen-url`
so a split deployment can point at another host. The defaults are
`127.0.0.1`; see [deploy/jetson-thor/README.md](deploy/jetson-thor/README.md)
for the Thor layout.

## Default single-machine deployment

The acceptance target is one Linux workstation with a CUDA GPU, with the D405,
the LiteArm SE and the LiteGrip all attached to that machine. Start the four
services, calibrate the workstation, run `--mode probe`, sort one item at low
speed, then sort multiple items into boxes.

Follow [deploy/local/README.md](deploy/local/README.md). It records the tested
driver, CUDA, model and memory measurements that are available for this
release, and states which values you must measure on your own workstation.

## Demo videos

### SAM 3 + Qwen + GraspGen autonomous tabletop item sorting

SAM 3 segments items, Qwen recognizes each item and selects a sorting box, and
GraspGen produces the grasp pose. LiteArm SE and LiteGrip execute the pick and
place.

[Watch / download MP4 (with audio)](docs/media/litearm_sorting_demo.mp4)

<img src="docs/media/litearm_sorting_demo.webp" alt="Real-machine sorting demo" width="360">

### MuJoCo conveyor sorting with labels facing up

A conveyor and sorting area are built in MuJoCo. Items whose label faces up are
recognized and sorted directly. Items whose label faces down are flipped,
inspected again, and then placed in the matching sorting area.

[Watch / download MP4](docs/media/sim_conveyor_sorting.mp4)

<img src="docs/media/sim_conveyor_sorting.webp" alt="Simulation conveyor sorting demo" width="720">

The real-machine video was recorded on the Jetson Thor split deployment, not on
the default single-machine workstation. The simulation video is H.264; the
real-machine copy in this repository was transcoded from HEVC to H.264 and
keeps its audio track.

## Simulation

The simulation entry point is [`examples/sorting/run_sim.py`](examples/sorting/run_sim.py).
The LiteArm model, the 12 item models, the CC0 textures and the original
SimReady archives are included under
[`examples/sorting/assets/`](examples/sorting/assets/) and
[`examples/sorting/third_party/assets_simready/`](examples/sorting/third_party/assets_simready/).
Verify the LiteArm and SimReady checksums with the commands in
[examples/sorting/README.md](examples/sorting/README.md). The simulation sends
MuJoCo frames to the SAM 3 service, so start SAM 3 first; the D405 camera is not
needed.

## Models and assets

Model weights are not redistributed. Download SAM 3 from
<https://github.com/facebookresearch/sam3> after requesting access, Qwen3.5-9B
from <https://huggingface.co/Qwen/Qwen3.5-9B>, and GraspGen from
<https://github.com/NVlabs/GraspGen>.

The simulation assets that are included use these terms: the SimReady item
archives are CC BY 4.0, the table, belt and studio textures are CC0 1.0, and the
LiteArm bundle records its upstream mesh hashes in `PROVENANCE.json`. See
[examples/sorting/assets/README.md](examples/sorting/assets/README.md) and
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Robotics plug-in package

The repository also keeps the `litearm_robotics_antigravity` Python package that
defines the plug-in interfaces, and its design notes. See
[docs/index.md](docs/index.md), [docs/architecture.md](docs/architecture.md) and
[docs/setup.md](docs/setup.md). The sorting example does not import that
package; it uses the Robotics plugin snapshot and the two SDK snapshots.

## Third-party code

The plugin and the two SDKs are source snapshots, each with its upstream
`LICENSE` file. Components that are not redistributed are listed in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## License

Apache-2.0. See [LICENSE](LICENSE).
