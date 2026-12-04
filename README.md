English | [简体中文](README.zh-CN.md)

# LiteArm Robotics for Google Antigravity (`litearm-robotics-antigravity`)

## Advancing accessible robotics with LiteArm

This repository adapts **LiteArm** (`LiteArm SE` + `LiteGrip`) to
[Google Antigravity](https://antigravity.google/) and the
[Robotics plugin](https://github.com/google-deepmind/robotics-antigravity-plugin).
It provides the pinned plugin and LiteArm/LiteGrip SDK snapshots, LiteArm MJCF/URDF
simulation assets, and end-to-end examples showing how to use **Antigravity + the
Robotics plugin** for robot development.

The Robotics plugin brings frontier spatial reasoning, multimodal perception,
and code generation directly into the real-time robot loop. Your agent writes
the controller, tests it in [MuJoCo](https://mujoco.org) simulation, and runs
the same perception and control code on a real **LiteArm SE + LiteGrip** arm.
You can also work in simulation only, with no robot hardware.

<p align="center">
  <img src="third_party/robotics-antigravity-plugin/plugins/robotics/assets/infographic.png" alt="Robotics plugin loop: bring up, perceive, plan, act, and verify, with the same controller in MuJoCo simulation and on the real LiteArm robot" width="100%" />
</p>

## Examples

### LiteArm autonomous item sorting (SAM 3 + Qwen3.5-9B + GraspGen)

A **LiteArm SE** arm equipped with a **LiteGrip** gripper shares the same
perception and control stack across MuJoCo simulation and real hardware
(`examples/sorting/`):

- **Simulation (MuJoCo)**: Builds a moving conveyor belt and sorting zones in
  MuJoCo (`examples/sorting/run_sim.py`). Items whose label faces up are
  segmented and sorted directly; items whose label faces down are flipped,
  re-inspected, and placed into the matching bin.
- **Real robot**: Uses an Intel RealSense D405 RGB-D camera, SAM 3, Qwen3.5-9B,
  and GraspGen (`examples/sorting/run_real.py`) to pick and place tabletop
  items into sorting boxes. *(The real-machine video below was recorded on the
  Jetson Thor split deployment; the simulation video is H.264.)*

Simulation (MuJoCo) | Real robot (`LiteArm SE + LiteGrip`)
:-----------------: | :----------------------------------:
<img src="docs/media/sim_conveyor_sorting.webp" alt="LiteArm conveyor sorting in MuJoCo simulation" width="420" /> | <img src="docs/media/litearm_sorting_demo.webp" alt="LiteArm SE + LiteGrip tabletop sorting on a real robot" width="260" />
[Watch / download MP4](docs/media/sim_conveyor_sorting.mp4) | [Watch / download MP4 (with audio)](docs/media/litearm_sorting_demo.mp4)

For full instructions on running the sorting example, perception services, and
hardware calibration:

- Example guide: [examples/sorting/README.md](examples/sorting/README.md)
- Single-machine workstation deployment: [deploy/local/README.md](deploy/local/README.md)
- Jetson Thor split deployment: [deploy/jetson-thor/README.md](deploy/jetson-thor/README.md)

## Example prompts

Use these prompts in Google Antigravity with the Robotics plugin enabled (and the
LiteArm assets under [`examples/sorting/assets/litearm/`](examples/sorting/assets/litearm/)):

### Simulation only (no robot needed)

*   *"Generate a pelican riding a bicycle simulation in MuJoCo."*
*   *"Create a MuJoCo grocery sorting task using a LiteArm SE arm with LiteGrip
    (`examples/sorting/assets/litearm/`). Scatter groceries of different shapes
    and sizes across a countertop, and have the LiteArm sort them into
    designated bins without crushing fragile items or knocking anything over.
    Include randomized layouts. Show me some example successful trajectories."*
*   *"Build a realistic coffee shop scene in MuJoCo with bimanual LiteArm SE
    robot arms, espresso machine, cups, and serving counter. Program the LiteArm
    robots to pick up an empty cup, place it beneath the coffee dispenser, and
    deliver the finished drink onto a tray. All object movements must be driven
    by contact from the robots."*
*   *"In simulation, build my setup from these photos: one LiteArm SE arm with
    LiteGrip, a moving conveyor belt, packaged items, and sorting boxes. Use the
    LiteArm arm to pick each item off the moving belt—flipping label-down items
    to re-inspect them—and place it in the matching box. Test it across several
    runs and show me a video."*

### Real robot

*   *"Bring up my real LiteArm SE arm with LiteGrip and use it to pick up the
    blue marker from the table. Record a video."*
*   *"Bring up my real LiteArm arm and use it to wave hi. Record a video."*
*   *"Bring up my real LiteArm arm and use it to place the pen several inches
    deep inside the tall box without touching the walls. Record a video."*

## Installation

### 1. Install [Google Antigravity](https://antigravity.google/)

Download and install the latest version of Google Antigravity from
[antigravity.google](https://antigravity.google/).

### 2. Install the Robotics plugin

Install the upstream Robotics plugin directly with `agy`:

```bash
agy plugin install https://github.com/google-deepmind/robotics-antigravity-plugin
```

Or install the pinned plugin snapshot bundled in this repository by copying it
into your local Antigravity plugins directory and restarting Google Antigravity:

```bash
git clone https://github.com/nexform-tech/litearm-robotics-antigravity.git
cd litearm-robotics-antigravity
mkdir -p ~/.gemini/config/plugins
cp -r third_party/robotics-antigravity-plugin/plugins/* ~/.gemini/config/plugins/
```

You can also install individual skills via [`npx`](https://docs.npmjs.com/cli/commands/npx):

```bash
npx skills add google-deepmind/robotics-antigravity-plugin
```

### 3. Install MuJoCo skills & API key

If you install the **Robotics** plugin from the Google Antigravity Marketplace,
the seven [MuJoCo](https://mujoco.org) API skills (`mujoco-python`,
`mujoco-spec-editing`, `mujoco-rendering`, `mujoco-accelerated`,
`mujoco-parity`, `mujoco-studio`, and `mujoco-gui`) are already bundled.

If you install from GitHub or this snapshot, install the MuJoCo skills from the
canonical
[MuJoCo repository](https://github.com/google-deepmind/mujoco/tree/main/doc/skills):

```bash
npx skills add google-deepmind/mujoco
```

The same skills also ship inside the `mujoco` Python package at
`pathlib.Path(mujoco.__file__).parent / 'doc' / 'skills'`.

For skills that call Gemini perception models, set `GEMINI_API_KEY` in your
environment before running:

```bash
export GEMINI_API_KEY="your-api-key"
```

### 4. Set up the LiteArm Python environment & SDKs

Use **Python 3.12** (tested in CI; package requires `>=3.10`):

1. **Repository Python environment** (from the repository root):

   ```bash
   python3.12 -m venv .venv
   source .venv/bin/activate
   pip install -e ".[test]"
   ```

2. **Sorting example dependencies** (for MuJoCo simulation and real-machine scripts):

   ```bash
   cd examples/sorting
   pip install -r requirements.txt
   ```

3. **Real LiteArm SE + LiteGrip hardware SDKs** (only required for `run_real.py`):

   ```bash
   pip install -e ../../sdk/litearm-python
   pip install -e ../../sdk/litegrip-python
   ```

   The real-device adapter also imports the Antigravity device runtime (`reaf`,
   `gdm_robotics`, `dm_env`, `etils`) installed with the Antigravity client.
   `examples/sorting/conveyor_sorting/perception/rgb.py` automatically resolves
   the Robotics plugin from `ROBOTICS_PLUGIN_DIR`,
   `~/.gemini/config/plugins/robotics`, or the in-repo snapshot
   `third_party/robotics-antigravity-plugin/plugins/robotics`.

4. **Perception services & calibration** (for the sorting example):

   Follow [deploy/local/README.md](deploy/local/README.md) (single CUDA
   workstation) or [deploy/jetson-thor/README.md](deploy/jetson-thor/README.md)
   (split deployment) to install weights for SAM 3, Qwen3.5-9B, and GraspGen,
   start the HTTP services, and calibrate the D405 camera and LiteArm workspace.

## Repository layout

| Path | Contents |
| --- | --- |
| [`third_party/robotics-antigravity-plugin/`](third_party/robotics-antigravity-plugin/) | Pinned Robotics plugin snapshot at `0f640d8`, release v0.1.13. |
| [`sdk/litearm-python/`](sdk/litearm-python/) | LiteArm Python SDK snapshot at `5643e47`, version 2.1.0. |
| [`sdk/litegrip-python/`](sdk/litegrip-python/) | LiteGrip Python SDK snapshot at `6b5fdce`. |
| [`examples/sorting/`](examples/sorting/) | Shared perception and control code, HTTP services, LiteArm/SimReady MuJoCo assets, `run_sim.py` and `run_real.py`. |
| [`deploy/local/`](deploy/local/) | Default single-machine deployment on one CUDA workstation. |
| [`deploy/jetson-thor/`](deploy/jetson-thor/) | Optional split deployment: D405, SAM 3, Qwen3.5-9B and GraspGen on Jetson Thor. |
| [`src/litearm_robotics_antigravity/`](src/litearm_robotics_antigravity/) | `litearm_robotics_antigravity` Python package scaffold for plugin interfaces. |
| [`docs/`](docs/index.md) | Robotics plug-in architecture, setup notes, and demo media under [`docs/media/`](docs/media/). |
| `deps.lock.yaml` | Pinned snapshots, service images and model revisions for this release. |

## Models, assets, and third-party notices

Model weights are not redistributed in this repository:

- **SAM 3**: <https://github.com/facebookresearch/sam3> (access request required)
- **Qwen3.5-9B**: <https://huggingface.co/Qwen/Qwen3.5-9B>
- **GraspGen**: <https://github.com/NVlabs/GraspGen>

Included simulation assets: SimReady item archives are CC BY 4.0, table/belt/studio
textures are CC0 1.0, and the LiteArm bundle records its upstream mesh hashes in
`PROVENANCE.json`. See [examples/sorting/assets/README.md](examples/sorting/assets/README.md)
and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Safety on real robots

> [!WARNING]
> A moving robot can injure people and damage equipment. Stay next to the
> robot, keep the workspace clear, and keep a way to cut power within reach.
> You are responsible for the safe operation of your robot.

## Learn more

- Antigravity Robotics plugin upstream: [google-deepmind/robotics-antigravity-plugin](https://github.com/google-deepmind/robotics-antigravity-plugin)
- Gemini Robotics overview & demos: [deepmind.google/models/gemini-robotics](https://deepmind.google/models/gemini-robotics/)
- Plug-in design & interface notes: [docs/index.md](docs/index.md), [docs/architecture.md](docs/architecture.md), [docs/setup.md](docs/setup.md)

## License

Apache-2.0. See [LICENSE](LICENSE). The vendored plugin and SDK snapshots keep
their upstream `LICENSE` files; third-party models and assets are governed by
their own terms as listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
