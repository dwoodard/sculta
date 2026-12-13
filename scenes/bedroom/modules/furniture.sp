# furniture: left-wall dresser, low bookshelf, lava lamp (prefix furn_).
# Dresser x -3..-2.45, y 1.4..2.4, top z 0.9. Bookshelf x -3..-2.7, y 0.3..1.25, top z 0.955. Lava lamp on the shelf near y 0.7.

# ============ DRESSER ============
furn_dresser_body = box(0.44, 0.9, 0.77, at=(-2.77, 1.9, 0.485))
  | cut(box(0.45, 0.84, 0.24), at=(-2.725, 1.9, 0.48))
  | mat("furn_dresser_body", color=(0.62, 0.47, 0.30), roughness=0.85)
furn_dresser_top = box(0.49, 0.94, 0.035, at=(-2.745, 1.9, 0.8825))
  | mat("furn_dresser_top", color=(0.5, 0.36, 0.22), roughness=0.8)
furn_dresser_feet = union([box(0.05, 0.05, 0.11, at=(-2.95, 1.5, 0.055)), box(0.05, 0.05, 0.11, at=(-2.6, 1.5, 0.055)), box(0.05, 0.05, 0.11, at=(-2.95, 2.3, 0.055)), box(0.05, 0.05, 0.11, at=(-2.6, 2.3, 0.055))])
  | mat("furn_dresser_top", color=(0.5, 0.36, 0.22), roughness=0.8)
# closed fronts: bottom drawer ajar a hair, top drawer ajar more, both slightly off-center
furn_dresser_fronts = union([box(0.02, 0.86, 0.22, at=(-2.53, 1.912, 0.23)), box(0.02, 0.86, 0.22, at=(-2.512, 1.884, 0.71))])
  | mat("furn_dresser_front", color=(0.8, 0.65, 0.44), roughness=0.8)
# open middle drawer: front plate plus hollow tray, pulled out
furn_dresser_drawer = union([box(0.02, 0.86, 0.22, at=(-2.425, 1.9, 0.47)), box(0.4, 0.8, 0.2, at=(-2.63, 1.9, 0.47)) | shell(0.02, open_top=true)])
  | mat("furn_dresser_front", color=(0.8, 0.65, 0.44), roughness=0.8)
furn_dresser_knobs = union([cyl(0.014, 0.025, axis=x, at=(-2.512, 1.62, 0.23)), cyl(0.014, 0.025, axis=x, at=(-2.512, 2.18, 0.23)), cyl(0.014, 0.025, axis=x, at=(-2.407, 1.62, 0.47)), cyl(0.014, 0.025, axis=x, at=(-2.407, 2.18, 0.47)), cyl(0.014, 0.025, axis=x, at=(-2.494, 1.6, 0.71)), cyl(0.014, 0.025, axis=x, at=(-2.494, 2.16, 0.71))])
  | mat("furn_brass", color=(0.78, 0.62, 0.25), metallic=0.85, roughness=0.35)

# clothes in the open drawer
furn_cloth_red = box(0.26, 0.3, 0.24, z0=0) | rot(0, 0, 10) | move(-2.64, 1.72, 0.395)
  | mat("furn_cloth_red", color=(0.72, 0.16, 0.14), roughness=0.95)
furn_cloth_blue = box(0.28, 0.3, 0.2, z0=0) | rot(0, 0, -12) | move(-2.66, 2.07, 0.395)
  | mat("furn_cloth_blue", color=(0.22, 0.33, 0.55), roughness=0.95)
furn_cloth_green = box(0.2, 0.22, 0.12, z0=0) | rot(0, 0, 25) | move(-2.74, 1.9, 0.5)
  | mat("furn_cloth_green", color=(0.2, 0.45, 0.35), roughness=0.95)
# sleeves hanging over the front edge
furn_hang_red = union([box(0.026, 0.12, 0.3, at=(0, 0, -0.15)), box(0.085, 0.12, 0.03, at=(-0.03, 0, -0.005))]) | rot(0, 5, 0) | move(-2.40, 1.75, 0.585)
  | mat("furn_cloth_red", color=(0.72, 0.16, 0.14), roughness=0.95)
furn_hang_blue = union([box(0.026, 0.12, 0.26, at=(0, 0, -0.13)), box(0.085, 0.12, 0.03, at=(-0.03, 0, -0.005))]) | rot(0, 4, 0) | move(-2.40, 2.02, 0.585)
  | mat("furn_cloth_blue", color=(0.22, 0.33, 0.55), roughness=0.95)
furn_hang_sock = union([box(0.02, 0.05, 0.14, at=(0, 0, -0.07)), box(0.07, 0.05, 0.025, at=(-0.025, 0, -0.005))]) | rot(0, 8, 0) | move(-2.395, 1.9, 0.585)
  | mat("furn_sock", color=(0.92, 0.9, 0.85), roughness=0.95)

# ---- junk on top (z 0.9 surface, stays under 1.2)
furn_coinbox = box(0.12, 0.08, 0.035, z0=0) | shell(0.006, open_top=true) | rot(0, 0, 10) | move(-2.75, 1.62, 0.9)
  | mat("furn_tin", color=(0.55, 0.12, 0.14), metallic=0.5, roughness=0.45)
furn_coins_gold = union([cyl(0.012, 0.003, segs=16, at=[(-2.76, 1.612, 0.9075), (-2.758, 1.612, 0.9102), (-2.62, 1.52, 0.9015), (-2.58, 1.66, 0.9015), (-2.66, 1.74, 0.9015), (-2.9, 1.5, 0.9015)])])
  | mat("furn_gold", color=(0.85, 0.7, 0.25), metallic=0.9, roughness=0.3)
furn_coins_silver = union([cyl(0.012, 0.003, segs=16, at=[(-2.735, 1.632, 0.9075), (-2.63, 1.57, 0.9015), (-2.69, 1.46, 0.9015), (-2.85, 1.7, 0.9015), (-2.57, 1.5, 0.9015)])])
  | mat("furn_silver", color=(0.78, 0.78, 0.8), metallic=0.9, roughness=0.3)
# paper pile, each sheet turned a bit
def furn_sheet(i) = box(0.21, 0.297, 0.003, at=(0, 0, 0.0015 + 0.0022 * i)) | rot(0, 0, (rand(i, 5) - 0.5) * 50) | move(-2.74 + (rand(i, 6) - 0.5) * 0.04, 1.97 + (rand(i, 7) - 0.5) * 0.04, 0.9)
furn_papers = union([furn_sheet(i) for i in range(8)])
  | mat("furn_paper", color=(0.93, 0.92, 0.88), roughness=0.9)
furn_paper_yellow = box(0.15, 0.2, 0.003, at=(0, 0, 0.0015)) | rot(0, 0, 33) | move(-2.9, 2.0, 0.9)
  | mat("furn_paper_yellow", color=(0.95, 0.88, 0.45), roughness=0.9)
furn_perfume = union([box(0.045, 0.03, 0.07, z0=0), cyl(0.008, 0.02, at=(0, 0, 0.075))]) | rot(0, 0, -20) | move(-2.62, 2.25, 0.9)
  | mat("furn_perfume", color=(0.95, 0.5, 0.7), alpha=0.5, roughness=0.1)
furn_perfume_cap = cyl(0.011, 0.03, z0=0) | rot(0, 0, 0) | move(-2.62, 2.25, 0.973)
  | mat("furn_brass", color=(0.78, 0.62, 0.25), metallic=0.85, roughness=0.35)
furn_clock = box(0.05, 0.1, 0.06, z0=0) | rot(0, 0, 8) | move(-2.9, 2.27, 0.9)
  | mat("furn_clock", color=(0.3, 0.82, 0.55), roughness=0.5)
furn_clock_display = box(0.004, 0.07, 0.025, at=(0.026, 0, 0.035)) | rot(0, 0, 8) | move(-2.9, 2.27, 0.9)
  | mat("furn_clock_led", color=(1.0, 0.15, 0.1), emissive=(1.0, 0.15, 0.1), emissive_strength=3.0)

# ============ BOOKSHELF ============
furn_shelf = union([
  box(0.025, 0.94, 0.955, at=(-2.8, 0.3, 0.4775)),
  box(0.025, 0.94, 0.955, at=(-2.8, 1.24, 0.4775)),
  box(0.26, 0.94, 0.045, at=(-2.85, 0.77, 0.0225)),
  box(0.26, 0.94, 0.025, at=(-2.85, 0.77, 0.3425)),
  box(0.26, 0.94, 0.025, at=(-2.85, 0.77, 0.6525)),
  box(0.26, 0.94, 0.025, at=(-2.85, 0.77, 0.9425)),
  box(0.015, 0.94, 0.955, at=(-2.9825, 0.77, 0.4775))
])
  | mat("furn_shelf", color=(0.18, 0.16, 0.17), roughness=0.7)

def furn_bk(i, zb, seed, hm, lean, k) = box(0.2 - 0.03 * rand(i, seed + 3), 0.022 + 0.008 * rand(i, seed), hm - 0.07 + 0.07 * rand(i, seed + 1), z0=0) | rot((rand(i, seed + 2) - 0.5) * 6 + lean * max(0, 1 - abs(i - k)), 0, 0) | move(-2.84 + (rand(i, seed + 4) - 0.5) * 0.05, 0.335 + 0.0335 * i, zb + 0.004)
def furn_row(c, n, zb, seed, hm, lean, k, r, g, b) = union([furn_bk(5 * j + c, zb, seed, hm, lean, k) for j in range(n)]) | mat("furn_bk_" + r + "_" + g + "_" + b, color=(r / 255, g / 255, b / 255), roughness=0.85)

# bay 1 (full, last book leans into the gap)
furn_b1_0 = furn_row(0, 5, 0.045, 10, 0.262, -14, 24, 150, 40, 40)
furn_b1_1 = furn_row(1, 5, 0.045, 10, 0.262, -14, 24, 35, 50, 90)
furn_b1_2 = furn_row(2, 5, 0.045, 10, 0.262, -14, 24, 200, 160, 50)
furn_b1_3 = furn_row(3, 5, 0.045, 10, 0.262, -14, 24, 50, 100, 70)
furn_b1_4 = furn_row(4, 5, 0.045, 10, 0.262, -14, 24, 110, 70, 140)
# bay 2 (books then a flat stack)
furn_b2_0 = furn_row(0, 4, 0.355, 20, 0.262, -18, 19, 214, 110, 40)
furn_b2_1 = furn_row(1, 4, 0.355, 20, 0.262, -18, 19, 40, 130, 140)
furn_b2_2 = furn_row(2, 4, 0.355, 20, 0.262, -18, 19, 225, 215, 180)
furn_b2_3 = furn_row(3, 4, 0.355, 20, 0.262, -18, 19, 150, 40, 40)
furn_b2_4 = furn_row(4, 4, 0.355, 20, 0.262, -18, 19, 30, 30, 30)
# bay 3 (shorter row, flat books at the end)
furn_b3_0 = furn_row(0, 3, 0.665, 30, 0.248, -20, 14, 35, 50, 90)
furn_b3_1 = furn_row(1, 3, 0.665, 30, 0.248, -20, 14, 200, 160, 50)
furn_b3_2 = furn_row(2, 3, 0.665, 30, 0.248, -20, 14, 150, 40, 40)
furn_b3_3 = furn_row(3, 3, 0.665, 30, 0.248, -20, 14, 225, 215, 180)
furn_b3_4 = furn_row(4, 3, 0.665, 30, 0.248, -20, 14, 50, 100, 70)

def furn_fl(w, l, t, rz, x, y, z) = box(l, w, t, z0=0) | rot(0, 0, rz) | move(x, y, z)
furn_fl1 = furn_fl(0.15, 0.2, 0.032, 4, -2.84, 1.12, 0.356)
  | mat("furn_bk_150_40_40", color=(150 / 255, 40 / 255, 40 / 255), roughness=0.85)
furn_fl2 = furn_fl(0.14, 0.19, 0.028, -7, -2.84, 1.125, 0.386)
  | mat("furn_bk_35_50_90", color=(35 / 255, 50 / 255, 90 / 255), roughness=0.85)
furn_fl3 = furn_fl(0.13, 0.18, 0.022, 6, -2.84, 1.12, 0.412)
  | mat("furn_bk_200_160_50", color=(200 / 255, 160 / 255, 50 / 255), roughness=0.85)
furn_fl4 = furn_fl(0.15, 0.2, 0.03, 3, -2.84, 1.08, 0.666)
  | mat("furn_bk_110_70_140", color=(110 / 255, 70 / 255, 140 / 255), roughness=0.85)
furn_fl5 = furn_fl(0.12, 0.17, 0.02, -9, -2.84, 1.085, 0.694)
  | mat("furn_bk_214_110_40", color=(214 / 255, 110 / 255, 40 / 255), roughness=0.85)
# fallen on top of the shelf
furn_top1 = furn_fl(0.15, 0.2, 0.03, 28, -2.85, 0.45, 0.953)
  | mat("furn_bk_150_40_40", color=(150 / 255, 40 / 255, 40 / 255), roughness=0.85)
furn_top2 = furn_fl(0.13, 0.18, 0.025, -15, -2.85, 0.46, 0.981)
  | mat("furn_bk_40_130_140", color=(40 / 255, 130 / 255, 140 / 255), roughness=0.85)
furn_top3 = furn_fl(0.15, 0.2, 0.03, -35, -2.85, 1.08, 0.953)
  | mat("furn_bk_225_215_180", color=(225 / 255, 215 / 255, 180 / 255), roughness=0.85)

# ============ LAVA LAMP (shelf top z 0.955, y 0.7) ============
furn_lamp_base = revolve([(0, 0), (0.05, 0), (0.052, 0.008), (0.04, 0.04), (0.03, 0.075), (0, 0.075)], segs=32) | rot(1.5, -1, 0) | move(-2.845, 0.7, 0.957)
  | mat("furn_lamp_metal", color=(0.72, 0.72, 0.75), metallic=0.9, roughness=0.3)
furn_lamp_body = revolve([(0, 0.07), (0.032, 0.07), (0.019, 0.34), (0, 0.34)], segs=32) | rot(1.5, -1, 0) | move(-2.845, 0.7, 0.957)
  | mat("furn_lamp_glass", color=(0.85, 0.2, 0.6), alpha=0.35, roughness=0.1)
furn_lamp_blobs = union([cyl(0.027, 0.035, at=(0, 0, 0.09)), sphere(0.022, at=(0.002, 0, 0.13)), sphere(0.015, at=(0.004, 0.002, 0.19)), sphere(0.012, at=(-0.004, 0, 0.245)), sphere(0.009, at=(0.002, -0.002, 0.295))]) | rot(1.5, -1, 0) | move(-2.845, 0.7, 0.957)
  | mat("furn_lamp_lava", color=(1.0, 0.55, 0.1), emissive=(1.0, 0.5, 0.08), emissive_strength=3.0)
furn_lamp_cap = revolve([(0, 0.335), (0.021, 0.335), (0.024, 0.345), (0.015, 0.375), (0.008, 0.39), (0, 0.39)], segs=32) | rot(1.5, -1, 0) | move(-2.845, 0.7, 0.957)
  | mat("furn_lamp_metal", color=(0.72, 0.72, 0.75), metallic=0.9, roughness=0.3)
