#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
	echo "ERROR: python3 is required to run the asset generation pipeline." >&2
	exit 1
fi

if ! command -v blender >/dev/null 2>&1 && [[ ! -x "/snap/bin/blender" ]] && [[ -z "${BLENDER_BIN:-}" ]]; then
	echo "ERROR: Blender not found on PATH or BLENDER_BIN." >&2
	echo "Install Blender or export BLENDER_BIN=/path/to/blender." >&2
	exit 1
fi

exec python3 "${PROJECT_ROOT}/tools/generate_assets.py" "$@"
