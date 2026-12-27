# Blitz Godot

5v5 Arcade Football Roguelite (*NFL Blitz* feel + roguelite loop from `~/git/blitz-roguelite`) built with **Godot 4.8 (GL Compatibility renderer)** for **Xbox Bluetooth controllers**, **Google TV (`LEANBACK_LAUNCHER`)**, **Linux**, and **PortMaster (`aarch64`)**.

## Controls (Gamepad-First)
| Action | Xbox Controller | Keyboard / Google TV Remote |
| :--- | :--- | :--- |
| Move / Navigate | Left Stick / D-Pad | WASD / Arrow Keys / D-Pad |
| Snap / Pass / Confirm | **A** | Space / Enter / D-Pad Center |
| Spin Juke / Back | **B** | E / Esc |
| Signature Ability | **X** | Q |
| Turbo | **RT / RB** | Shift |

## Run & Test Locally
```bash
godot4 --headless --path ~/git/blitz-godot --import
godot4 --headless --path ~/git/blitz-godot --script res://tests/test_runner.gd
godot4 --path ~/git/blitz-godot
```
