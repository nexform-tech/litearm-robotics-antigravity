#!/usr/bin/env bash
# Start the four local services: D405 camera, SAM 3, Qwen3.5-9B and GraspGen.
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${DEPLOY_DIR}/../.." && pwd)"

if [[ -f "${DEPLOY_DIR}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  . "${DEPLOY_DIR}/.env"
  set +a
fi

SERVICE_PYTHON="${SERVICE_PYTHON:-${REPO_ROOT}/.venv-services/bin/python}"
QWEN_PYTHON="${QWEN_PYTHON:-${SERVICE_PYTHON}}"
GRASPGEN_PYTHON="${GRASPGEN_PYTHON:-${SERVICE_PYTHON}}"
LOG_DIR="${LOG_DIR:-${REPO_ROOT}/outputs/services}"
USE_DOCKER="${USE_DOCKER:-0}"

export CAMERA_HOST=127.0.0.1
export SAM3_HOST=127.0.0.1
export QWEN_HOST=127.0.0.1
export GRASPGEN_HOST=127.0.0.1
export SAM3_ENABLE_CAMERA=0

mkdir -p "${LOG_DIR}"

start_python() {
  local name="$1"
  local python="$2"
  shift 2
  local pid_file="${LOG_DIR}/${name}.pid"
  if [[ -f "${pid_file}" ]] && kill -0 "$(cat "${pid_file}")" 2>/dev/null; then
    echo "${name} is already running (pid $(cat "${pid_file}"))"
    return 0
  fi
  if [[ ! -x "${python}" ]]; then
    echo "error: ${name} interpreter not found: ${python}" >&2
    return 1
  fi
  nohup "${python}" "$@" >"${LOG_DIR}/${name}.log" 2>&1 &
  echo $! >"${pid_file}"
  echo "started ${name} (pid $!)"
}

start_docker() {
  local name="$1"
  local image="$2"
  local port="$3"
  shift 3
  if docker ps --format '{{.Names}}' | grep -qx "${name}"; then
    echo "${name} is already running"
    return 0
  fi
  docker run -d --name "${name}" --gpus all --ipc=host \
    -p "127.0.0.1:${port}:${port}" "$@" "${image}"
  echo "started ${name} from ${image}"
}

start_python camera "${SERVICE_PYTHON}" \
  "${REPO_ROOT}/examples/sorting/services/camera/camera_server.py"

start_python sam3 "${SERVICE_PYTHON}" \
  "${REPO_ROOT}/examples/sorting/services/sam3/server.py"

if [[ "${USE_DOCKER}" == "1" ]]; then
  if [[ -z "${QWEN_MODEL_PATH:-}" || -z "${GRASPGEN_CONFIG:-}" ]]; then
    echo "error: USE_DOCKER=1 requires QWEN_MODEL_PATH and GRASPGEN_CONFIG" >&2
    exit 1
  fi
  start_docker qwen "${QWEN_IMAGE:-litearm/qwen35-vl:local}" "${QWEN_PORT:-8767}" \
    -e "QWEN_MODEL_PATH=${QWEN_MODEL_PATH}" -e "QWEN_PORT=${QWEN_PORT:-8767}" \
    -v "${QWEN_MODEL_PATH}:${QWEN_MODEL_PATH}:ro"
  start_docker graspgen "${GRASPGEN_IMAGE:-litearm/graspgen:local}" "${GRASPGEN_PORT:-8768}" \
    -e "GRASPGEN_CONFIG=${GRASPGEN_CONFIG}" -e "GRASPGEN_PORT=${GRASPGEN_PORT:-8768}" \
    -v "$(dirname "${GRASPGEN_CONFIG}")/..:$(dirname "${GRASPGEN_CONFIG}")/..:ro"
else
  start_python qwen "${QWEN_PYTHON}" \
    "${REPO_ROOT}/examples/sorting/services/qwen/server.py"
  start_python graspgen "${GRASPGEN_PYTHON}" \
    "${REPO_ROOT}/examples/sorting/services/graspgen/server.py"
fi

echo
echo "Waiting for health endpoints..."
for entry in \
  "camera:${CAMERA_PORT:-8766}" \
  "sam3:${SAM3_PORT:-8765}" \
  "qwen:${QWEN_PORT:-8767}" \
  "graspgen:${GRASPGEN_PORT:-8768}"; do
  name="${entry%%:*}"
  port="${entry##*:}"
  for _ in $(seq 1 60); do
    if curl -fsS "http://127.0.0.1:${port}/health" >/dev/null 2>&1; then
      echo "  ${name}: ok on ${port}"
      break
    fi
    sleep 2
  done
done

echo
echo "Logs: ${LOG_DIR}"
echo "Next: deploy/local/README.md step 3 (calibration)."
