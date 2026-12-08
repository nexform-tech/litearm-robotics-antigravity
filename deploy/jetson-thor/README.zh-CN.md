[English](README.md) | 简体中文

这是可选的分机部署。Jetson Thor 运行四个感知服务，工作站运行分拣控制器以及 LiteArm SE
和 LiteGrip 驱动。D405 接在 Thor 上，或一台工作站无法同时承载四个模型时使用此布局。
已发布的真机演示视频就是在这个布局下录制的。

## 拓扑

```text
工作站                                   Jetson Thor
  分拣控制器  ---- USB-Ethernet ---->  :8766 相机（D405）
  LiteArm SE                            :8765 SAM 3
  LiteGrip（can0）                       :8767 Qwen3.5-9B
                                        :8768 GraspGen
```

四个服务共用 Thor 的 GPU 显存。相机服务保持独立进程，SAM 3 运行时设置
`SAM3_ENABLE_CAMERA=0`。

## 端口

| 端口 | 服务 | 运行时 |
| --- | --- | --- |
| `:8766` | D405 RGB-D | 主机 Python + `pyrealsense2`，不含 PyTorch |
| `:8765` | SAM 3 | 主机 Python + PyTorch，`SAM3_ENABLE_CAMERA=0` |
| `:8767` | Qwen3.5-9B | Docker，BF16 |
| `:8768` | GraspGen | Docker，`franka_panda` |

端口 `:8000` 保留给无关的 `openpi-thor` 容器。不要停止或重新绑定它。

## 构建容器镜像

Qwen 镜像从 `examples/sorting/services/qwen/` 构建：

```bash
cd examples/sorting/services/qwen
docker build -t thor-qwen35-vl:latest .
```

GraspGen 镜像从 `examples/sorting/services/graspgen/` 构建。其 Dockerfile 要求构建
上下文中有上游 `GraspGen/` 源码树和 `thor_shims/` 目录。把
<https://github.com/NVlabs/GraspGen> 克隆到 Dockerfile 旁，复制你使用的 shims，然后
构建：

```bash
cd examples/sorting/services/graspgen
docker build -t thor-graspgen:latest .
```

该镜像针对 Thor 的 CUDA 架构（`sm_110`）。在 Thor 上构建，或使用匹配的交叉构建环境。

## 在 Thor 上启动服务

在 Thor 上克隆仓库，把 `env.example` 复制成 `.env` 并修改路径，然后启动主机进程和容器：

```bash
ssh nextform@192.168.55.1
git clone https://github.com/nexform-tech/litearm-robotics-antigravity.git ~/litearm-robotics-antigravity
cd ~/litearm-robotics-antigravity/deploy/jetson-thor
cp env.example .env
nohup bash run_camera.sh >~/camera.log 2>&1 &
nohup bash run_sam3.sh >~/sam3.log 2>&1 &
bash start_all.sh
```

长期部署请使用 systemd 等进程管理工具。`start_all.sh` 只启动两个容器。

从工作站检查四个服务：

```bash
for port in 8765 8766 8767 8768; do
  curl -fsS "http://192.168.55.1:${port}/health" && echo " :${port} ok"
done
```

Qwen 容器加载模型约需 16.5 s，SAM 3 约需 12 s。首次预检前等待两者就绪。

## 运行分拣控制器

在工作站的 `examples/sorting/` 下执行：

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

机械臂和夹爪驱动仍运行在工作站，因此先完成
[../local/README.zh-CN.md](../local/README.zh-CN.md) 第 3 步的工作站标定。

## 实测数据

| 项目 | 数值 |
| --- | --- |
| D405 固件 | 5.15.1.55 |
| D405 图像流 | 1280x720@30，USB 3.2，深度比例 1e-4 m |
| Qwen3.5-9B BF16 | 分配 17,956 MiB，保留 18,364 MiB，加载 16.55 s |
| GraspGen `franka_panda` | 分配 466.4 MiB，加载 2.05 s |

以上数据来自已发布的真机运行。在把它们当作容量上限之前，先测量你自己的数值。

## 网络安全

容器绑定 `0.0.0.0`。USB-Ethernet 链路应保持在可信的点对点网络中。不要把 8765 到
8768 端口暴露到共享网络。
