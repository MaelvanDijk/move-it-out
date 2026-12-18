# Move It Out
4-player online co-op physics game (moving company). Godot 4.7, GDScript.
Design doc: docs/GDD.md. Task list: docs/TASKS.md.

## Hard rules
- Godot 4.7 API only. No Godot 3 syntax (no `yield`, `KinematicBody`, `onready var`).
- GDScript only.
- Static typing everywhere: variables, parameters, return types.
- One small task at a time. Do only what the task says.
- The project must open and run after every task.
- Direct edits only. No wrapper files
- Do not edit files outside the task scope. If unsure, ask.
- Game should run after every task using godot --headless to verify
- "Do not verify API facts empirically. Use the documented behavior."
- "Do not search the filesystem."
- "Do not create test or check scripts."
- "If a fact is uncertain, pick the most likely option and continue. I will test."

## Style
- Files/vars/functions: snake_case. Classes/nodes: PascalCase. Constants: UPPER_CASE.
- A script and its scene share a name: src/props/vase.gd <-> scenes/props/vase.tscn.
- Tunable values use `@export`.
- Signals up, calls down.

## Multiplayer (only when TASKS reaches that step)
- Host-authoritative: host simulates physics, clients send input.
- ENet, MultiplayerSpawner, MultiplayerSynchronizer. No custom netcode.

## Structure
assets/{art,audio,fonts}
src/{levels,actors,props,ui,system}   <- scripts
scenes/{levels,actors,props,ui}       <- scenes
resources/{items,stats,abilities}     <- .tres data
src/system holds autoloads (global singleton scripts).
