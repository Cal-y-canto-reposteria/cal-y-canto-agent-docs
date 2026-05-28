#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORKSPACE_DIR="${CAL_Y_CANTO_WORKSPACE_DIR:-$(cd "${REPO_ROOT}/.." && pwd)}"
REPOS=("services-cal-y-canto" "frontend-cal-y-canto")

log() {
  printf '%s\n' "$*"
}

warn() {
  printf 'WARN: %s\n' "$*" >&2
}

err() {
  printf 'ERROR: %s\n' "$*" >&2
}

repo_path() {
  local repo_name="$1"
  printf '%s/%s\n' "${WORKSPACE_DIR}" "${repo_name}"
}

repo_url_from_env() {
  local repo_name="$1"
  local var_name

  var_name="$(echo "${repo_name}" | tr '[:lower:]-' '[:upper:]_')_REPO_URL"
  echo "${!var_name:-}"
}

is_git_repo() {
  local path="$1"
  [[ -d "${path}/.git" ]]
}
