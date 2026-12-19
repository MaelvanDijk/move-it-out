# Move It Out
4-player online co-op physics game (moving company). Godot 4.7, GDScript.
Design doc: docs/GDD.md. Task list: docs/TASKS.md.

## Hard rules
### Code
- Godot 4.7 API only. No Godot 3 syntax (no `yield`, `KinematicBody`, `onready var`).
- GDScript only. Static typing everywhere: variables, parameters, return types.

### Scope
- One small task at a time. Do only what the task says.
- Do not edit files outside the task scope. If unsure, ask.
- The project must open and run after every task.

### Verification
- The only allowed command is `godot --headless --quit`, to check for load errors after each task.
- Do not write or run any other scripts, in the project or in /tmp.
- Do not search outside the project folder. No web search.

### Uncertainty
- If an API class or method name is unknown, stop and ask me. Do not guess or probe.
- If a design choice is unclear, pick the simplest option and note it. I will test.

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
