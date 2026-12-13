# Sleeping corner: bed, nightstand, posters. Zone x -3..-1.0, y -2.5..0.2. Prefix sleep_.

def sleep_blob(r, sx, sy, sz, x, y, z) = sphere(r, segs=14, rings=8) | scale(sx, sy, sz) | move(x, y, z)
def sleep_tb(w, d, h, rx, ry, rz, x, y, z) = box(w, d, h) | rot(rx, ry, rz) | move(x, y, z)

# ---- bed: x -2.95..-2.0, y -2.48..-0.48 (head on the back wall)
sleep_bed_frame = union([
    box(0.95, 2.0, 0.12, at=(-2.475, -1.48, 0.22)),
    box(0.06, 0.06, 0.2, at=(-2.92, -2.45, 0.1)),
    box(0.06, 0.06, 0.2, at=(-2.03, -2.45, 0.1)),
    box(0.06, 0.06, 0.2, at=(-2.92, -0.52, 0.1)),
    box(0.06, 0.06, 0.2, at=(-2.03, -0.52, 0.1)),
    box(0.95, 0.05, 0.75, at=(-2.475, -2.465, 0.45)),
    box(0.95, 0.05, 0.45, at=(-2.475, -0.505, 0.33))
  ]) | mat("bed_pine", color=(0.55, 0.38, 0.22), roughness=0.8)

sleep_mattress = box(0.88, 1.92, 0.16, at=(-2.475, -1.48, 0.36)) | bevel(vertical, 0.04, segs=2)
  | mat("mattress_sheet", color=(0.78, 0.76, 0.7), roughness=1.0)

def sleep_slab(w, d, h, r, rx, ry, rz, x, y, z) = box(w, d, h) | bevel(all, r, segs=2) | rot(rx, ry, rz) | move(x, y, z)

# comforter: beveled slab ending inside the footboard, lumps, a side flap hanging over the right edge, a folded corner
sleep_comforter = union([
    sleep_slab(0.9, 1.15, 0.09, 0.035, 0, 0, 2, -2.47, -1.15, 0.49),
    sleep_blob(0.17, 1.1, 1.3, 0.55, -2.6, -1.3, 0.54),
    sleep_blob(0.15, 1.2, 1.0, 0.5, -2.3, -1.0, 0.54),
    sleep_blob(0.14, 1.3, 1.1, 0.5, -2.45, -1.55, 0.53),
    sleep_slab(0.05, 0.55, 0.3, 0.015, 0, -10, 0, -1.995, -1.2, 0.36),
    sleep_slab(0.35, 0.22, 0.04, 0.012, 4, 0, -20, -2.65, -0.75, 0.545)
  ]) | mat("comforter_green", color=(0.1, 0.3, 0.2), roughness=1.0)

# tangled sheet: bunched on the mattress by the pillow, one end hanging off the right edge
sleep_sheet = union([
    sleep_blob(0.14, 1.3, 1.0, 0.3, -2.3, -1.85, 0.47),
    sleep_blob(0.1, 1.2, 1.3, 0.35, -2.45, -1.78, 0.47),
    sleep_slab(0.16, 0.4, 0.025, 0.008, 0, 0, 8, -2.11, -1.9, 0.452),
    sleep_slab(0.025, 0.3, 0.24, 0.008, 0, -6, 0, -2.025, -1.9, 0.34)
  ]) | mat("sheet_blue", color=(0.62, 0.72, 0.82), roughness=1.0)

# hoodie thrown across the foot of the bed, sleeve hanging off the right edge
sleep_hoodie = union([
    sleep_slab(0.42, 0.38, 0.07, 0.025, 0, 0, -18, -2.3, -0.78, 0.56),
    sleep_blob(0.12, 1.2, 0.8, 0.5, -2.36, -0.6, 0.58),
    sleep_slab(0.3, 0.1, 0.05, 0.015, 0, 0, -10, -2.1, -0.8, 0.56),
    sleep_slab(0.06, 0.1, 0.28, 0.02, 0, -6, 0, -1.995, -0.8, 0.42),
    sleep_slab(0.3, 0.1, 0.05, 0.015, 0, 0, 20, -2.6, -0.75, 0.56)
  ]) | mat("hoodie_maroon", color=(0.45, 0.1, 0.15), roughness=1.0)

sleep_pillow = union([
    sleep_blob(0.2, 1.3, 1.05, 0.55, 0, 0, 0),
    sleep_blob(0.14, 1.1, 1.0, 0.6, 0.18, 0.05, -0.01)
  ]) | rot(0, 0, 8) | move(-2.55, -2.2, 0.55) | mat("pillow_case", color=(0.85, 0.82, 0.7), roughness=1.0)

sleep_pillow_floor = union([
    sleep_blob(0.2, 1.3, 1.0, 0.38, 0, 0, 0),
    sleep_blob(0.12, 1.0, 1.0, 0.4, 0.12, 0.05, -0.01)
  ]) | rot(0, 0, 37) | move(-1.55, -0.85, 0.07)
  | mat("pillow_floor_case", color=(0.7, 0.72, 0.8), roughness=1.0)

# ---- nightstand at x -1.95..-1.4, y -2.45..-2.0
sleep_stand = union([
    box(0.5, 0.42, 0.04, at=(-1.72, -2.28, 0.5)),
    box(0.04, 0.4, 0.48, at=(-1.95, -2.28, 0.26)),
    box(0.04, 0.4, 0.48, at=(-1.49, -2.28, 0.26)),
    box(0.5, 0.02, 0.48, at=(-1.72, -2.47, 0.26)),
    box(0.5, 0.4, 0.03, at=(-1.72, -2.28, 0.03)),
    box(0.5, 0.4, 0.03, at=(-1.72, -2.28, 0.25))
  ]) | mat("stand_wood", color=(0.5, 0.33, 0.2), roughness=0.7)
sleep_stand_drawer = sleep_tb(0.42, 0.03, 0.17, 0, 0, 3, -1.72, -2.075, 0.37)
  | mat("stand_drawer", color=(0.58, 0.4, 0.25), roughness=0.7)
sleep_stand_knob = sphere(0.015, segs=8, rings=6, at=(-1.72, -2.05, 0.37))
  | mat("brass_knob", color=(0.8, 0.65, 0.3), metallic=0.8, roughness=0.3)

sleep_lamp_base = cyl(0.06, 0.18, at=(-1.88, -2.3, 0.61))
  | mat("lamp_base", color=(0.35, 0.2, 0.15), roughness=0.5)
sleep_lamp_shade = cone(0.09, 0.14, 0.15) | move(-1.88, -2.3, 0.78) | rot(0, 0, 0)
  | mat("lamp_shade", color=(0.95, 0.85, 0.55), emissive=(0.9, 0.75, 0.4), emissive_strength=0.5, roughness=0.9)

sleep_clock_body = sleep_tb(0.14, 0.06, 0.07, 0, 0, -12, -1.65, -2.2, 0.555)
  | mat("clock_plastic", color=(0.12, 0.12, 0.13), roughness=0.5)
sleep_clock_digits = sleep_tb(0.09, 0.01, 0.035, 0, 0, -12, -1.65, -2.2, 0.555) | move(0.007, -0.033, 0.004)
  | mat("clock_red", color=(1.0, 0.1, 0.05), emissive=(1.0, 0.1, 0.05), emissive_strength=3.0)

sleep_soda_can = cyl(0.033, 0.12) | rot(4, 0, 0) | move(-1.55, -2.1, 0.6)
  | mat("soda_red", color=(0.8, 0.1, 0.1), metallic=0.6, roughness=0.35)
sleep_cassette = sleep_tb(0.11, 0.07, 0.015, 0, 0, 25, -1.5, -2.33, 0.527)
  | mat("cassette_black", color=(0.1, 0.1, 0.1), roughness=0.5)
sleep_cassette_label = sleep_tb(0.07, 0.045, 0.004, 0, 0, 25, -1.5, -2.33, 0.537)
  | mat("cassette_label", color=(0.9, 0.85, 0.7), roughness=0.8)

# ---- posters on the back wall (face y=-2.5), 0.004 off the wall; layers stack outward
# def: thin panel in poster-local coords (lx, lz from poster center), layer k, tilt a, poster center (cx, cz)
def sleep_pp(w, h, lx, lz, k, a, cx, cz) = box(w, 0.004, h, at=(lx, 0.004 * k, lz)) | rot(0, a, 0) | move(cx, -2.494, cz)

# poster 1: band (black, neon stripes), center (-2.7, 2.0), 0.5 x 0.7
sleep_poster1 = sleep_pp(0.5, 0.7, 0, 0, 0, 3, -2.7, 2.0) | mat("p1_black", color=(0.08, 0.08, 0.1), roughness=0.9)
sleep_p1_pink = sleep_pp(0.4, 0.07, 0, 0.18, 1, 3, -2.7, 2.0) | mat("p1_pink", color=(1.0, 0.2, 0.6), roughness=0.9)
sleep_p1_cyan = sleep_pp(0.4, 0.07, 0, 0.08, 1, 3, -2.7, 2.0) | mat("p1_cyan", color=(0.1, 0.9, 0.95), roughness=0.9)
sleep_p1_yellow = sleep_pp(0.3, 0.1, 0, -0.2, 1, 3, -2.7, 2.0) | mat("p1_yellow", color=(0.98, 0.9, 0.15), roughness=0.9)

# poster 2: moon on deep purple, center (-2.15, 1.95), 0.45 x 0.6
sleep_poster2 = sleep_pp(0.45, 0.6, 0, 0, 0, -4, -2.15, 1.95) | mat("p2_purple", color=(0.22, 0.1, 0.42), roughness=0.9)
sleep_p2_moon = cyl(0.1, 0.004, segs=32, axis=y, at=(0.03, 0.008, 0.08))
  | cut(cyl(0.085, 0.02, segs=32, axis=y, at=(0.07, 0.008, 0.1)))
  | rot(0, -4, 0) | move(-2.15, -2.494, 1.95)
  | mat("p2_moon", color=(0.95, 0.93, 0.75), roughness=0.9)
sleep_p2_stars = union([
    box(0.012, 0.004, 0.012, at=(-0.14, 0.008, 0.2)),
    box(0.01, 0.004, 0.01, at=(0.12, 0.008, 0.24)),
    box(0.008, 0.004, 0.008, at=(-0.1, 0.008, 0.02)),
    box(0.01, 0.004, 0.01, at=(0.16, 0.008, -0.08))
  ]) | rot(0, -4, 0) | move(-2.15, -2.494, 1.95) | mat("p2_moon", color=(0.95, 0.93, 0.75), roughness=0.9)
sleep_p2_stripe = sleep_pp(0.36, 0.05, 0, -0.2, 1, -4, -2.15, 1.95) | mat("p2_orange", color=(0.95, 0.5, 0.15), roughness=0.9)

# poster 3: red sports car on teal, center (-1.55, 2.05), 0.5 x 0.4
sleep_poster3 = sleep_pp(0.5, 0.4, 0, 0, 0, 2, -1.55, 2.05) | mat("p3_teal", color=(0.1, 0.55, 0.55), roughness=0.9)
sleep_p3_body = sleep_pp(0.36, 0.07, 0, -0.03, 1, 2, -1.55, 2.05) | mat("p3_red", color=(0.85, 0.12, 0.12), roughness=0.9)
sleep_p3_cabin = sleep_pp(0.18, 0.06, -0.02, 0.03, 1, 2, -1.55, 2.05) | mat("p3_red", color=(0.85, 0.12, 0.12), roughness=0.9)
sleep_p3_wheels = sleep_pp(0.07, 0.07, -0.11, -0.08, 2, 2, -1.55, 2.05) | mat("p3_wheel", color=(0.05, 0.05, 0.05), roughness=0.9)
sleep_p3_wheels2 = sleep_pp(0.07, 0.07, 0.11, -0.08, 2, 2, -1.55, 2.05) | mat("p3_wheel", color=(0.05, 0.05, 0.05), roughness=0.9)

# poster 4: small faded magazine page, orange/cream, center (-1.25, 1.55), 0.25 x 0.33
sleep_poster4 = sleep_pp(0.25, 0.33, 0, 0, 0, -7, -1.25, 1.55) | mat("p4_cream", color=(0.93, 0.85, 0.65), roughness=0.9)
sleep_p4_block = sleep_pp(0.18, 0.12, 0, 0.06, 1, -7, -1.25, 1.55) | mat("p4_orange", color=(0.9, 0.4, 0.15), roughness=0.9)

# ---- sneakers on the floor by the foot of the bed
def sleep_shoe_upper(a, tip, x, y, z) = union([
    sleep_blob(0.1, 1.1, 0.8, 0.55, -0.03, 0, 0.06),
    sleep_blob(0.07, 1.0, 0.95, 0.6, 0.09, 0, 0.05),
    sleep_blob(0.06, 1.0, 1.0, 1.3, -0.1, 0, 0.09)
  ]) | rot(tip, 0, 0) | rot(0, 0, a) | move(x, y, z)
def sleep_shoe_sole(a, tip, x, y, z) = box(0.29, 0.105, 0.035) | bevel(all, 0.014, segs=2) | rot(tip, 0, 0) | rot(0, 0, a) | move(x, y, z)

sleep_shoe1_upper = sleep_shoe_upper(28, 0, -1.85, -0.2, 0) | mat("shoe_red", color=(0.75, 0.1, 0.15), roughness=0.8)
sleep_shoe1_sole = sleep_shoe_sole(28, 0, -1.85, -0.2, 0.018) | mat("shoe_sole", color=(0.92, 0.9, 0.85), roughness=0.7)
sleep_shoe2_upper = sleep_shoe_upper(-35, 0, -1.5, -0.38, 0) | mat("shoe_red", color=(0.75, 0.1, 0.15), roughness=0.8)
sleep_shoe2_sole = sleep_shoe_sole(-35, 0, -1.5, -0.38, 0.018) | mat("shoe_sole", color=(0.92, 0.9, 0.85), roughness=0.7)
