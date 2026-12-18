# Tasks (check off after commit)
Each subtask must leave the project runnable; verify with `godot --headless`.

## 1. Test room scene with floor, walls, light
- [x] 1.1 Project scaffolding: create src/ + scenes/ folder tree, define input actions in project.godot (move_forward/back/left/right, jump, grab)
- [x] 1.2 Floor: StaticBody3D + collision + mesh in scenes/levels/test_room.tscn
- [x] 1.3 Walls: four walls with a doorway opening, blocking player and props
- [x] 1.4 Light: DirectionalLight3D + WorldEnvironment; set test_room as main scene, verify headless run

## 2. Player capsule with movement and camera
- [x] 2.1 Player body: CharacterBody3D capsule (scenes/actors/player.tscn + src/actors/player.gd), gravity + floor detection, spawned in test room
- [x] 2.2 Movement: WASD via input map, camera-relative velocity, @export speed/accel
- [x] 2.3 Jump: impulse when grounded
- [x] 2.4 First-person camera: Camera3D at eye height on the capsule, mouse look (body yaw + clamped camera pitch), input capture

## 3. Physics props: ball, vase, box
- [x] 3.1 Ball: RigidBody3D sphere, bouncy physics material, @export mass/bounce, spawned in room
- [x] 3.2 Vase: RigidBody3D prop scene with a `broken` signal stub (no behavior yet)
- [x] 3.3 Box: RigidBody3D box, stackable friction, spawned in room
- [x] 3.4 Prop scatter: spawn all three in the test room, verify physics stability

## 4. Grab/carry (wobbly joint)
- [x] 4.1 Look-at targeting: raycast/shape query from camera finds grabbable RigidBody3D, highlight it
- [x] 4.2 Add reticle at the center of the screen to aid player in finding raycast target
- [ ] 4.3 Grab: wobbly joint (DampedSpringJoint3D / Generic6DOFJoint3D) between a hand anchor and the prop, held with the grab action
- [ ] 4.4 Drop/throw: release with impulse from hand velocity
- [ ] 4.5 Tuning: joint stiffness/damping/max distance as @export, no self-grab, verify stable

## 5. Vase breaks above impact threshold
- [ ] 5.1 Impact detection: monitor vase contacts/velocity, emit signal above threshold
- [ ] 5.2 Break effect: swap vase for debris shards (small RigidBody3D or particles) + audio placeholder
- [ ] 5.3 Broken state: broken vases ungrabbable and uncounted; emit to game state
- [ ] 5.4 Tuning: threshold, shard behavior, chain reactions (ball -> vase)

## 6. Money counter + damage penalty
- [ ] 6.1 GameState autoload (src/system/game_state.gd): money, broken_count, signals
- [ ] 6.2 HUD: CanvasLayer money label updated via signal (scenes/ui/hud.tscn)
- [ ] 6.3 Penalty: deduct money when a vase breaks, with feedback

## 7. Van zone: score per loaded item, capacity
- [ ] 7.1 Van: visual + Area3D loading zone by the doorway
- [ ] 7.2 Loading: detect props entering the zone, award money, remove prop as loaded
- [ ] 7.3 Capacity: track loaded volume/count, UI indicator, block/warn when full
- [ ] 7.4 Van cycle: van drives off when full, new van arrives for a fee (GDD mechanic)

## 8. Win/fail loop
- [ ] 8.1 Run manager: track items remaining vs loaded, broken-item limit
- [ ] 8.2 Win: house 100% empty -> win screen with summary
- [ ] 8.3 Fail: broken-item limit reached -> fail screen
- [ ] 8.4 Restart: replay the run / return to start, verify the full loop

## 9. 2-player online (host + join on 127.0.0.1)
- [ ] 9.1 ENet setup: Net autoload (src/system/net.gd), host/join via CLI args or minimal UI, loopback default
- [ ] 9.2 MultiplayerSpawner: spawn player scenes per peer
- [ ] 9.3 MultiplayerSynchronizer: sync player transforms; props stay host-authoritative
- [ ] 9.4 Input relay: clients send input via RPC, host applies to physics
- [ ] 9.5 Two-instance test: run two copies, verify both players move and props sync

## 10. Boxes, two-player heavy items
- [ ] 10.1 Box packing: items can be packed into boxes (container Area3D + box capacity)
- [ ] 10.2 Heavy flag: mass threshold a single grabber can't lift
- [ ] 10.3 Multi-grab: combined force/joint when 2+ players grab the same prop
- [ ] 10.4 Tuning + playtest pass: balance thresholds, verify the loop end-to-end
