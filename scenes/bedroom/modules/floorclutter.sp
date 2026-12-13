# Floor clutter. Zone A x -2.4..0.1, y 0.3..2.4. Zone B x 0.1..3.0, y 1.8..2.4. Prefix clut_.

def clut_slab(w, d, h, r, rx, ry, rz, x, y, z) = box(w, d, h) | bevel(all, r, segs=2) | rot(rx, ry, rz) | move(x, y, z)
def clut_blob(r, sx, sy, sz, x, y, z) = sphere(r, segs=14, rings=8) | scale(sx, sy, sz) | move(x, y, z)

# ---- jeans: two legs, one bent at the knee, waistband, fly, pockets, worn knee, cuffs. Built at origin, rot, move.
clut_jeans = union([
    tube([(0, 0.04, 0), (0.25, 0.045, 0), (0.48, 0.03, 0)], r=0.05) | scale(1, 1, 0.6),
    tube([(0, -0.04, 0), (0.22, -0.05, 0), (0.36, -0.1, 0), (0.46, -0.2, 0)], r=0.048) | scale(1, 1, 0.6)
  ]) | rot(0, 0, 25) | move(-1.45, 1.55, 0.03) | mat("denim_blue", color=(0.2, 0.31, 0.52), roughness=1.0)
clut_jeans_waist = box(0.04, 0.17, 0.07, at=(-0.01, 0, 0)) | bevel(all, 0.01, segs=2)
  | rot(0, 0, 25) | move(-1.45, 1.55, 0.03) | mat("denim_dark", color=(0.13, 0.2, 0.36), roughness=1.0)
clut_jeans_pockets = union([
    box(0.07, 0.06, 0.008, at=(0.11, 0.045, 0.031)) | bevel(all, 0.003, segs=1),
    box(0.07, 0.06, 0.008, at=(0.11, -0.045, 0.031)) | bevel(all, 0.003, segs=1)
  ]) | rot(0, 0, 25) | move(-1.45, 1.55, 0.03) | mat("denim_pocket", color=(0.17, 0.27, 0.46), roughness=1.0)
clut_jeans_stitch = union([
    box(0.06, 0.004, 0.004, at=(0.12, 0.045, 0.036)),
    box(0.06, 0.004, 0.004, at=(0.12, -0.045, 0.036)),
    box(0.045, 0.004, 0.004, at=(0.1, 0.045, 0.036)),
    box(0.045, 0.004, 0.004, at=(0.1, -0.045, 0.036)),
    box(0.07, 0.006, 0.004, at=(0.04, 0, 0.02))
  ]) | rot(0, 0, 25) | move(-1.45, 1.55, 0.03) | mat("stitch_orange", color=(0.9, 0.6, 0.15), roughness=0.8)
clut_jeans_knee = box(0.1, 0.1, 0.01, at=(0.28, 0.045, 0.029)) | bevel(all, 0.004, segs=1)
  | rot(0, 0, 25) | move(-1.45, 1.55, 0.03) | mat("denim_worn", color=(0.33, 0.46, 0.68), roughness=1.0)
clut_jeans_cuffs = union([
    tube([(0.44, 0.0365, 0), (0.49, 0.03, 0)], r=0.054) | scale(1, 1, 0.6),
    tube([(0.41, -0.15, 0), (0.47, -0.21, 0)], r=0.053) | scale(1, 1, 0.6)
  ]) | rot(0, 0, 25) | move(-1.45, 1.55, 0.03) | mat("denim_cuff", color=(0.4, 0.52, 0.72), roughness=1.0)
clut_jeans_button = cyl(0.012, 0.008, at=(-0.012, 0, 0.037)) | rot(0, 0, 25) | move(-1.45, 1.55, 0.03)
  | mat("brass_button", color=(0.8, 0.65, 0.25), metallic=0.8, roughness=0.4)

# ---- hoodie (gray): body, two sleeves at different angles, hood, kangaroo pocket, drawstring. Local y = body length.
clut_hoodie = union([
    box(0.34, 0.36, 0.05, at=(0, 0, 0.025)) | bevel(all, 0.02, segs=2),
    tube([(0.14, 0.12, 0.0375), (0.26, 0.1, 0.0375), (0.36, 0.02, 0.0375), (0.4, -0.1, 0.0375)], r=0.035) | scale(1, 1, 0.8),
    tube([(-0.14, 0.12, 0.0375), (-0.26, 0.16, 0.0375), (-0.38, 0.14, 0.0375), (-0.46, 0.06, 0.0375)], r=0.035) | scale(1, 1, 0.8),
    sphere(0.1, segs=16, rings=10) | scale(1.0, 0.85, 0.28) | move(0, 0.2, 0.02)
  ]) | rot(0, 0, -25) | move(-1.85, 0.85, 0.01) | mat("hoodie_gray", color=(0.52, 0.53, 0.56), roughness=1.0)
clut_hoodie_trim = union([
    box(0.345, 0.035, 0.054, at=(0, -0.1775, 0.027)) | bevel(all, 0.01, segs=1),
    tube([(0.383, -0.05, 0.0375), (0.403, -0.11, 0.0375)], r=0.038) | scale(1, 1, 0.8),
    tube([(-0.42, 0.1, 0.0375), (-0.465, 0.055, 0.0375)], r=0.038) | scale(1, 1, 0.8)
  ]) | rot(0, 0, -25) | move(-1.85, 0.85, 0.01) | mat("hoodie_dark", color=(0.3, 0.31, 0.34), roughness=1.0)
clut_hoodie_pocket = box(0.2, 0.1, 0.01, at=(0, -0.06, 0.053)) | bevel(all, 0.003, segs=1)
  | rot(0, 0, -25) | move(-1.85, 0.85, 0.01) | mat("hoodie_pocket", color=(0.46, 0.47, 0.5), roughness=1.0)
clut_hoodie_hood_inner = sphere(0.06, segs=14, rings=8) | scale(1, 0.8, 0.25) | move(0, 0.2, 0.036)
  | rot(0, 0, -25) | move(-1.85, 0.85, 0.01) | mat("hoodie_inner", color=(0.2, 0.2, 0.23), roughness=1.0)
clut_hoodie_strings = union([
    tube([(-0.03, 0.125, 0.056), (-0.036, 0.05, 0.057), (-0.03, -0.01, 0.055)], r=0.005),
    tube([(0.03, 0.125, 0.056), (0.038, 0.06, 0.057), (0.04, 0.0, 0.055)], r=0.005),
    sphere(0.008, segs=8, rings=6) | move(-0.03, -0.015, 0.055),
    sphere(0.008, segs=8, rings=6) | move(0.04, -0.008, 0.055)
  ]) | rot(0, 0, -25) | move(-1.85, 0.85, 0.01) | mat("drawstring_white", color=(0.9, 0.9, 0.85), roughness=0.9)

# ---- tee (faded red): T-shape, collar ring, 90s chest graphic from four thin panels
clut_tee = union([
    extrude2d([(-0.13, -0.15), (0.14, -0.15), (0.13, 0.1), (0.07, 0.15), (-0.07, 0.15), (-0.13, 0.1)], 0, 0.024),
    extrude2d([(0.12, 0.15), (0.12, 0.03), (0.27, -0.02), (0.31, 0.08)], 0.001, 0.02),
    extrude2d([(-0.12, 0.15), (-0.12, 0.02), (-0.2, -0.1), (-0.3, -0.04), (-0.27, 0.1)], 0.001, 0.02)
  ]) | rot(0, 0, 15) | move(-0.4, 0.72, 0) | mat("tee_faded_red", color=(0.62, 0.2, 0.18), roughness=1.0)
clut_tee_collar = torus(0.065, 0.01, segs=20, rings=8) | scale(1, 0.5, 1) | move(0, 0.15, 0.02)
  | rot(0, 0, 15) | move(-0.4, 0.72, 0) | mat("tee_collar", color=(0.42, 0.12, 0.11), roughness=1.0)
clut_tee_g1 = box(0.15, 0.08, 0.004, at=(0, 0.02, 0.026)) | rot(0, 0, 15) | move(-0.4, 0.72, 0)
  | mat("tee_g_yellow", color=(0.95, 0.8, 0.15), roughness=0.9)
clut_tee_g2 = box(0.1, 0.03, 0.004, at=(0, 0.03, 0.03)) | rot(0, 0, 15) | move(-0.4, 0.72, 0)
  | mat("tee_g_cyan", color=(0.1, 0.75, 0.85), roughness=0.9)
clut_tee_g3 = box(0.15, 0.008, 0.004, at=(0, -0.03, 0.03)) | rot(0, 0, 15) | move(-0.4, 0.72, 0)
  | mat("tee_g_black", color=(0.08, 0.08, 0.1), roughness=0.9)
clut_tee_g4 = box(0.04, 0.04, 0.004, at=(0.05, 0.015, 0.034)) | rot(0, 0, 15) | move(-0.4, 0.72, 0)
  | mat("tee_g_magenta", color=(0.9, 0.2, 0.6), roughness=0.9)

# ---- socks
clut_socks_white = union([
    clut_slab(0.2, 0.07, 0.035, 0.012, 0, 0, 20, -2.15, 1.3, 0.019),
    clut_slab(0.09, 0.075, 0.045, 0.015, 0, 0, 20, -2.24, 1.27, 0.024),
    clut_slab(0.19, 0.065, 0.03, 0.01, 0, 0, -50, -2.0, 1.5, 0.017),
    clut_slab(0.08, 0.07, 0.04, 0.014, 0, 0, -50, -1.96, 1.55, 0.02)
  ]) | mat("sock_white", color=(0.88, 0.88, 0.84), roughness=1.0)

clut_socks_neon = union([
    clut_slab(0.2, 0.07, 0.035, 0.012, 0, 0, -30, -0.2, 1.1, 0.019),
    clut_slab(0.09, 0.075, 0.045, 0.015, 0, 0, -30, -0.28, 1.15, 0.024),
    clut_slab(0.18, 0.065, 0.03, 0.01, 0, 0, 80, -0.12, 1.3, 0.017)
  ]) | mat("sock_neon_green", color=(0.35, 0.95, 0.2), roughness=1.0)

# ---- sneakers: shared local parts (toe +x) built at origin, then rot and move per shoe.
_shoe_sole = extrude2d([(-0.15, -0.03), (-0.13, -0.047), (-0.05, -0.045), (0.05, -0.05), (0.12, -0.045), (0.15, -0.025), (0.15, 0.025), (0.12, 0.045), (0.05, 0.05), (-0.05, 0.045), (-0.13, 0.047), (-0.15, 0.03)], 0, 0.03)
_shoe_upper = extrude2d([(-0.14, 0.03), (0.14, 0.03), (0.145, 0.045), (0.11, 0.06), (0.05, 0.07), (0.02, 0.095), (-0.02, 0.105), (-0.1, 0.11), (-0.14, 0.1), (-0.15, 0.06)], -0.042, 0.042)
  | bevel(all, 0.008, segs=1) | rot(90, 0, 0)
_shoe_cap = sphere(0.05, segs=16, rings=10) | scale(1.0, 0.88, 0.6) | move(0.095, 0, 0.045)
_shoe_tongue = box(0.06, 0.04, 0.008) | rot(0, 25, 0) | move(0, 0, 0.108)
_shoe_laces = union([
    tube([(0.02, -0.034, 0.097), (0.02, 0, 0.101), (0.02, 0.034, 0.097)], r=0.004),
    tube([(0.035, -0.034, 0.085), (0.035, 0, 0.089), (0.035, 0.034, 0.085)], r=0.004),
    tube([(0.05, -0.034, 0.073), (0.05, 0, 0.077), (0.05, 0.034, 0.073)], r=0.004),
    tube([(0.065, -0.034, 0.068), (0.065, 0, 0.072), (0.065, 0.034, 0.068)], r=0.004)
  ])
_shoe_stripe = union([
    extrude2d([(-0.09, 0.045), (0.03, 0.052), (0.055, 0.064), (0, 0.078), (-0.09, 0.07)], 0.04, 0.046) | rot(90, 0, 0),
    extrude2d([(-0.09, 0.045), (0.03, 0.052), (0.055, 0.064), (0, 0.078), (-0.09, 0.07)], -0.046, -0.04) | rot(90, 0, 0)
  ])
_shoe_tread = union([box(0.012, 0.075, 0.006, at=(-0.12 + 0.03 * i, 0, 0)) for i in range(9)] + [box(0.25, 0.008, 0.006)])

clut_sneaker_a_sole = _shoe_sole | rot(0, 0, 35) | move(-1.1, 0.5, 0) | mat("sole_offwhite", color=(0.85, 0.83, 0.74), roughness=0.9)
clut_sneaker_a_upper = _shoe_upper | rot(0, 0, 35) | move(-1.1, 0.5, 0) | mat("sneaker_black", color=(0.1, 0.1, 0.12), roughness=0.9)
clut_sneaker_a_trim = union([_shoe_cap, _shoe_tongue, _shoe_laces, _shoe_stripe]) | rot(0, 0, 35) | move(-1.1, 0.5, 0) | mat("sneaker_white", color=(0.92, 0.92, 0.9), roughness=0.9)
# flipped: sole up, tread visible
clut_sneaker_b_sole = _shoe_sole | rot(180, 0, 0) | rot(0, 0, -60) | move(-1.75, 1.95, 0.12) | mat("sole_offwhite", color=(0.85, 0.83, 0.74), roughness=0.9)
clut_sneaker_b_tread = _shoe_tread | rot(180, 0, 0) | rot(0, 0, -60) | move(-1.75, 1.95, 0.12) | mat("tread_gray", color=(0.25, 0.25, 0.27), roughness=0.9)
clut_sneaker_b_upper = _shoe_upper | rot(180, 0, 0) | rot(0, 0, -60) | move(-1.75, 1.95, 0.12) | mat("sneaker_red", color=(0.7, 0.12, 0.14), roughness=0.9)
clut_sneaker_b_trim = union([_shoe_cap, _shoe_tongue, _shoe_laces, _shoe_stripe]) | rot(180, 0, 0) | rot(0, 0, -60) | move(-1.75, 1.95, 0.12) | mat("sneaker_white", color=(0.92, 0.92, 0.9), roughness=0.9)

# ---- slumped backpack with books spilling out (built at origin, then rotated and moved as one frame)

clut_backpack = union([
    box(0.3, 0.4, 0.14, at=(0, 0, 0.09)) | bevel(all, 0.04, segs=2),
    clut_blob(0.1, 1.2, 1.4, 0.45, 0.02, 0.12, 0.13)
  ]) | rot(4, -3, 0) | rot(0, 0, -30) | move(-0.55, 1.65, 0) | mat("pack_navy", color=(0.14, 0.17, 0.4), roughness=0.9)
clut_backpack_pocket = clut_slab(0.22, 0.2, 0.07, 0.025, 4, -3, 0, 0, -0.07, 0.19) | rot(0, 0, -30) | move(-0.55, 1.65, 0)
  | mat("pack_neon_teal", color=(0.1, 0.8, 0.75), roughness=0.9)
clut_backpack_straps = union([
    tube([(-0.09, 0.12, 0.14), (-0.14, 0.28, 0.04), (-0.06, 0.45, 0.014)], r=0.012),
    tube([(0.09, 0.12, 0.14), (0.16, 0.25, 0.05), (0.2, 0.4, 0.014)], r=0.012)
  ]) | rot(0, 0, -30) | move(-0.55, 1.65, 0) | mat("strap_black", color=(0.06, 0.06, 0.07), roughness=0.9)
clut_book_red = clut_slab(0.16, 0.22, 0.035, 0.006, 0, 0, 12, 0, 0.36, 0.018) | rot(0, 0, -30) | move(-0.55, 1.65, 0)
  | mat("book_red", color=(0.7, 0.12, 0.12), roughness=0.8)
clut_book_green = clut_slab(0.15, 0.21, 0.03, 0.006, 0, 0, -35, 0.2, 0.4, 0.016) | rot(0, 0, -30) | move(-0.55, 1.65, 0)
  | mat("book_green", color=(0.12, 0.45, 0.25), roughness=0.8)
clut_book_yellow = clut_slab(0.13, 0.19, 0.025, 0.005, 0, 0, 70, -0.12, 0.55, 0.014) | rot(0, 0, -30) | move(-0.55, 1.65, 0)
  | mat("book_yellow", color=(0.95, 0.82, 0.15), roughness=0.8)
clut_book_blue = clut_slab(0.17, 0.23, 0.03, 0.006, 0, 0, -20, 0.03, 0.36, 0.05) | rot(0, 0, -30) | move(-0.55, 1.65, 0)
  | mat("book_blue", color=(0.15, 0.25, 0.7), roughness=0.8)

# ---- cassettes and CD cases (repeatable scatter on a jittered grid so none overlap)
def clut_cass(i) = box(0.11, 0.07, 0.016) | rot(0, 0, (rand(i, 5) - 0.5) * 80) | move(-1.3 + (i % 3) * 0.2 + (rand(i, 6) - 0.5) * 0.04, 0.9 + floor(i / 3) * 0.15 + (rand(i, 7) - 0.5) * 0.03, 0.008)
def clut_cd(i) = box(0.142, 0.125, 0.011) | rot(0, 0, (rand(i, 8) - 0.5) * 50) | move(-1.35 + i * 0.2, 2.2 + (rand(i, 9) - 0.5) * 0.05, 0.0055)

clut_cassettes = union([clut_cass(i) for i in range(6)])
  | mat("cassette_black", color=(0.08, 0.08, 0.09), roughness=0.6)
clut_cassette_neon = box(0.11, 0.07, 0.016) | rot(0, 0, 62) | move(-0.78, 1.05, 0.008)
  | mat("cassette_neon_pink", color=(1.0, 0.25, 0.65), roughness=0.6)
clut_cd_cases = union([clut_cd(i) for i in range(3)])
  | mat("cd_case_clear", color=(0.75, 0.82, 0.85), roughness=0.3)

# ---- overflowing laundry basket in Zone B
clut_basket = cyl(0.22, 0.28, segs=24, z0=0) | shell(0.015, open_top=true) | move(2.0, 2.08, 0)
  | mat("basket_lightblue", color=(0.45, 0.65, 0.8), roughness=0.5)
clut_bk_tee_yellow = union([
    clut_blob(0.11, 1.3, 1.0, 0.65, 1.93, 2.05, 0.29),
    clut_slab(0.1, 0.07, 0.025, 0.01, 0, 0, 30, 1.8, 2.1, 0.3)
  ]) | mat("bk_tee_neon_yellow", color=(0.95, 0.95, 0.2), roughness=1.0)
clut_bk_jeans = union([
    clut_blob(0.1, 1.2, 1.1, 0.6, 2.08, 2.12, 0.3),
    clut_slab(0.1, 0.05, 0.2, 0.015, 0, -8, 0, 2.23, 2.1, 0.2)
  ]) | mat("bk_denim", color=(0.2, 0.31, 0.52), roughness=1.0)
clut_bk_sheet_white = union([
    clut_blob(0.09, 1.3, 1.0, 0.6, 2.0, 2.18, 0.3),
    clut_slab(0.12, 0.03, 0.16, 0.01, 8, 0, 0, 1.98, 2.3, 0.2)
  ]) | mat("bk_white", color=(0.9, 0.9, 0.86), roughness=1.0)
clut_bk_sock_red = clut_slab(0.1, 0.05, 0.03, 0.01, 0, 0, 40, 1.86, 2.2, 0.31)
  | mat("bk_sock_red", color=(0.85, 0.15, 0.2), roughness=1.0)
