[English](README.md) | 简体中文

本目录存放工位标定。仓库中提交的是模板和可打印的标定板；实测文件属于本地数据，不要
提交。

## 文件

| 文件 | 内容 | 生成方式 |
| --- | --- | --- |
| `d405/camera_config.json` | D405 内参、图像流参数和深度比例。 | `configure_camera.py` |
| `d405/calib_extrinsics.json` | 相机到基座的旋转、平移和重投影误差。 | `calibrate_handeye_live.py --apply` |
| `d405/robot_home.json` | 收拢后的停放位。 | `calibrate_handeye_live.py --record-env` |
| `d405/mount_plane.json` | 相机支架面和允许侧。 | `calibrate_handeye_live.py --record-env` |
| `d405/place_pose.json` | 投放构型。 | `calibrate_handeye_live.py --record-env` |
| `d405/calib_touches.json` | 九个实测触点位姿。 | `calibrate_handeye_live.py --record-env` |
| `d405/calib_aruco_9.png` | 九宫格标定板。按 100% 比例打印。 | 仓库自带 |

每个 `*.example.json` 都是占位模板。标定前复制成不带 `.example` 的文件名。示例外参是
单位矩阵，不能用于运动。

## 流程

在 `examples/sorting/` 下执行：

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

相机被碰、拆装或更换后重做相机步骤。支架、桌面或投放点移动后重做触点标定。实测文件
不要提交到 Git。
