#!/usr/bin/env bash
set -euo pipefail

export OMP_NUM_THREADS=1
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# -----------------------------
# User editable settings
# -----------------------------
ALGO_NAME="${ALGO_NAME:-REINFORCE}"
RUN_ROOT="${RUN_ROOT:-${PROJECT_ROOT}/runs}"
RUN_TAG="${RUN_TAG:-baseline}"
RUN_COMMENT="${RUN_COMMENT:-manual_run}" # 实验内容
DRIVER_PATH="${DRIVER_PATH:-${PROJECT_ROOT}/driver.py}"

# -----------------------------
# Build run name and directories
# -----------------------------
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
SAFE_TAG="$(echo "${RUN_TAG}" | tr ' ' '_' | tr -cd '[:alnum:]_.-')"
SAFE_COMMENT="$(echo "${RUN_COMMENT}" | tr ' ' '_' | tr -cd '[:alnum:]_.-')"

RUN_NAME="${TIMESTAMP}_${ALGO_NAME}"
if [[ -n "${SAFE_TAG}" ]]; then
  RUN_NAME="${RUN_NAME}_${SAFE_TAG}"
fi
if [[ -n "${SAFE_COMMENT}" ]]; then
  RUN_NAME="${RUN_NAME}_${SAFE_COMMENT}"
fi

RUN_DIR="${RUN_ROOT}/${RUN_NAME}"
MODEL_DIR="${RUN_DIR}/model"
TB_DIR="${RUN_DIR}/train/tb"
GIF_DIR="${RUN_DIR}/artifacts/gifs"
LOG_DIR="${RUN_DIR}/logs"
CONFIG_DIR="${RUN_DIR}/config"

mkdir -p "${MODEL_DIR}" "${TB_DIR}" "${GIF_DIR}" "${LOG_DIR}" "${CONFIG_DIR}"

echo "Run name: ${RUN_NAME}"
echo "Run dir:  ${RUN_DIR}"
echo "Model:    ${MODEL_DIR}"
echo "TensorBoard: ${TB_DIR}"
echo "Log file: ${LOG_DIR}/train.log"

# Export runtime paths so parameters.py picks them up.
export DCMRTA_RUN_DIR="${RUN_DIR}"
export DCMRTA_MODEL_PATH="${MODEL_DIR}"
export DCMRTA_TRAIN_PATH="${TB_DIR}"
export DCMRTA_GIFS_PATH="${GIF_DIR}"

# Save launch context.
{
  echo "timestamp=${TIMESTAMP}"
  echo "algo_name=${ALGO_NAME}"
  echo "run_name=${RUN_NAME}"
  echo "run_dir=${RUN_DIR}"
  echo "run_tag=${RUN_TAG}"
  echo "run_comment=${RUN_COMMENT}"
  echo "python_bin=${PYTHON_BIN}"
  echo "driver_path=${DRIVER_PATH}"
} > "${CONFIG_DIR}/launch.env"

# Launch training.
cd "${PROJECT_ROOT}"
python "${DRIVER_PATH}" 2>&1 | tee -a "${LOG_DIR}/train.log"
