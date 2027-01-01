# Blitz Godot — Release & Ship Checklist

## 1. Automated Verification Gate
- [ ] Run `./scripts/verify_release.sh` locally (validates `project.godot` GL Compatibility, `export_presets.cfg`, headless `test_runner.gd`, and 60-frame smoke check with 0 `SCRIPT ERROR`s).
- [ ] Confirm GitHub Actions `Godot 4 Headless CI` workflow is green on `main`.

## 2. Renderer & Controller Gates
- [ ] `project.godot` uses `GL Compatibility` (`4.8`) for universal Google TV / PortMaster / Linux support.
- [ ] Full game loop (Title -> Draft -> Bracket -> Match -> Pause -> Relic Draft) is 100% navigable with Bluetooth Xbox controller / TV D-pad (no mouse/keyboard-only mechanics, no required L3/R3).

## 3. Target Exports (`export_presets.cfg`)
- [ ] **Android Google TV** (`build/android/blitz_godot_tv.apk`, `arm64-v8a`, `google_tv` feature, `show_in_android_tv=true`).
- [ ] **Linux x86_64** (`build/linux/blitz_godot.x86_64`).
- [ ] **PortMaster aarch64** (`build/portmaster/blitz_godot.pck`, `portmaster` feature).

## 4. Pre-Ship Smoke QA
- [ ] Verify audio cues and volume levels on target hardware.
- [ ] Tag release (`vX.Y.Z`) after all checks pass.
