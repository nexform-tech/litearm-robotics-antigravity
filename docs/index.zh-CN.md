[English](index.md) | 简体中文

本目录记录 LiteArm Robotics 插件的文档，面向开发者与集成方。

# 文档

## 从这里开始

- [安装与验证](setup.zh-CN.md)：安装并验证脚手架。
- [架构](architecture.zh-CN.md)：组件、proposal 边界与实时回路。

## 分拣发布

- [分拣示例](../examples/sorting/README.zh-CN.md)：共用的感知与控制代码、仿真和真机入口。
- [单机部署](../deploy/local/README.zh-CN.md)：一台 CUDA 工作站运行全部四个服务。
- [Jetson Thor 部署](../deploy/jetson-thor/README.zh-CN.md)：D405 与模型的分机部署。

## 任务

- 新增感知模块：实现场景查询接口并注册到回路（计划中）。
- 新增命令类型：扩展类型化 schema 与其校验（计划中）。
- 离线评测：用评测装置回放录制场景（计划中）。

## 参考

- [仓库 README](../README.zh-CN.md)
- [Apache-2.0 许可证](../LICENSE)
