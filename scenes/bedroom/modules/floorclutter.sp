# Floor clutter. Zone A x -2.4..0.1, y 0.3..2.4. Zone B x 0.1..3.0, y 1.8..2.4. Prefix clut_.

def clut_slab(w, d, h, r, rx, ry, rz, x, y, z) = box(w, d, h) | bevel(all, r, segs=2) | rot(rx, ry, rz) | move(x, y, z)
def clut_blob(r, sx, sy, sz, x, y, z) = sphere(r, segs=14, rings=8) | scale(sx, sy, sz) | move(x, y, z)
def clut_leg(len, r, flat, rz, px, py, pz) = cyl(r, len, axis=x, segs=16) | scale(1, 1, flat) | rot(0, 0, rz) | move(px, py, pz)

# ---- jeans: crumpled pile
clut_jeans = union([
    clut_leg(0.5, 0.065, 0.6, 25, -1.3, 1.5, 0.04),
    clut_leg(0.48, 0.06, 0.65, -20, -1.25, 1.62, 0.046),
    clut_leg(0.4, 0.06, 0.6, 70, -1.4, 1.4, 0.088),
    clut_slab(0.3, 0.1, 0.05, 0.02, 0, 0, 35, -1.45, 1.55, 0.075),
    clut_blob(0.1, 1.3, 1.0, 0.5, -1.2, 1.45, 0.08),
    clut_blob(0.08, 1.0, 1.2, 0.6, -1.5, 1.66, 0.07)
  ]) | mat("denim_blue", color=(0.2, 0.31, 0.52), roughness=1.0)

# ---- hoodie (gray), tossed with one sleeve flung out
clut_hoodie = union([
    clut_slab(0.4, 0.34, 0.06, 0.025, 0, 0, -25, -1.8, 0.75, 0.032),
    clut_slab(0.32, 0.09, 0.045, 0.015, 0, 0, 15, -1.62, 0.55, 0.028),
    clut_slab(0.28, 0.09, 0.045, 0.015, 0, 0, -70, -2.0, 0.98, 0.028),
    clut_blob(0.11, 1.2, 1.0, 0.45, -1.95, 0.68, 0.06),
    clut_blob(0.09, 1.1, 1.1, 0.4, -1.72, 0.85, 0.055)
  ]) | mat("hoodie_gray", color=(0.52, 0.53, 0.56), roughness=1.0)

# ---- tee (faded red)
clut_tee = union([
    clut_slab(0.3, 0.28, 0.03, 0.012, 0, 0, 15, -0.4, 0.72, 0.017),
    clut_slab(0.12, 0.09, 0.025, 0.01, 0, 0, 55, -0.55, 0.6, 0.015),
    clut_slab(0.12, 0.09, 0.025, 0.01, 0, 0, -25, -0.22, 0.86, 0.015),
    clut_blob(0.08, 1.2, 1.0, 0.35, -0.42, 0.75, 0.03)
  ]) | mat("tee_faded_red", color=(0.62, 0.2, 0.18), roughness=1.0)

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

# ---- sneakers: sole and upper are separate parts. Built at origin, rot, then move.
def clut_sole(rx, ry, rz, x, y, z) = box(0.3, 0.1, 0.035, at=(0, 0, 0.0175)) | bevel(all, 0.012, segs=2) | rot(rx, ry, rz) | move(x, y, z)
def clut_upper(rx, ry, rz, x, y, z) = union([
    box(0.12, 0.085, 0.1, at=(-0.07, 0, 0.08)),
    box(0.16, 0.085, 0.055, at=(0.06, 0, 0.0575))
  ]) | rot(rx, ry, rz) | move(x, y, z)

clut_sneaker_a_sole = clut_sole(0, 0, 35, -1.2, 0.5, 0) | mat("sole_offwhite", color=(0.85, 0.83, 0.74), roughness=0.9)
clut_sneaker_a_upper = clut_upper(0, 0, 35, -1.2, 0.5, 0) | mat("sneaker_black", color=(0.1, 0.1, 0.12), roughness=0.9)
# flipped: sole up
clut_sneaker_b_sole = clut_sole(180, 6, -60, -1.75, 1.95, 0.15) | mat("sole_offwhite", color=(0.85, 0.83, 0.74), roughness=0.9)
clut_sneaker_b_upper = clut_upper(180, 6, -60, -1.75, 1.95, 0.15) | mat("sneaker_red", color=(0.7, 0.12, 0.14), roughness=0.9)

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
