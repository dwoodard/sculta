# misc: beanbag chair, skateboard, trash can (prefix misc_).
# Everything is built at the origin, rotated, then moved into place.

# ---- 1 beanbag: squashed lumpy sphere union with a dent in the top, faded blue
_bb_main = sphere(1, 28) | scale(0.42, 0.45, 0.27) | move(0, 0, 0.25)
_bb_l1 = sphere(1, 20) | scale(0.25, 0.22, 0.2) | move(-0.2, 0.12, 0.3)
_bb_l2 = sphere(1, 20) | scale(0.22, 0.25, 0.18) | move(0.22, 0.1, 0.28)
_bb_l3 = sphere(1, 20) | scale(0.2, 0.2, 0.16) | move(0.05, -0.25, 0.22)
_bb_dent = sphere(1, 20) | scale(0.17, 0.19, 0.1) | move(0.03, -0.02, 0.5)
misc_beanbag = _bb_main | add(_bb_l1) | add(_bb_l2) | add(_bb_l3) | cut(_bb_dent)
  | mat("misc_beanbag_blue", color=(0.27, 0.42, 0.68), roughness=0.95)
  | rot(0, 0, 25) | move(0.72, 1.2, 0)

# ---- 2 skateboard lying wheels-down in front of the beanbag
def misc_tail(s, zc, th, len, w) = box(len, w, th) | rot(0, -s * 20, 0) | move(s * 0.25 + s * (len / 2) * cos(20), 0, zc + (len / 2) * sin(20))
def misc_deck(zc, th, w) = box(0.54, w, th, at=(0, 0, zc)) | add(misc_tail(1, zc, th, 0.13, w)) | add(misc_tail(-1, zc, th, 0.13, w))

misc_skate_deck = misc_deck(0.065, 0.014, 0.2)
  | mat("misc_skate_maple", color=(0.78, 0.6, 0.38), roughness=0.7)
  | rot(0, 0, 4) | move(0.72, 0.58, 0)
misc_skate_grip = misc_deck(0.0735, 0.004, 0.19)
  | mat("misc_skate_grip", color=(0.1, 0.1, 0.11), roughness=1.0)
  | rot(0, 0, 4) | move(0.72, 0.58, 0)
misc_skate_stripe = box(0.5, 0.045, 0.002, at=(0, 0, 0.0765))
  | mat("misc_skate_stripe", color=(0.95, 0.4, 0.12), roughness=0.9)
  | rot(0, 0, 4) | move(0.72, 0.58, 0)
misc_skate_trucks = union([box(0.05, 0.14, 0.014, at=(s * 0.2, 0, 0.054)) | add(cyl(0.007, 0.18, axis=y, at=(s * 0.2, 0, 0.03))) for s in [-1, 1]])
  | mat("misc_skate_metal", color=(0.62, 0.64, 0.68), metallic=0.8, roughness=0.35)
  | rot(0, 0, 4) | move(0.72, 0.58, 0)
misc_skate_wheels = union([cyl(0.028, 0.032, axis=y, at=(0.2 * (1 - 2 * (i % 2)), 0.095 * (1 - 2 * floor(i / 2)), 0.028)) for i in range(4)])
  | mat("misc_skate_wheel", color=(0.93, 0.88, 0.55), roughness=0.5)
  | rot(0, 0, 4) | move(0.72, 0.58, 0)

# ---- 3 trash can with overflowing trash, center (2.7, 0.125)
misc_bin = cone(0.11, 0.145, 0.32, z0=0) | shell(0.012, open_top=true)
  | mat("misc_bin_plastic", color=(0.3, 0.38, 0.4), roughness=0.6)
  | move(2.7, 0.125, 0)
misc_bin_rim = torus(0.145, 0.011, segs=28, rings=8) | move(0, 0, 0.32)
  | mat("misc_bin_plastic", color=(0.3, 0.38, 0.4), roughness=0.6)
  | move(2.7, 0.125, 0)

# crumpled paper filling the bin and heaping over the rim
def misc_ball(r, sx, sy, sz, x, y, z, a) = icosphere(r, 1) | scale(sx, sy, sz) | rot(a, a * 2, a * 3) | move(x + 2.7, y + 0.125, z + 0.0)
misc_paper_in = union([
  misc_ball(0.05, 1, 1, 0.9, 0.02, 0.0, 0.3, 20),
  misc_ball(0.045, 1, 0.9, 1, -0.06, 0.05, 0.33, 50),
  misc_ball(0.045, 1, 1, 1, 0.06, 0.04, 0.34, 80),
  misc_ball(0.04, 0.9, 1, 1, -0.03, -0.06, 0.35, 110),
  misc_ball(0.042, 1, 1, 0.9, 0.0, 0.07, 0.37, 140)])
  | mat("misc_paper_white", color=(0.9, 0.89, 0.82), roughness=0.95)
misc_paper_yellow = union([
  misc_ball(0.045, 1, 1, 1, -0.05, -0.02, 0.37, 15),
  misc_ball(0.04, 1, 0.9, 1, 0.05, -0.06, 0.36, 65)])
  | mat("misc_paper_yellow", color=(0.9, 0.82, 0.4), roughness=0.95)

# soda can spilling over the rim toward +y, pizza crust on the -y rim
misc_soda = cyl(0.032, 0.12, axis=y) | rot(-28, 0, 0) | move(2.72, 0.125 + 0.13, 0.31)
  | mat("misc_soda_red", color=(0.78, 0.1, 0.12), metallic=0.5, roughness=0.4)
misc_soda_top = cyl(0.027, 0.01, axis=y) | rot(-28, 0, 0) | move(2.72, 0.125 + 0.13 + 0.057, 0.31 + 0.027)
  | mat("misc_soda_metal", color=(0.75, 0.76, 0.78), metallic=0.9, roughness=0.3)
misc_crust = cyl(0.014, 0.11, axis=x) | rot(0, 0, 15) | rot(0, 12, 0) | move(2.68, 0.125 - 0.12, 0.33)
  | mat("misc_crust_tan", color=(0.76, 0.55, 0.26), roughness=0.9)
misc_crust_cheese = box(0.09, 0.05, 0.008, at=(0, 0, 0)) | rot(0, 0, 15) | rot(0, 12, 0) | move(2.68, 0.125 - 0.08, 0.322)
  | mat("misc_cheese", color=(0.9, 0.62, 0.2), roughness=0.8)

# paper balls on the floor around the can
misc_floor_paper = union([
  misc_ball(0.03, 1, 1, 0.9, 0.12, -0.1, 0.027, 30),
  misc_ball(0.028, 1, 1, 1, -0.12, 0.1, 0.026, 70),
  misc_ball(0.03, 1, 0.9, 1, 0.0, 0.15, 0.027, 100),
  misc_ball(0.027, 1, 1, 1, -0.1, -0.11, 0.025, 10),
  misc_ball(0.03, 1, 1, 0.9, 0.12, 0.12, 0.027, 55)])
  | mat("misc_paper_white", color=(0.9, 0.89, 0.82), roughness=0.95)
