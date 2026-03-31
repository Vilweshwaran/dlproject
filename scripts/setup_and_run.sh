#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MAIN_FILE="${PROJECT_ROOT}/main.py"

LINE="============================================================"

log_info() {
  printf "[INFO] %s\n" "$1"
}

log_step() {
  printf "\n%s\n[STEP] %s\n%s\n" "${LINE}" "$1" "${LINE}"
}

log_ok() {
  printf "[ OK ] %s\n" "$1"
}

log_warn() {
  printf "[WARN] %s\n" "$1"
}

log_err() {
  printf "[FAIL] %s\n" "$1" >&2
}

install_python_linux() {
  log_step "Python not found. Installing Python 3 (Linux package manager)..."

  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y python3 python3-venv python3-pip
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y python3 python3-pip
  elif command -v yum >/dev/null 2>&1; then
    sudo yum install -y python3 python3-pip
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm python python-pip
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y python3 python3-pip
  else
    log_err "Unsupported package manager. Install Python 3 manually, then re-run this script."
    exit 1
  fi

  command -v python3 >/dev/null 2>&1 || {
    log_err "Python install command completed, but python3 was not found in PATH."
    exit 1
  }

  log_ok "Python 3 installed successfully."
}

ensure_python() {
  log_step "Checking Python installation"

  if command -v python3 >/dev/null 2>&1; then
    log_ok "Python already available: $(python3 --version 2>&1)"
  else
    install_python_linux
  fi
}

ensure_uv() {
  log_step "Checking uv installation"

  if command -v uv >/dev/null 2>&1; then
    log_ok "uv already available: $(uv --version 2>&1)"
    return
  fi

  log_info "uv not found. Installing uv..."

  if command -v pipx >/dev/null 2>&1; then
    pipx install uv || true
  fi

  if ! command -v uv >/dev/null 2>&1; then
    python3 -m pip install --user --upgrade uv
    export PATH="$HOME/.local/bin:$PATH"
  fi

  if ! command -v uv >/dev/null 2>&1; then
    log_warn "Could not find uv via pip install. Trying official installer..."
    if command -v curl >/dev/null 2>&1; then
      curl -LsSf https://astral.sh/uv/install.sh | sh
      export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
    else
      log_err "curl is not available. Install uv manually and re-run this script."
      exit 1
    fi
  fi

  command -v uv >/dev/null 2>&1 || {
    log_err "uv installation failed."
    exit 1
  }

  log_ok "uv installed successfully: $(uv --version 2>&1)"
}

setup_project_env() {
  log_step "Setting up project environment with uv"
  cd "${PROJECT_ROOT}"

  if [[ ! -f pyproject.toml ]]; then
    log_err "pyproject.toml not found in project root: ${PROJECT_ROOT}"
    exit 1
  fi

  log_info "Creating/syncing .venv from pyproject.toml"
  uv sync
  log_ok "Environment is ready."
}

choose_approach() {
  log_step "Select one training approach"

  local options=(
    "Q_LEARNING (QTableModel)"
    "Q_ELIGIBILITY (QTableTraceModel)"
    "SARSA (SarsaTableModel)"
    "SARSA_ELIGIBILITY (SarsaTableTraceModel)"
    "DEEP_Q (QReplayNetworkModel)"
  )

  local selected=""

  PS3="Enter choice [1-5]: "
  select opt in "${options[@]}"; do
    case "${REPLY}" in
      1) selected="Q_LEARNING"; break ;;
      2) selected="Q_ELIGIBILITY"; break ;;
      3) selected="SARSA"; break ;;
      4) selected="SARSA_ELIGIBILITY"; break ;;
      5) selected="DEEP_Q"; break ;;
      *) printf "Invalid choice. Please select 1-5.\n" ;;
    esac
  done

  if [[ -z "${selected}" ]]; then
    log_err "No approach selected."
    exit 1
  fi

  log_info "Selected approach: ${selected}"

  if [[ ! -f "${MAIN_FILE}" ]]; then
    log_err "main.py not found at expected location: ${MAIN_FILE}"
    exit 1
  fi

  sed -i "s/test = Test\..*/test = Test.${selected}  # which test to run/" "${MAIN_FILE}"
  log_ok "Updated main.py to run Test.${selected}"
}

run_project() {
  log_step "Running project"
  cd "${PROJECT_ROOT}"

  log_info "Launching with MPLBACKEND=QtAgg uv run main.py"
  MPLBACKEND=QtAgg uv run main.py
}

main() {
  printf "%s\n" "${LINE}"
  printf "RL Maze Setup + Run Script\n"
  printf "%s\n" "${LINE}"
  printf "Project: %s\n" "${PROJECT_ROOT}"

  ensure_python
  ensure_uv
  setup_project_env
  choose_approach
  run_project

  printf "\n%s\n" "${LINE}"
  log_ok "Done."
  printf "%s\n" "${LINE}"
}

main "$@"
