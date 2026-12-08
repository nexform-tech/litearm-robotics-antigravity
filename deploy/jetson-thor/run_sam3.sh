#!/usr/bin/env bash
# Run the SAM 3 service on Jetson Thor with the camera disabled.
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${DEPLOY_DIR}/../.." && pwd)"
if [[ -f "${DEPLOY_DIR}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  . "${DEPLOY_DIR}/.env"
  set +a
fi

SERVICE_PYTHON="${SERVICE_PYTHON:-${HOME}/venvs/pyrualean/bin/python}"
export SAM3_HOST="${SAM3_HOST:-0.0.0.0}"
export SAM3_PORT="${SAM3_PORT:-8765}"
export SAM3_ENABLE_CAMERA=0
export SAM3_CHECKPOINT_PATH="${SAM3_CHECKPOINT_PATH:-${HOME}/models/sam3.pt}"

exec "${SERVICE_PYTHON}" "${REPO_ROOT}/examples/sorting/services/sam3/server.py"
