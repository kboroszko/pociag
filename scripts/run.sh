#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

find_godot() {
	if [[ -n "${GODOT_BIN:-}" && -x "${GODOT_BIN}" ]]; then
		echo "${GODOT_BIN}"
		return 0
	fi
	for cmd in godot4 godot; do
		if command -v "${cmd}" >/dev/null 2>&1; then
			command -v "${cmd}"
			return 0
		fi
	done
	local candidate
	candidate="$(ls -1 "${HOME}"/Applications/Godot_v4*linux* 2>/dev/null | head -n 1 || true)"
	if [[ -n "${candidate}" && -x "${candidate}" ]]; then
		echo "${candidate}"
		return 0
	fi
	return 1
}

GODOT_EXE="$(find_godot || true)"
if [[ -z "${GODOT_EXE}" ]]; then
	echo "ERROR: Godot 4.x executable not found on PATH (tried godot4, godot) or GODOT_BIN." >&2
	echo "Install Godot 4.x or run with: GODOT_BIN=/path/to/godot $0" >&2
	exit 1
fi

echo "Launching Islet Bloom with: ${GODOT_EXE}"
exec "${GODOT_EXE}" --path "${PROJECT_ROOT}" "$@"
