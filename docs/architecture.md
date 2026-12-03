English | [简体中文](architecture.zh-CN.md)

This document describes the intended architecture of the Robotics plug-in for LiteArm and the boundary that keeps it safe next to a moving arm.

# Architecture

## Context

The plug-in adds spatial reasoning, multimodal perception and code generation to a LiteArm host application. It runs inside the host's real-time loop, so every component has a deadline and every failure mode degrades to "propose nothing" rather than to a stalled or unsafe robot.

It does not own the arm protocol, the motion controller or the safety layer. Those belong to the host and the SDKs. The plug-in consumes scene data and returns typed proposals.

## Components

| Component | Responsibility | Depends on |
|---|---|---|
| Scene input | Normalize camera frames, point clouds and robot state into one timestamped scene | Host-provided adapters |
| Perception | Detect objects and free space; produce a queryable scene representation | Scene input |
| Spatial reasoning | Rank grasp poses and approach directions against the scene and the arm's reachable set | Perception |
| Code generation | Translate a proposal into typed robot commands through a fixed schema | Spatial reasoning |
| Loop guard | Enforce the per-cycle deadline, drop stale results, report degradation | All of the above |
| Evaluation harness | Replay recorded scenes and score proposals offline | Recorded scenes |

## Data flow

1. The host publishes a scene snapshot (frames, point cloud, joint state, timestamp).
2. Perception updates the scene representation; stale snapshots are dropped by the loop guard.
3. Spatial reasoning produces ranked proposals with a confidence and a deadline.
4. Code generation turns the selected proposal into typed commands.
5. The host validates the commands against its own safety layer and executes them.
6. Every cycle records whether it met its deadline, and why a proposal was dropped.

## Boundaries

- This repository owns the plug-in interfaces, the perception and reasoning modules, the command schema and the evaluation harness.
- The host owns motion execution, safety, e-stop and the hardware session.
- The SDKs (`litearm-python`, `litearm-cpp`) own the protocol and the command semantics.
- Model weights and third-party model licences are not redistributed here; each module documents what it requires.

## Decisions

- Proposals, not actions: the plug-in never drives hardware directly, so a bad proposal is a rejected command rather than a motion.
- Typed command schema instead of executable text: generated code is data checked against a schema before the host sees a command.
- Deadline first: a correct answer that arrives late is treated as no answer.
- Offline evaluation before on-robot use: the harness replays recorded scenes so regressions are visible without hardware.
