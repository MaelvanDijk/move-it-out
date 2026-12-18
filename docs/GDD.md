# Move It Out

*One-page design document*

## Concept
Move It Out is a 4-player online co-op game where players run a moving company. Each run, the team empties a house and loads everything into a van with limited space. The fun comes from wobbly, physics-driven grabbing and carrying, where a bouncing ball can knock over a vase and ruin the day.

**Genre:** Co-op physics comedy  |  **Players:** 1–4 online  |  **Inspired by:** Fall Guys, PEAK  |  **Platform:** PC (Godot 4)

## Core Loop
1. **Scout** the house and see the item list and any bonus mission.
2. **Pack** items into boxes, or carry large items directly.
3. **Load** boxes into the van and manage the limited space.
4. **Earn** money per box loaded, minus penalties for damaged items.
5. **Spend** money on upgrades during the run.
6. **Finish** when the house is 100% empty.

## Key Mechanics
- **Van capacity:** When the van is full it drives off, and a new van arrives for a fee. Smart packing (Tetris-style stacking) saves money.
- **Physics handling:** Wobbly grabbing and heavy, bouncy objects. Items chain-react, so a dropped ball can topple a vase. Players move like loose, floppy characters ("ragdoll" physics).
- **Damage:** Each broken or damaged item costs money. Too many broken items fail the run.
- **Teamwork:** Heavy furniture needs two or more players. Roles emerge naturally: carriers, packers, van loaders.

## Upgrades (bought per run)
| Type | Examples |
|---|---|
| Reach | Ladders, lifts, ramps |
| Efficiency | Trolleys, cheaper boxes, cheaper vans |
| Protection | Bubble wrap, padded boxes |
| Automation | Robots that carry boxes to the van and pack it optimally |

## Bonus Missions
Optional requests from the homeowner for extra pay, for example: pack only green items in one box, only fluffy things, or all artwork together.

## Game Modes
- **Campaign:** A light story about a small moving company growing. Clearing houses unlocks larger ones with more rooms, then time limits and special missions.
- **Daily Run:** A randomly generated house and special mission, the same for everyone each day. Includes a leaderboard.

## Progression
Successful runs unlock bigger houses, new rooms and new mission types. Upgrades last for one run only, so every run starts fresh and stays balanced.

## Art and Audio
Bright, happy colors with rounded, soft shapes, similar to Fall Guys and PEAK. Chunky characters, readable items and cheerful music. Crashes and breaks should be funny, not punishing.

## Win and Fail
- **Win:** The house is 100% empty and the broken-item limit was not reached.
- **Fail:** The broken-item limit is reached, or time runs out (later houses).

## Scope Notes
Start with one small house, one van, a few item types and 2-player online. Add upgrades, robots and bigger houses after the physics feels fun.
