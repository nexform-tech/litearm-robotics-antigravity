English | [简体中文](README.zh-CN.md)

This directory holds the sorting example. The same perception, controller and
scene code runs in MuJoCo and on the workstation; only the device layer and the
entry point change. `run_sim.py` drives the simulation, and `run_real.py` drives
the D405, LiteArm SE and LiteGrip.

## Layout

| Path | Contents |
| --- | --- |
| `conveyor_sorting/perception/` | SAM 3, Qwen3.5-9B and GraspGen HTTP clients, RGB-D projection, and item and box detection. |
| `conveyor_sorting/control/` | LiteArm inverse kinematics and the multi-item sorting controller. |
| `conveyor_sorting/simulation/` | MuJoCo scene builder, item catalog and asset generation. |
| `conveyor_sorting/cli/` | `sort_items_boxes_live.py`, `verify_multi_item_moving.py`, `configure_camera.py`, `calibrate_handeye_live.py` and `build_item_assets.py`. |
| `litearm_sim2real/` | Calibration, safety limits, pick-and-place logic, and simulated and real device adapters. |
| `services/` | The four HTTP services: camera, SAM 3, Qwen and GraspGen. |
| `assets/` | LiteArm model, 12 item models, CC0 textures and generated meshes. |
| `third_party/assets_simready/` | Original SimReady item archives (CC BY 4.0). |
| `config/` | Item catalog, label mapping and sorting-zone definitions. |
| `hardware_config/d405/` | Calibration file templates and the printable ArUco target. |
| `tests/` | Offline tests for Qwen routing and GraspGen pose adaptation. |
| `run_sim.py` / `run_real.py` | Simulation and real-machine entry points. |

## Install

Use Python 3.12. Run these commands from `examples/sorting/`.

```bash
python3.12 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
```

The real-machine path also needs the LiteArm and LiteGrip SDKs from this
repository:

```bash
pip install -e ../../sdk/litearm-python
pip install -e ../../sdk/litegrip-python
```

The real-device adapter imports the Antigravity device runtime
(`reaf`, `gdm_robotics`, `dm_env`, `etils`). Install the Antigravity client and
its Python runtime before running `run_real.py`; those packages are not part of
this repository. The simulation entry point uses MuJoCo only.

## Robotics plugin resolution

`conveyor_sorting/perception/rgb.py` imports `rgb_localization` from the
`rgb-object-localization` skill. The loader searches, in order:

1. `ROBOTICS_PLUGIN_DIR`, when set.
2. `~/.gemini/config/plugins/robotics`.
3. `third_party/robotics-antigravity-plugin/plugins/robotics` in this
   repository.

No configuration is needed when the plugin is installed through Antigravity or
when you use the in-repository snapshot.

## Simulation

The simulation assets are included. Verify them once:

```bash
(cd assets/litearm && sha256sum -c SHA256SUMS)
(cd third_party/assets_simready && sha256sum -c SHA256SUMS)
```

The simulation renders the conveyor scene in MuJoCo and sends the rendered
frames to the SAM 3 service, so start SAM 3 first (step 2 in
[deploy/local/README.md](../../deploy/local/README.md)). The D405 camera is not
needed. Point `SAM3_SERVER_URL` at another host when SAM 3 does not run on
`127.0.0.1:8765`.

Then run:

```bash
python run_sim.py
```

The scenario builds a moving conveyor and a sorting area. Items with the label
facing up are sorted directly; items with the label facing down are flipped,
re-inspected, and then sorted. The run writes videos and JSON reports under
`outputs/`.

## Real machine

Start the four services first, then calibrate the workstation. Both steps are
in [deploy/local/README.md](../../deploy/local/README.md). After calibration:

```bash
python run_real.py --mode probe
python run_real.py --mode real --go --max-items 1 --max-joint-speed 0.35
python run_real.py --mode real --go
```

`--mode probe` reads the camera and all perception services without enabling
the motors. `--mode real` requires `--go`. Start with one item and a low joint
speed before running the multi-item session.

The service URLs default to `127.0.0.1`. To use a split deployment, pass
`--camera-url`, `--sam3-url`, `--qwen-url` and `--graspgen-url`, for example
`http://192.168.55.1:8765`.

## Calibration templates

`hardware_config/d405/` contains `*.example.json` files. Copy the ones you need
to the plain name and fill them in:

```bash
cd hardware_config/d405
cp camera_config.example.json camera_config.json
cp calib_extrinsics.example.json calib_extrinsics.json
```

Then run the calibration commands in
[deploy/local/README.md](../../deploy/local/README.md). Do not use the example
extrinsics for motion; they are identity placeholders.

## Tests

```bash
python -m pytest tests/test_qwen_vlm_routing.py
```

`tests/test_graspgen_adapter.py` also needs MuJoCo and the item assets.

## Services

Each service has its own directory under `services/`. The deployment files in
[`deploy/local/`](../../deploy/local/) and
[`deploy/jetson-thor/`](../../deploy/jetson-thor/) start them and define the
environment variables.
