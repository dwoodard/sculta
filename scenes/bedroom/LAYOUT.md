# Bedroom scene: layout contract (lead: main session)

1990s teenager's bedroom. Messy, scattered, uneven. Meters, Z-up, floor top z=0.
Room x -3..3, y -2.5..2.5, walls 3 m. Back wall face y=-2.5, left wall face x=-3.0.
Front (+y) and right (+x) are open. Window in the left wall: y -0.3..1.3, z 1.1..2.3.
room.sp holds the shell (floor, walls, window, glass). Do not edit it.

## Zones (each module stays inside its zone; no overlap with other modules)
| Module file | Prefix | Zone (x, y, z) |
|---|---|---|
| modules/sleeping.sp | sleep_ | x -3..-1.0, y -2.5..0.2. Back wall above the bed (x -3..-1.0, z 1.2..2.5) for posters |
| modules/tvwall.sp | tv_ | x -0.95..0.8, y -2.5..-0.3, back wall below z 1.3 |
| modules/desk.sp | desk_ | x 1.0..3.0, y -2.5..-0.3, back wall below z 1.25 |
| modules/deco.sp | deco_ | Walls only plus ceiling edge. Back wall above z 1.4 for x -0.95..0.8 and x 1.0..3.0. Left wall y 1.4..2.4 (posters), y -2.0..-1.1 z 1.2..1.8 (corkboard). String lights along the top edge (z about 2.85) of back and left walls |

The floor in the middle (y > 0.2) is reserved for the next batch of floor clutter. Keep it clear.

## Rules for a module file
- A module is a script of named parts only. Every part name starts with the module prefix, including helpers (`def sleep_pillow(...)`).
- No `del`, no scalars shared with other modules, no `load()`. Do not rely on room.sp names except the geometry numbers above.
- Wall-mounted flat things (posters) sit 0.004 m off the wall face to avoid z-fighting.
- Sculta syntax gotchas: nested comprehensions are not supported (use one `range` with `%` and `floor`, or `for (x, y) in [...]`). A list of meshes piped to `mat` becomes one union, so give every differently colored item its own named part. Repeat the exact `mat("name", ...)` arguments when reusing a material name. Overlap joined solids slightly (0.002 to 0.02) rather than touching at a plane. `thread`, `text3d` and `load` are available but not needed.
- Make it messy: rotate things a few degrees (`rot(0, 0, deg)`), tilt items, use `rand(i, seed)` for repeatable scatter, leave drawers open, let things lean. Nothing should be perfectly aligned.
- Colors should read as 90s: beige plastic, neon accents, faded band-poster colors, dark-green and maroon bedding, denim blue.
- Strict watertight check must pass (`WT=ok NM=0`). Never use `--no-strict`.

## Build and check
```sh
scenes/bedroom/build.sh /tmp/<your-name>-out <your-module-name>   # module name without .sp
```
Open `/tmp/<your-name>-out/iso.png`. Add `scenes/bedroom/cams/close.json` (same format as iso.json, your own eye and target) for a close-up of your zone and look at the result. Sculta binary: /Users/dustin/projects/sculta/target/release/sculta (override with SCULTA=).
