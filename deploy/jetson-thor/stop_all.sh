#!/usr/bin/env bash
# Stop the Qwen3.5-9B and GraspGen containers. Does not touch :8000, :8765 or :8766.
set -euo pipefail

docker rm -f thor-qwen35-vl thor-graspgen 2>/dev/null || true
echo "[stop_all] stopped thor-qwen35-vl and thor-graspgen"
