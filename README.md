English | [简体中文](README.zh-CN.md)

The Robotics plugin brings frontier spatial reasoning, multimodal perception, and code generation into the real-time LiteArm robot loop. It is the open-source home for that plug-in: the interfaces it exposes to a host application, the loop it runs inside, and the harness used to evaluate it.

# litearm-robotics-antigravity

## Status

Early scaffold. The repository currently ships the Python package, the test setup and the project standards. The plug-in interfaces, the perception and reasoning modules, and the evaluation harness described below are not implemented yet; each lands through its own pull request.

## What it is meant to do

| Capability | Responsibility |
| --- | --- |
| Spatial reasoning | Turn a scene (cameras, point clouds, robot state) into actionable spatial proposals such as grasp poses and approach directions. |
| Multimodal perception | Fuse camera and other sensor input into a scene representation the reasoning layer can query. |
| Code generation | Turn a proposal into robot commands through a typed interface, never by executing free-form text against hardware. |
| Real-time loop | Run inside the host control loop with an explicit deadline, so a slow model result is dropped rather than stalling motion. |

Everything that touches hardware stays behind a small typed boundary: the plug-in proposes, the host decides and executes. That boundary is what makes the plug-in safe to run next to a moving arm.

## Install

```bash
python3.12 -m venv .venv
. .venv/bin/activate
pip install -e ".[test]"
```

## Usage

```bash
pytest
ruff check .
```

The plug-in entry point is not implemented yet; `docs/architecture.md` records the intended shape.

## Documentation

- [Documentation index](docs/index.md)
- [Architecture](docs/architecture.md)
- [Setup](docs/setup.md)

## License

Apache-2.0. See [LICENSE](LICENSE).

## Related repositories

| Repository | Role |
| --- | --- |
| [litearm-python](https://github.com/nexform-tech/litearm-python) | Python SDK for the arm |
| [litearm-cpp](https://github.com/nexform-tech/litearm-cpp) | C++ SDK for the arm |
| [litearm-graspnet](https://github.com/nexform-tech/litearm-graspnet) | Grasp planning and execution |
| [litearm-teleop-isomorphic](https://github.com/nexform-tech/litearm-teleop-isomorphic) | Leader-follower teleoperation |
