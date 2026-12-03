English | [简体中文](setup.zh-CN.md)

This guide installs and verifies the Robotics plug-in scaffold for developers.

# Setup

## Prerequisites

- Python 3.12 for CI parity; the package requires 3.10 or newer.
- Git.
- No robot is needed for the scaffold; hardware work is out of scope until the interfaces land.

## 1. Install dependencies

```bash
python3.12 -m venv .venv
. .venv/bin/activate
pip install -e ".[test]"
```

## 2. Verify

```bash
pytest
ruff check .
```

Expected result: the smoke test passes and `ruff` reports no issues.

## 3. Next steps

The plug-in entry point is not implemented yet. `docs/architecture.md` records the intended components and the proposal boundary.

## Troubleshooting

**`pip install -e ".[test]"` cannot find the package**

Run it from the repository root; `pyproject.toml` points the source tree at `src/`.
