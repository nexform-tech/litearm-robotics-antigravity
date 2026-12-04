#!/usr/bin/env bash
# Start the Qwen3.5-9B (:8767) and GraspGen (:8768) containers on Jetson Thor.
# This script does not touch :8000 (openpi-thor), :8765 (SAM 3) or :8766 (camera).
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "${DEPLOY_DIR}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  . "${DEPLOY_DIR}/.env"
  set +a
fi

MODELS_DIR="${MODELS_DIR:-${HOME}/models}"
QWEN_PORT="${QWEN_PORT:-8767}"
GRASPGEN_PORT="${GRASPGEN_PORT:-8768}"
QWEN_IMAGE="${QWEN_IMAGE:-thor-qwen35-vl:latest}"
GRASPGEN_IMAGE="${GRASPGEN_IMAGE:-thor-graspgen:latest}"
QWEN_CONTAINER="thor-qwen35-vl"
GRASPGEN_CONTAINER="thor-graspgen"
BIND_HOST="${BIND_HOST:-0.0.0.0}"

start_qwen() {
  if ! docker image inspect "${QWEN_IMAGE}" >/dev/null 2>&1; then
    echo "[start_all] ${QWEN_IMAGE} not found; skipping Qwen3.5-9B" >&2
    return 1
  fi
  docker rm -f "${QWEN_CONTAINER}" >/dev/null 2>&1 || true
  docker run -d \
    --name "${QWEN_CONTAINER}" \
    --runtime nvidia \
    --gpus all \
    --ipc=host \
    --ulimit memlock=-1 \
    --ulimit stack=67108864 \
    --restart unless-stopped \
    -p "${BIND_HOST}:${QWEN_PORT}:8767" \
    -v "${MODELS_DIR}/Qwen3.5-9B:/models/Qwen3.5-9B:ro" \
    -e QWEN_MODEL_PATH="/models/Qwen3.5-9B" \
    -e QWEN_MODEL_NAME="Qwen/Qwen3.5-9B" \
    -e QWEN_DEFAULT_ENABLE_THINKING="0" \
    -e QWEN_MAX_IMAGE_PIXELS="1048576" \
    "${QWEN_IMAGE}"
  echo "[start_all] started ${QWEN_CONTAINER} on :${QWEN_PORT}"
}

start_graspgen() {
  if ! docker image inspect "${GRASPGEN_IMAGE}" >/dev/null 2>&1; then
    echo "[start_all] ${GRASPGEN_IMAGE} not found; skipping GraspGen" >&2
    return 1
  fi
  docker rm -f "${GRASPGEN_CONTAINER}" >/dev/null 2>&1 || true
  docker run -d \
    --name "${GRASPGEN_CONTAINER}" \
    --runtime nvidia \
    --gpus all \
    --ipc=host \
    --ulimit memlock=-1 \
    --ulimit stack=67108864 \
    --restart unless-stopped \
    -p "${BIND_HOST}:${GRASPGEN_PORT}:8768" \
    -v "${MODELS_DIR}/GraspGenModels:/models/GraspGenModels:ro" \
    -e GRASPGEN_CONFIG="/models/GraspGenModels/checkpoints/graspgen_franka_panda.yml" \
    "${GRASPGEN_IMAGE}"
  echo "[start_all] started ${GRASPGEN_CONTAINER} on :${GRASPGEN_PORT}"
}

target="${1:-all}"
case "${target}" in
  qwen) start_qwen ;;
  graspgen) start_graspgen ;;
  all)
    start_qwen
    start_graspgen
    ;;
  *)
    echo "Usage: $0 [all|qwen|graspgen]" >&2
    exit 2
    ;;
esac

docker ps --filter "name=thor-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
