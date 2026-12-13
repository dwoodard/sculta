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


## Batch 2 (floor clutter, furniture and extras)
Batch 1 modules (sleep_, tv_, desk_, deco_) are merged into feature/bedroom-scene and occupy their zones above. Do not enter them. There is no door: the left wall posters and window use that space.

| Module file | Prefix | Zone (x, y, z) |
|---|---|---|
| modules/floorclutter.sp | clut_ | Floor only, items under 0.4 m tall. Zone A: x -2.4..0.1, y 0.3..2.4. Zone B: x 0.1..3.0, y 1.8..2.4. Clothes piles (jeans, hoodie, tee, socks), sneakers, a slumped backpack with books spilling out, scattered cassettes and CD cases, an overflowing laundry basket |
| modules/furniture.sp | furn_ | Left wall only. Dresser x -3..-2.45, y 1.4..2.4, height at most 0.95 (drawer left open, clothes hanging out, junk on top under z 1.2). Low bookshelf x -3..-2.7, y 0.25..1.3, height at most 1.0, books stuffed in sideways and leaning. Lava lamp on top of the bookshelf, near y 0.7 |
| modules/misc.sp | misc_ | Beanbag chair x 0.2..1.2, y 0.4..1.7. Skateboard leaning on or lying next to the beanbag (inside that footprint). Trash can with overflowing trash at x 2.5..2.9, y -0.1..0.35 |
| modules/music.sp | music_ | x 1.7..2.9, y 0.5..1.7: an electric guitar leaning on an amp, a basketball, a small trophy and a shoebox on the floor |

Extra rules for batch 2: build every object at the origin, then rot/scale, then move into place (rot and scale act about the world origin). Keep every part inside its zone with 0.05 m margin. Output goes to /tmp/sculta-sessions/<name>-out, not elsewhere. Run the build exactly as `scenes/bedroom/build.sh /tmp/sculta-sessions/<name>-out <module>` with no cd, pipes or chaining, so the permission rule matches. `sculta render` drops thin 4 mm offsets at close range or head-on angles, so judge flat things from the iso camera.


## Batch 3: backyard (seen through the window)
| Module file | Prefix | Zone |
|---|---|---|
| modules/backyard.sp | yard_ | Outside the left wall: x -3.2..-30, y -14..14. The lawn top is z 0 (floor level). Nothing may touch or cross x -3.15 (the outer face of the left wall is x -3.1). Keep the window view (x < -3.2, y -0.3..1.3, z 1.1..2.3, looking toward -x) readable: do not put a tall object right against the wall in front of it. |

The window camera is cams/window.json (eye inside the room, looking out the window). build.sh renders it as OUT/window.png: judge the backyard from that image. Bright, saturated, storybook colors. A 90s suburban backyard: lawn, a wooden privacy fence about 12 m out (x about -15, 1.8 m high), trees whose crowns rise above the fence, a garden shed, a trampoline, a barbecue grill, a basketball hoop, flower beds, a garden hose, distant neighbor rooftops beyond the fence. Part names all start with yard_. Keep under 150 parts.


## Batch 4: ceiling fan (animated in the viewer)
| Module file | Prefix | Zone |
|---|---|---|
| modules/fan.sp | fan_ | Axis at x 0.0, y 0.6 (room center). Ceiling is z 3.0 (the cutaway has no ceiling slab, so the ceiling plate simply sits at z 2.98..3.0). Everything inside radius 0.7 m of the axis and z 2.3..3.0. |

Required part names (the viewer animates by name): `fan_motor` (the motor housing, exactly centered on the axis x 0.0, y 0.6: the viewer rotates the blades about its center), `fan_blades` (ONE part: all blades plus their iron arms unioned, symmetric about the axis, so it can spin as one piece), `fan_lamp_bulb` (emissive bulb: the viewer adds a warm point light at every part whose name ends in lamp_bulb), plus any other parts you like (fan_mount, fan_rod, fan_canopy, fan_light_bowl, fan_chain...). Everything except fan_blades is static.


## Batch 5: close the room (front and right walls) and dress them
The room is now closed. Walls: back y -2.6..-2.5 (existing), left x -3.1..-3.0 (existing), NEW front y 2.5..2.6 spanning x -3.1..3.1, NEW right x 3.0..3.1 spanning y -2.6..2.6. Interior faces are y = 2.5 (front) and x = 3.0 (right). Height 3 m, floor top z 0. There is no ceiling (the cutaway stays open from above).

The viewer hides a wall and everything that belongs to it when the camera is outside that wall, so every part that sits on a wall MUST use these name prefixes: front wall: `wall_front` (the wall itself) and `walls_front_*` for everything attached to it. Right wall: `wall_right` and `walls_right_*`. Nothing attached to those walls may use any other prefix.

| Module | Prefix(es) | Job |
|---|---|---|
| modules/walls.sp (W14) | `wall_front`, `wall_right`, `walls_front_*`, `walls_right_*`, `walls_baseboard_*` | The two wall slabs (exact part names wall_front and wall_right, same plaster material as room.sp wall_back: mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)), a door cut into wall_front at x 0.3..1.2, z 0..2.05, door frame and trim (walls_front_door_frame), a door slab ajar about 18 degrees (walls_front_door, hinge at x 1.2), doorknob, a dark gap behind it, baseboards on all four walls (walls_front_baseboard, walls_right_baseboard, walls_baseboard_back, walls_baseboard_left), light switch plate at x 1.45, z 1.25 on the front wall, two outlet plates, and extend the string lights: sagging wire plus bulbs along the top of the front and right walls at z about 2.85 (parts walls_front_wire, walls_front_bulbs, walls_right_wire, walls_right_bulbs; the viewer twinkles every part named walls_*_bulbs). |
| modules/frontwall.sp (W15) | `walls_front_dec_*` | Decor on the interior of the front wall (face at y 2.5). Items protrude at most 0.35 m (y 2.15..2.5), nothing standing on the floor. Keep out: the door and trim (x 0.15..1.3, z 0..2.2), the switch (x 1.35..1.55, z 1.15..1.35), and floor clutter. Ideas: coat hooks with a denim jacket and a backpack, a full-length mirror above the dresser (x -2.9..-2.2, z 1.2..2.2), a wall shelf with trophies and a snow globe, 90s movie and band posters, a calendar with scribbles, pennants, a basketball hoop over the door, a framed certificate, a dartboard. Messy and a bit crooked. |
| modules/rightwall.sp (W16) | `walls_right_dec_*` | Decor on the interior of the right wall (face at x 3.0). Items protrude at most 0.3 m (x 2.7..3.0), nothing standing on the floor, nothing below z 1.0 in y -2.5..-0.3 (the desk and its stuff are there). Keep out: the string-light line (z 2.75..2.9). Ideas: a big poster wall (band, skateboard, anime or movie), a wall clock stuck at a funny time, a shelf of CDs and cassettes, a framed collage of photos, a pull-down world map, a bulletin board with flyers, sports pennants, a tapestry flag, a wall-mounted record. Messy and crooked. |

All three use the same wall plaster material name when they need one. Keep every part watertight under the strict check.


## Batch 6: ceiling
The room now gets a ceiling. Exact part name for the slab: `ceiling` (x -3.1..3.1, y -2.6..2.6, z 3.0..3.1, plaster white material like the walls, slightly warmer). Everything attached to it is named `ceiling_*`. The viewer hides the slab and all `ceiling_*` parts whenever the camera is above it, and keeps a shadow-only copy so the lighting does not change. The ceiling fan (fan_mount at z 2.98..3.0) already hangs from it, so the slab sits directly on top of the fan mount without a hole. Contents: crown molding along the top of all four walls (`ceiling_crown_*`, z 2.9..3.0, protruding 0.08 from the wall faces), glow-in-the-dark star and planet stickers on the underside (`ceiling_stars`, `ceiling_planets`: emissive greenish-yellow, mat emissive_strength about 0.6, scattered unevenly, mostly over the bed), a smoke detector (`ceiling_smoke_detector`), a faint brown water stain (`ceiling_stain`, a thin discolored patch 0.004 under the slab), a vent grille, a few tape marks and a corner poster tab. Keep the string-light line (z 2.73..2.9) and the fan clear, and keep parts watertight under the strict check.
