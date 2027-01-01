#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Checking project.godot GL Compatibility & main scene..."
grep -q 'GL Compatibility' project.godot || { echo "FAIL: GL Compatibility missing in project.godot"; exit 1; }
grep -q 'run/main_scene="res://scenes/main.tscn"' project.godot || { echo "FAIL: main_scene mismatch in project.godot"; exit 1; }

echo "==> Checking export_presets.cfg targets..."
for pattern in \
	'name="Android Google TV"' \
	'custom_features="google_tv"' \
	'package/show_in_android_tv=true' \
	'name="Linux"' \
	'name="PortMaster aarch64"' \
	'custom_features="portmaster"'; do
	grep -q "$pattern" export_presets.cfg || { echo "FAIL: missing $pattern in export_presets.cfg"; exit 1; }
done

GODOT_BIN="${GODOT_BIN:-godot4}"
if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
	echo "FAIL: $GODOT_BIN not found in PATH"
	exit 1
fi

echo "==> Running headless unit tests..."
TEST_LOG="$(mktemp)"
trap 'rm -f "$TEST_LOG"' EXIT
"$GODOT_BIN" --headless --path . --script res://tests/test_runner.gd 2>&1 | tee "$TEST_LOG"
if grep -q "SCRIPT ERROR" "$TEST_LOG"; then
	echo "FAIL: SCRIPT ERROR detected during headless tests"
	exit 1
fi

echo "==> Running 60-frame scene smoke check..."
SMOKE_LOG="$(mktemp)"
trap 'rm -f "$TEST_LOG" "$SMOKE_LOG"' EXIT
"$GODOT_BIN" --headless --path . --quit-after 60 2>&1 | tee "$SMOKE_LOG"
if grep -q "SCRIPT ERROR" "$SMOKE_LOG"; then
	echo "FAIL: SCRIPT ERROR detected during scene smoke check"
	exit 1
fi

echo "PASS: All release verification checks succeeded."
