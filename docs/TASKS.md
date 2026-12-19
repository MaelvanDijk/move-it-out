# Tasks (check off after commit)
Rules: see AGENTS.md. After each task the agent runs only `godot --headless --quit`.
Tasks marked [you] are tested by hand by me. Each task ends with "Done when".

## 1. Test room scene with floor, walls, light
- [x] 1.1 Project scaffolding: folder tree, input actions (move_forward/back/left/right, jump, grab)
- [x] 1.2 Floor: StaticBody3D + collision + mesh in scenes/levels/test_room.tscn
- [x] 1.3 Walls: four walls with a doorway opening
- [x] 1.4 Light: DirectionalLight3D + WorldEnvironment; test_room is main scene

## 2. Player capsule with movement and camera
- [x] 2.1 Player body: CharacterBody3D (scenes/actors/player.tscn + src/actors/player.gd)
- [x] 2.2 Movement: WASD, @export speed/accel
- [x] 2.3 Jump when grounded
- [x] 2.4 First-person camera + mouse look + capture
- [x] 2.5 Mouse release: Esc frees the mouse, click recaptures, release on NOTIFICATION_APPLICATION_FOCUS_OUT. Movement uses the body basis, not the camera basis. Done when: Esc frees the cursor, click recaptures it, and looking straight up or down does not slow walking.

## 3. Physics props: ball, vase, box
- [x] 3.1 Ball: RigidBody3D, bouncy physics material
- [x] 3.2 Vase: RigidBody3D with `broken` signal stub
- [x] 3.3 Box: RigidBody3D, stackable friction
- [x] 3.4 Prop scatter in test room
- [x] 3.5 Collision layers: name layers in project.godot (1 world, 2 player, 3 props, 4 held, 5 trigger). Set layer and mask on every existing scene. Done when: props collide with world and player, and the player collides with world and props.

## 4. Grab/carry (spring force, no joints)
- [x] 4.1 Look-at targeting: raycast from camera finds grabbable RigidBody3D, highlight it
- [x] 4.2 Reticle at screen center
- [x] 4.3 Hand anchor: Marker3D child of the camera, 1.5 m ahead (@export distance). Done when: the anchor stays in front of the camera when looking around.
- [x] 4.4 Grab: while `grab` is held and a target exists, apply spring force to the prop each physics frame: force = (anchor_pos - prop_pos) * stiffness - prop_velocity * damping, capped by @export max_force. Done when: the prop follows the anchor with a wobble, and releasing the action drops it.
- [x] 4.5 Fix error on item grab: SCRIPT ERROR: Invalid call. Nonexistent function 'add_force' in base 'RigidBody3D (Box)'.
- [x] 4.6 change hold to grab to toggle. player should only push the button once to grab and push it again to release
- [x] 4.7 Throw: on release, apply an impulse from the anchor's recent velocity, clamped by @export max_throw_speed. Done when: moving the mouse then releasing throws the prop.
- [x] 4.8 Safety: no self-grab (cannot grab what you stand on), auto-drop beyond @export max_distance, held props use layer 4. Done when: standing on a box and grabbing it does not launch the player.
- [ ] 4.9 [you] Tuning: stiffness, damping, max_force feel right with ball, vase and box.

## 5. Vase breaks above impact threshold
- [ ] 5.1 Impact detection: enable contact monitoring (`contact_monitor`, `max_contacts_reported`), emit `broken` when impact speed exceeds @export threshold. Done when: dropping the vase from height emits the signal once.
- [ ] 5.2 Shards scene: scenes/props/vase_shard.tscn, a small RigidBody3D that frees itself after @export lifetime.
- [ ] 5.3 Break effect: on `broken`, replace the vase with 6-8 shards at its position, play a placeholder AudioStreamPlayer3D. Done when: a broken vase leaves shards and no vase.
- [ ] 5.4 Broken state: broken vases are removed from the grabbable group and cannot be grabbed. They still count as one broken item.
- [ ] 5.5 [you] Tuning: threshold and chain reaction (ball hits vase).

## 6. Money counter + damage penalty
- [ ] 6.1 ItemData resource: src/system/item_data.gd (class_name ItemData, extends Resource) with @export value, volume, fragile. Create resources/items/ball.tres, vase.tres, box.tres and add an @export item_data to each prop script.
- [ ] 6.2 GameState autoload: src/system/game_state.gd registered in project.godot. Holds money, broken_count, with signals `money_changed`, `broken_count_changed`.
- [ ] 6.3 HUD: scenes/ui/hud.tscn (CanvasLayer), money and broken count labels updated via signals.
- [ ] 6.4 Penalty: vase `broken` deducts @export penalty from money. Done when: the HUD shows the new money value after a break.

## 7. Van zone: score per loaded item, capacity
- [ ] 7.1 Van: scenes/levels/van.tscn, simple box mesh plus Area3D loading zone (layer 5) by the doorway.
- [ ] 7.2 Loading: Area3D `body_entered` on props that are not held. Award ItemData.value, add volume to the van, free the prop.
- [ ] 7.3 Capacity: @export van capacity, HUD indicator. Items that don't fit are not accepted (the prop is pushed out or left in place) and a warning shows.
- [ ] 7.4 Van departure: when full (or on demand), the van leaves with a simple tween (animated movement).
- [ ] 7.5 New van: after a delay a new van arrives and costs @export van_fee. Money may go negative. Done when: the cycle repeats.

## 8. Win/fail loop
- [ ] 8.1 Run manager: src/levels/run_manager.gd counts remaining props via a "loadable" group, and reads the broken limit from GameState.
- [ ] 8.2 Win: no loadable props left and broken limit not reached → win screen with money and broken count.
- [ ] 8.3 Fail: broken limit reached → fail screen.
- [ ] 8.4 Restart: button on both screens resets GameState and calls `get_tree().reload_current_scene()`. Done when: the full loop is replayable.

## 9. 2-player online (host + join on 127.0.0.1)
- [ ] 9.1 Net autoload: src/system/net.gd with host(port) and join(address, port) using ENetMultiplayerPeer. Read `--host` or `--join` from OS.get_cmdline_user_args() (after `--`). Default 127.0.0.1:7777.
- [ ] 9.2 Players spawn at runtime: remove the static player from test_room. A MultiplayerSpawner spawns player.tscn per peer (on the host, on peer connect and disconnect). The node name is the peer id.
- [ ] 9.3 Player authority: each player node's multiplayer authority is its peer. Only the authority processes input, owns the active camera and captures the mouse.
- [ ] 9.4 Player sync: MultiplayerSynchronizer syncs position, rotation and camera pitch from the authority.
- [ ] 9.5 Prop
