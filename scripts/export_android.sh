#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUT_APK="${1:-${PROJECT_ROOT}/builds/islet_bloom.apk}"
MODE="${EXPORT_MODE:-debug}"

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
	exit 1
fi

mkdir -p "$(dirname "${OUT_APK}")"

echo "Importing project resources..."
"${GODOT_EXE}" --headless --path "${PROJECT_ROOT}" --editor --quit >/dev/null

if [[ "${MODE}" == "release" ]]; then
	echo "Exporting Android release APK to ${OUT_APK}..."
	exec "${GODOT_EXE}" --headless --path "${PROJECT_ROOT}" --export-release "Android" "${OUT_APK}"
else
	echo "Exporting Android debug APK to ${OUT_APK}..."
	exec "${GODOT_EXE}" --headless --path "${PROJECT_ROOT}" --export-debug "Android" "${OUT_APK}"
fi
