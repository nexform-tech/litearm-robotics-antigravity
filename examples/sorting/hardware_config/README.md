English | [简体中文](README.zh-CN.md)

This directory holds workstation calibration. The files committed here are
templates and the printable calibration target. Measured files are local
artifacts and must not be committed.

## Files

| File | Contents | Produced by |
| --- | --- | --- |
| `d405/camera_config.json` | D405 intrinsics, stream geometry and depth scale. | `configure_camera.py` |
| `d405/calib_extrinsics.json` | Camera-to-base rotation, translation and reprojection error. | `calibrate_handeye_live.py --apply` |
| `d405/robot_home.json` | Folded-up park pose. | `calibrate_handeye_live.py --record-env` |
| `d405/mount_plane.json` | Camera-mount face and its allowed side. | `calibrate_handeye_live.py --record-env` |
| `d405/place_pose.json` | Drop configuration. | `calibrate_handeye_live.py --record-env` |
| `d405/calib_touches.json` | Nine measured touch poses. | `calibrate_handeye_live.py --record-env` |
| `d405/calib_aruco_9.png` | Nine-tag calibration sheet. Print at 100 %. | Repository |

Each `*.example.json` file is a placeholder. Copy it to the plain name before
calibrating. The example extrinsics are identity and must not be used for
motion.

## Workflow

From `examples/sorting/`:

```bash
cd hardware_config/d405
cp camera_config.example.json camera_config.json
cp calib_extrinsics.example.json calib_extrinsics.json
cd ../..

python -m conveyor_sorting.cli.configure_camera \
  --config-dir hardware_config/d405
python -m conveyor_sorting.cli.calibrate_handeye_live \
  --config-dir hardware_config/d405 --record-env
python -m conveyor_sorting.cli.calibrate_handeye_live \
  --config-dir hardware_config/d405 --apply
```

Redo the camera step after the camera is bumped, remounted or replaced. Redo the
touch poses after the mount, table or drop point moves. Keep the measured files
out of Git.
