English | [简体中文](index.zh-CN.md)

This directory documents the Robotics plug-in for LiteArm developers and integrators.

# Documentation

## Start here

- [Setup](setup.md): install and verify the scaffold.
- [Architecture](architecture.md): components, proposal boundary and the real-time loop.

## Sorting release

- [Sorting example](../examples/sorting/README.md): shared perception and control code, simulation and real entry points.
- [Single-machine deployment](../deploy/local/README.md): one CUDA workstation with all four services.
- [Jetson Thor deployment](../deploy/jetson-thor/README.md): split deployment for the D405 and the models.

## Tasks

- Add a perception module: implement the scene query interface and register it with the loop (planned).
- Add a command type: extend the typed schema and its validation (planned).
- Evaluate offline: replay a recorded scene through the harness (planned).

## Reference

- [Repository README](../README.md)
- [Apache-2.0 licence](../LICENSE)
