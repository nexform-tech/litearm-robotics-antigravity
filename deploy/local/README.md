English | [简体中文](README.zh-CN.md)

This is the default deployment: one Linux workstation with a CUDA GPU, with the
D405, the LiteArm SE and the LiteGrip all attached to it. The sorting
controller and the four services run on the same machine. The camera service is
a separate process, and SAM 3 runs with `SAM3_ENABLE_CAMERA=0` so librealsense
and the CUDA context never share a process.

## 1. Prerequisites

- Linux with an NVIDIA driver and a CUDA-capable GPU. The reference run used the
  Jetson Thor split deployment; a workstation with at least 24 GB of GPU memory
  is the acceptance target for this single-machine layout.
- Python 3.12 and `git`.
- Intel RealSense D405 on USB 3.2, LiteArm SE on USB CDC, and LiteGrip on
  `can0` at 1 Mbit/s.
- SAM 3 weights (request access at <https://github.com/facebookresearch/sam3>),
  Qwen3.5-9B weights, and a GraspGen checkpoint. None are in this repository.

### Reference measurements

| Item | Value | Where it was measured |
| --- | --- | --- |
| D405 firmware | 5.15.1.55, 1280x720@30, USB 3.2 | Thor split run |
| Qwen3.5-9B BF16 | 17,956 MiB allocated, 18,364 MiB reserved | Thor split run |
| GraspGen `franka_panda` | 466.4 MiB allocated | Thor split run |
| Qwen and GraspGen container base | `nvcr.io/nvidia/pytorch:26.05-py3`, CUDA 13.2 | Dockerfiles in `examples/sorting/services/` |
| Workstation GPU and driver | RTX 4060, driver 580.178.04 | Build workstation, not the published run |

Qwen is the largest consumer. GraspGen adds 466 MiB. The combined peak of all
four services on one GPU was not measured; do not treat the sum of the two
numbers as a measured peak. Record your own values with `nvidia-smi` during
step 5.

**Do not** merge the camera service into the SAM 3 process. On Thor the
combination of `pyrealsense2` and a live CUDA context deadlocks.

## 2. Start the services

Run these commands from the repository root.

```bash
python3.12 -m venv .venv-services
. .venv-services/bin/activate
pip install -r examples/sorting/requirements.txt
pip install pyrealsense2 "fastapi>=0.115" "uvicorn[standard]>=0.32"
```

Install SAM 3, the Qwen inference stack and GraspGen into the same environment,
or into separate environments selected by `QWEN_PYTHON` and `GRASPGEN_PYTHON`:

- SAM 3: follow the upstream install instructions, then set
  `SAM3_CHECKPOINT_PATH`.
- Qwen: `pip install "transformers>=4.57.0" accelerate qwen-vl-utils`.
- GraspGen: follow <https://github.com/NVlabs/GraspGen> and set
  `GRASPGEN_CONFIG` to the `graspgen_franka_panda.yml` checkpoint config.

The exact SAM 3 and GraspGen install steps depend on the upstream release you
choose. The service code is verified; those two upstream installs are
unverified for every release.

Copy the environment template and edit the model paths:

```bash
cd deploy/local
cp env.example .env
$EDITOR .env
cd ../..
```

Start the four services:

```bash
bash deploy/local/start_services.sh
```

The script starts the camera and SAM 3 from Python, then Qwen and GraspGen from
Python or from prebuilt images when `USE_DOCKER=1`. It waits for each health
endpoint.

| Endpoint | Check |
| --- | --- |
| `http://127.0.0.1:8766/health` | Camera reports the D405 model and serial. |
| `http://127.0.0.1:8765/health` | SAM 3 reports `camera_connected: false`. |
| `http://127.0.0.1:8767/health` | Qwen reports the model path and dtype. |
| `http://127.0.0.1:8768/health` | GraspGen reports `franka_panda`. |

Stop them with `bash deploy/local/stop_services.sh`.

## 3. Calibrate the workstation

The controller reads calibration from `examples/sorting/hardware_config/d405/`.
The checked-in files are templates; the measured files stay out of Git.

Bring up the CAN bus first:

```bash
sudo ip link set can0 type can bitrate 1000000
sudo ip link set can0 up
cat /sys/class/net/can0/operstate
```

Copy the templates, then fill them with the calibration tools:

```bash
cd examples/sorting/hardware_config/d405
cp camera_config.example.json camera_config.json
cp calib_extrinsics.example.json calib_extrinsics.json
cd ../../..
```

From `examples/sorting/`:

```bash
python -m conveyor_sorting.cli.configure_camera \
  --config-dir hardware_config/d405
python -m conveyor_sorting.cli.calibrate_handeye_live \
  --config-dir hardware_config/d405 --record-env
python -m conveyor_sorting.cli.calibrate_handeye_live \
  --config-dir hardware_config/d405 --apply
```

`--record-env` writes `robot_home.json`, `mount_plane.json`, `place_pose.json`
and the table height while the motors are disabled. `--apply` solves the
camera-to-base transform and writes `calib_extrinsics.json`.

Check that `calib_extrinsics.json` has `"extrinsics_calibrated": true` and a
plausible `reproj_px`. **Do not** run motion with the identity example
extrinsics.

## 4. Probe without motion

From `examples/sorting/`:

```bash
python run_real.py --mode probe
```

The probe reads the camera, runs SAM 3, Qwen and GraspGen, and writes an
annotated image and a report under `outputs/sorting/<timestamp>/`. Confirm that
each item and box is outlined at the expected position before enabling motion.

## 5. Sort one item at low speed

Place one item and both boxes in the calibrated workspace. Run:

```bash
python run_real.py --mode real --go \
  --max-items 1 --max-joint-speed 0.35 --speed-scale 0.8
```

Watch the gripper force in the report. The controller aborts transit when the
lift force stays below `--min-lift-force-n` (5 N by default). Keep the speed low
until the grasp is reliable, then increase it.

## 6. Sort multiple items into boxes

Run the full session:

```bash
python run_real.py --mode real --go
```

The default rules send pens to the white box and cups, bottles and small
containers to the brown box. Use `--use-qwen` for open-vocabulary routing, and
`--sort-rule`, `--box-prompt` or `--box-desc` to override the catalog. The run
writes a timestamped directory under `outputs/sorting/` with per-phase timing,
annotated frames, a composite sheet and a JSON report.

For a split deployment, point the four `--*-url` options at the Thor host. See
[../jetson-thor/README.md](../jetson-thor/README.md).

## Troubleshooting

- **A health endpoint stays red.** Read `outputs/services/<name>.log` and check
  that the model path in `.env` exists and is readable.
- **`can0` is down.** Re-run the two `ip link` commands. LiteGrip does not open
  if the interface is down.
- **The arm faults after an e-stop.** Clear the latched fault once, then power
  cycle the arm before running a real session.
- **The table height is wrong.** The D405 has no IR projector; a plain, textureless
  table gives unstable depth. Use the measured `--fixed-table-z` from step 3
  instead of `--auto-table-z`.
- **CUDA or camera hangs.** Keep the camera service in its own process and keep
  `SAM3_ENABLE_CAMERA=0`.
