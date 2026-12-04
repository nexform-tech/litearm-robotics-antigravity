#!/usr/bin/env bash
# Stop the four local services.
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${DEPLOY_DIR}/../.." && pwd)"

if [[ -f "${DEPLOY_DIR}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  . "${DEPLOY_DIR}/.env"
  set +a
fi

LOG_DIR="${LOG_DIR:-${REPO_ROOT}/outputs/services}"

for name in camera sam3 qwen graspgen; do
  pid_file="${LOG_DIR}/${name}.pid"
  if [[ -f "${pid_file}" ]]; then
    pid="$(cat "${pid_file}")"
    if kill -0 "${pid}" 2>/dev/null; then
      kill "${pid}"
      echo "stopped ${name} (pid ${pid})"
    fi
    rm -f "${pid_file}"
  fi
  if docker ps --format '{{.Names}}' | grep -qx "${name}"; then
    docker rm -f "${name}" >/dev/null
    echo "stopped docker container ${name}"
  fi
done
