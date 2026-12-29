# Spring physics engine

Inspired by World of Goo, this project models connections between balls as springs. Open [index.html](JavaScript/index.html) locally in a browser alongside main.js. Drag a loose ball near others and release to connect it.

## Processing experiments

| Snapshot | Description | Commit |
|---|---|---|
| 2025-12-04 UTC | Gravity and wall contact | `daa57728` |
| 2025-12-04 UTC | Separate horizontal and vertical movement | `7ff980da` |
| 2025-12-05 UTC | Additional wall collision experiments | `07cb4552` |
| 2025-12-05 UTC | Three balls with two connections | `e7fe6a55` |
| 2025-12-09 UTC | Calculate 30 physics steps per frame | `c6a8d576` |
| 2025-12-09 UTC | Apply damping along the spring axis | `8a3d05e8` |
| 2025-12-11 UTC | Increase to 100 steps and add ball types | `78964997` |

## JavaScript rewrite

| Snapshot | Description | Commit |
|---|---|---|
| 2026-04-16 UTC | Scan all balls for collisions | `5e8694ce` |
| 2026-04-17 UTC | Rebuild a 50-unit spatial grid each tick | `1b98fd52` |
| 2026-04-18 UTC | Reuse cell memberships and mark duplicate candidates | `6b49fa22` |
| 2026-04-23 UTC | Connect balls and test triangles | `1ca5342a` |
| 2026-04-25 UTC | Handle dragged balls and degenerate triangles | `029b7c6b` |
| 2026-05-01 UTC | Add walls and awake states | `9a4b26e5` |
| 2026-05-08 UTC | Collect balls through pipes and show results | `6caa4916` |
| 2026-05-09 UTC | Constrain the camera while zooming | `41b22d86` |
| 2026-05-14 UTC | Display floating feedback | `60fe5570` |
| 2026-05-14 UTC | Refine wake-up and collection feedback | `a8248ae1` |
| 2026-05-16 UTC | Recover dragged balls embedded in walls | `77bcde5f` |
| 2026-05-21 UTC | Introduce saws | `a4949450` |
| 2026-05-28 | Preserve the final browser game and level menu | `835efb50` |
