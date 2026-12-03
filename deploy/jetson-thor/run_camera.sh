#!/usr/bin/env bash
# Run the D405 camera service on Jetson Thor in its own process.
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
export CAMERA_HOST="${CAMERA_HOST:-0.0.0.0}"
export CAMERA_PORT="${CAMERA_PORT:-8766}"

exec "${SERVICE_PYTHON}" "${REPO_ROOT}/examples/sorting/services/camera/camera_server.py"
