English | [简体中文](README.zh-CN.md)

This is the optional split deployment. Jetson Thor runs the four perception
services, and the workstation runs the sorting controller plus the LiteArm SE
and LiteGrip drivers. Use it when the D405 is attached to Thor or when one
workstation cannot host all four models. The published real-machine demo video
was recorded with this layout.

## Topology

```text
Workstation                              Jetson Thor
  sorting controller  ---- USB-Ethernet ---->  :8766 camera (D405)
  LiteArm SE                                    :8765 SAM 3
  LiteGrip (can0)                               :8767 Qwen3.5-9B
                                                :8768 GraspGen
```

The four services share Thor GPU memory. The camera service stays in its own
process, and SAM 3 runs with `SAM3_ENABLE_CAMERA=0`.

## Port map

| Port | Service | Runtime |
| --- | --- | --- |
| `:8766` | D405 RGB-D | Host Python with `pyrealsense2`, no PyTorch |
| `:8765` | SAM 3 | Host Python with PyTorch, `SAM3_ENABLE_CAMERA=0` |
| `:8767` | Qwen3.5-9B | Docker, BF16 |
| `:8768` | GraspGen | Docker, `franka_panda` |

Port `:8000` is reserved for an unrelated `openpi-thor` container. Do not stop
or rebind it.

## Build the container images

The Qwen image builds from `examples/sorting/services/qwen/`:

```bash
cd examples/sorting/services/qwen
docker build -t thor-qwen35-vl:latest .
```

The GraspGen image builds from `examples/sorting/services/graspgen/`. Its
Dockerfile expects the upstream `GraspGen/` source tree and the `thor_shims/`
directory in the build context. Clone <https://github.com/NVlabs/GraspGen>
beside the Dockerfile and copy the shims you use, then build:

```bash
cd examples/sorting/services/graspgen
docker build -t thor-graspgen:latest .
```

The image build is specific to the Thor CUDA architecture (`sm_110`). Build it
on Thor or with a matching cross-build environment.

## Start the services on Thor

Clone the repository on Thor, copy `env.example` to `.env`, and edit the paths.
Then start the host processes and the containers:

```bash
ssh nextform@192.168.55.1
git clone https://github.com/nexform-tech/litearm-robotics-antigravity.git ~/litearm-robotics-antigravity
cd ~/litearm-robotics-antigravity/deploy/jetson-thor
cp env.example .env
nohup bash run_camera.sh >~/camera.log 2>&1 &
nohup bash run_sam3.sh >~/sam3.log 2>&1 &
bash start_all.sh
```

Use a process supervisor such as systemd for a long-running installation.
`start_all.sh` starts only the two containers.

Check all four services from the workstation:

```bash
for port in 8765 8766 8767 8768; do
  curl -fsS "http://192.168.55.1:${port}/health" && echo " :${port} ok"
done
```

The Qwen container takes about 16.5 s to load the model. SAM 3 takes about 12 s.
Wait for both before the first probe.

## Run the sorting controller

From `examples/sorting/` on the workstation:

```bash
python run_real.py --mode probe \
  --camera-url http://192.168.55.1:8766 \
  --sam3-url http://192.168.55.1:8765 \
  --qwen-url http://192.168.55.1:8767 \
  --graspgen-url http://192.168.55.1:8768

python run_real.py --mode real --go --use-qwen \
  --camera-url http://192.168.55.1:8766 \
  --sam3-url http://192.168.55.1:8765 \
  --qwen-url http://192.168.55.1:8767 \
  --graspgen-url http://192.168.55.1:8768
```

The workstation still runs the arm and gripper drivers, so complete the
workstation calibration in
[../local/README.md](../local/README.md) step 3 first.

## Measured values

| Item | Value |
| --- | --- |
| D405 firmware | 5.15.1.55 |
| D405 stream | 1280x720@30, USB 3.2, depth scale 1e-4 m |
| Qwen3.5-9B BF16 | 17,956 MiB allocated, 18,364 MiB reserved, 16.55 s load |
| GraspGen `franka_panda` | 466.4 MiB allocated, 2.05 s load |

These are from the published real-machine run. Measure your own values before
treating them as capacity limits.

## Network safety

The containers bind `0.0.0.0`. Keep the USB-Ethernet link on a trusted,
point-to-point network. Do not expose ports 8765 to 8768 on a shared network.
