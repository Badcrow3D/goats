# Goats

Goats is a 2D arena prototype with bitmap terrain. Missiles carve holes, and falling dirt adds solid ground.

## Run locally

Open this project in Godot 4.7 and press F5 to run the arena. To run the same scene directly, open `goats/goatsgame.tscn` and press F6.

## Controls

To rebind a control or add another key, mouse button, or controller input for the same action, open **Project > Project Settings > Input Map** in Godot. The console's text editing and submission use Godot's built-in UI actions.

- **A / D** to walk.
- In the practice arena, **Tab** selects the next goat and **R** selects the previous goat. Both center the camera on the selected goat.
- **Z** cycles inactive goats’ nameplates from 2× (default) to 1×, then hidden, then back to 2×.
- **Q** toggles Goat Only mode for the active goat. Press it again to restore that goat's last selected weapon if it's available. The default is Missile (**1**).
- **Shift** cycles through Goat Only → Grapple → Missile → Grenade → Rockets → Cannon → Laser → Homing → Airstrike → Turret → Dirt → Mines → Goat Only, skipping unavailable weapons.
- **1** selects Missile, **2** Grenade, **3** Rockets, **4** Cannon, **5** Laser, **6** Homing, **7** Airstrike, **8** Turret, **9** Dirt, and **0** Mines.
- Click a weapon button to use its displayed hotkey command. The meter shows ammo or turns remaining, and gray labels mark unavailable weapons.
- **E** selects Grapple mode. Aim with **W / S** and hold **Space** to charge the hook. Release to launch, or let it fire at full charge. The hook swings when its 500-pixel rope runs taut and attaches on impact. Hold **W** to reel the flying hook toward the goat. Once the hook catches, holding **W** pulls the goat toward the anchor. While airborne, hold **S** to lengthen the rope and use **A / D** to build swing momentum. Press **E** to disconnect the hook, including while it is still flying. After the last grapple shot, press **Q** to disconnect and enter Goat Only mode.
- Tap **Enter** while touching the ground or a wall with the grapple connected to bounce into a swing. Each goat can bounce once every two seconds.
- Hold **Enter** to charge a jump in Goat Only mode. Release to jump.
- Hold **Space** to charge a shot in Missile or Grenade mode. Release to fire. The grenade fuse defaults to three seconds and appears in the Current Weapon text as `Grenade - 3s`. Press **2** to select Grenade, then press **2** again while it is equipped to advance the fuse by one second, wrapping from five to one. Grenades count down from launch.
- In Dirt mode, aim with **W / S** and hold **Space** to charge one shot. It reaches the same top launch speed as a Missile, bounces off walls, ceilings, and barrels, and settles when it lands on terrain.
- In Rockets mode, aim with **W / S** and press **Space** to immediately fire three rockets, 250 ms apart. Each rocket flies straight at half the speed of a fully charged missile, at a random angle 3° to 6° to either side of your aim, and explodes on impact or after one second. In the practice arena, walking and aiming resume after the third launch. In a match, retreat starts with the first launch.
- In Cannon mode, aim with **W / S** and press **Space** to immediately fire one shot within 3° of your aim. It cuts through up to 35 pixels of solid terrain and deals 25 damage to the first goat or item it hits. In a match, one Cannon ammo gives you two shots. The first stows the Cannon so you can move, jump, or grapple. Equip Cannon again with **4** and fire the second shot to start retreat. Damage from both shots and their chain reactions is applied at the end of the turn.
- In Homing mode, press **Space** to place the target with the movement and aim keys. Press **Space** again to lock it, then aim and hold/release **Space** to launch. Select any weapon (including Homing) to cancel targeting.
- In Airstrike mode, press **Space** to start targeting at the muzzle tip. Move the target with the movement and aim keys, then press **Space** again to drop four projectiles over half a second. The drops span 60 terrain pixels centered on the target and drift at 30 pixels per second in the direction the goat faces, regardless of wind.
- In Turret mode, press **Space** to deploy a turret. It lands about one goat length ahead on level ground and plays its deployment animation. A deployed turret tracks the first goat that moves in its vision cone and fires eight shots, 100 ms apart. If the goat leaves the cone, the turret finishes the burst in the last direction it saw the goat. After the burst it waits five seconds. Its bullets stop at terrain. Select Turret again to reload the carried turret.
- In Mines mode, press **Space** to launch two proximity mines in the direction the goat faces. The second launches 200 ms later and travels farther. Mines bounce off terrain and barrels, and each mine can detect nearby goats four seconds after it launches.
- In Laser mode, aim with **W / S** and press **Space** to fire immediately. The beam reaches up to 150 terrain pixels and cuts a 16-pixel circle after 250 ms on the same spot. It lasts up to two seconds if it touches terrain, or one second in open air.
- Goats keep their momentum in the air. By default, a drop of 64 world pixels below the last grounded position disables controls until the goat settles. A hard landing can cause a bounce. In a match, landing after a drop at or above that threshold deals 5 damage. Falling out of the arena instantly drops the goat to zero health and eliminates it. Use `set fall_control_loss_distance <pixels>` to change the hard-landing threshold.
- When a goat walks off an edge, it holds its current frame for the first 24 world pixels of the drop. Adjust the threshold in the console with `set fall_animation_distance 24`.
- In Missile or Grenade mode, use **W / S** to aim while idle.
- The cursor starts visible. **Right-click** to capture the mouse so it pans the camera, and **right-click again** to release it. **Scroll** through 0.5×, 1×, 2×, and 3× zoom around the visible cursor. With the mouse captured, zooming uses the center of the view.
- With the cursor visible, **left-drag** to pan. In the practice arena, **left-click** a nameplate to select its goat.
- In the practice arena, **left-drag** a goat sprite to move it for testing. Release the button to let it fall. The goat stays at its last clear position if the cursor moves it over solid ground or another goat.
- **F1** to pause or resume at any time, including while a goat is airborne or the console is open. Camera controls and mouse capture still work while paused.
- With the console closed, tap **Right Arrow** while paused to advance one frame. Hold it for a quarter second to play at normal speed until you release it.
- **F2** to reset the level, just like the console's `reset` command.
- **Backtick** to open the tuning console.

## Tuning console

- `vars` lists the current tuning values and level filename.
- `set <name> <value>` changes a tuning value.
- `set click_to_select_goat false` disables selection by clicking nameplates. Use `true` to enable it again. It starts enabled.
- `set unlimited_weapons true` saves a testing override that starts every weapon with unlimited ammo and no unlock delay. Run `reset` to apply it now. Use `set unlimited_weapons false` and `reset` to restore the original starting states.
- `set leaf_count <count>` sets the total number of leaves across all three layers. Use a whole number from 0 to 300. The default is 30.
- `load <filename>.png` loads a 1920×1080 level PNG from `levels/` and restarts the arena.
- `reset` reloads the current level.

### Test teams

- `team create [name]` creates a team and prints its numeric ID. Omit the name to use a default such as `Team 1`.
- `team name <id> <name>` renames a team, for example `team name 1 Hill Climbers`.
- `team add <id> <goat name>` adds a goat name, for example `team add 1 Billy Blue`. Each team can hold up to 12 goat names.
- `team list` shows team IDs, names, and rosters.

The console loads all test teams into memory and saves every successful change to `user://teams.cfg`. These commands manage test roster data independently of the goats in the arena.

On first launch, the console creates `Team1` and `Team2` if `teams.cfg` is missing. Each team has `Goat1` through `Goat12`.

`newmatch level2 team1 4 team2 6` starts a fresh arena on `levels/level2.png`. Provide two or more distinct teams by case-insensitive name or numeric ID from `team list`. Use IDs for names containing spaces. Follow each team with its goat count, a whole number from 1 to 12. Each team uses its saved goat names in order. Empty slots get temporary names such as `Goat1` and `Goat2`, skipping names already in use on that team. Each team draws a color from the shuffled `colors.cfg` palette. Colors repeat only if there are more teams than palette entries. The goats start at randomly assigned, separate spots on the terrain.

Each successful `newmatch` saves the level, teams, and per-team goat counts to `user://rematch.cfg`. Run `rematch` to start a fresh match with the saved level, teams, and goat counts, with new random spawn positions and team colors. During a match, `reset` restores its starting positions and terrain.

The active goat starts in goat-only mode. The camera holds at 2× on that goat for one second, then zooms out to 1× before returning control to the player.

The match shuffles the teams and the goats within each team. Teams take turns in that order, each sending out its next surviving goat. A team with fewer goats still gets one turn each time through the team order.

Walk, jump, and grapple before taking a shot. Firing a weapon starts a five-second retreat for the active goat. The Cannon starts retreat after its second shot. If the active goat takes damage, their controls end and the arena skips any remaining retreat. The arena waits for projectiles, explosions, dirt, mines, and goats to settle before the camera pans to each damaged goat and shows its health loss. If damage during the review drops a goat to zero health, it is removed in a rocket-sized explosion. The arena waits again after each death blast and includes any new damage in the review. The last team with goats wins, and a match with no survivors ends in a draw.

## Project layout

- [`goats/`](goats/) contains the arena, goat controller, missile, dirt drop, and wind effects.
- [`sim/terrain.gd`](sim/terrain.gd) stores and queries the terrain collision mask. [`view/terrain_view.gd`](view/terrain_view.gd) keeps the terrain artwork in sync with it.
- `levels/`, `sprites/`, and `assets/` contain runtime assets. `.files/` holds source artwork and development files.
