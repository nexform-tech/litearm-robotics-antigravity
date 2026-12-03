[English](setup.md) | 简体中文

本文说明如何在开发环境安装并验证 Robotics 插件脚手架。

# 安装与验证

## 前置条件

- Python 3.12（与 CI 一致）；包本身要求 3.10 及以上。
- Git。
- 脚手架不需要机械臂；接口落地前不涉及硬件。

## 1. 安装依赖

```bash
python3.12 -m venv .venv
. .venv/bin/activate
pip install -e ".[test]"
```

## 2. 验证

```bash
pytest
ruff check .
```

预期结果：冒烟测试通过，`ruff` 无报错。

## 3. 下一步

插件入口尚未实现；目标组件与 proposal 边界记录在 `docs/architecture.zh-CN.md`。

## 排障

**`pip install -e ".[test]"` 找不到包**

在仓库根目录执行；`pyproject.toml` 把源码目录指向 `src/`。
