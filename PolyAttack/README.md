# PolyAttack development history

## February and March

| Snapshot | Description | Commit |
|---|---|---|
| 2025-02-05 16:26 | Aim and fire lasers from a 500-pixel square window | `64f4ae17` |
| 2025-02-06 00:26 | Adjust aiming and increase the firing delay to one second | `86cb4494` |
| 2025-02-06 14:58 | Separate the window, player and lasers into classes | `5b3159fc` |
| 2025-02-10 12:56 | Document how the window moves toward its target edges | `27f2cb16` |
| 2025-02-10 16:05 | Draw a reload indicator around the player | `5823ce53` |
| 2025-02-12 16:28 | Introduce enemies with health and laser damage | `5ba17120` |
| 2025-02-18 14:55 | Adjust diagonal movement speed | `d3bc79c6` |
| 2025-02-19 16:04 | Track wave timing and enemy death animations | `87435d92` |
| 2025-02-21 14:26 | Check for collisions between enemies and the player | `8dbce673` |
| 2025-02-26 | Window health, laser expansion and timed waves | `3175a2d2` |
| 2025-03-10 | Preserve the constant-shrink variant | `d7d3684c` |

## April

| Snapshot | Description | Commit |
|---|---|---|
| 2025-04-01 13:44 | Split enemy spawning, firing and reloading into functions | `d90f82e5` |
| 2025-04-01 14:59 | Track enemy types and laser capacity | `9551b313` |
| 2025-04-03 13:43 | Track enemy attack timing and target positions | `6f47a02f` |
| 2025-04-07 15:25 | Add knockback and more enemy types | `4be998f1` |
| 2025-04-09 13:18 | Define the size and health of type 7 enemies | `57aee893` |
| 2025-04-09 16:26 | Handle upgrade selections with mouse clicks | `5324e450` |
| 2025-04-10 14:52 | Separate damage types and tune starting equipment | `886e1292` |
| 2025-04-11 14:25 | Introduce laser scatter and poison | `beb28f33` |
| 2025-04-14 16:28 | Track enemies already hit by a laser | `19a0e485` |
| 2025-04-15 14:56 | Set damage and bounce counts for lightning | `151bd191` |
| 2025-04-23 13:01 | Define milestone waves and an area damage effect | `0a244836` |
| 2025-04-23 16:27 | Track escape timing and explosions | `553e1bf7` |
| 2025-04-25 14:18 | Implement the escape action | `42b22d2d` |
| 2025-04-29 14:55 | Set the PolyAttack window title and add a menu | `bc097fe8` |
| 2025-04-30 16:20 | Load the start button artwork | `85d2de2c` |

## May

| Snapshot | Description | Commit |
|---|---|---|
| 2025-05-01 14:57 | Rename the source header to PolyAttack and extend wave 26 | `c24e8871` |
| 2025-05-07 16:26 | Display damage numbers and track charged lasers | `ecf73ff9` |
| 2025-05-08 13:31 | Limit target range and revise upgrade descriptions | `9535d8f1` |
| 2025-05-14 16:26 | Expand the enemy roster and rebalance health | `ffaf29a7` |
| 2025-05-20 14:49 | Add confusion and extend waves to 40 | `5f6d1a6c` |
| 2025-05-21 16:17 | Count kills, damage dealt and shots fired | `cc8f3e02` |
| 2025-05-23 14:26 | Revise laser collisions at the screen boundary | `a0822ecd` |
| 2025-05-29 13:40 | Add enemy type 16 and laser shrink settings | `45fb4801` |
| 2025-05-29 14:57 | Time the attack cycle for enemy type -7 | `b892e832` |

## June

| Snapshot | Description | Commit |
|---|---|---|
| 2025-06-02 16:28 | Add explosive lasers and rainbow settings | `59f1241d` |
| 2025-06-03 14:59 | Distinguish boss summons from other enemies | `c7d2086b` |
| 2025-06-04 16:27 | Animate rainbow colors with elapsed time | `af721082` |
| 2025-06-05 UTC | Keep the arena playable inside a fixed window | `ed1d168d` |
| 2025-06-05 15:00 | Extend enemy types in the native window version | `07b18d4f` |
| 2025-06-06 | Package the June 6 sketch with the title and start button | `259ba715` |
