# Overhang: the hanging city. Meters, Z-up, +X along the course, -Y faces the camera. Parts are `<asset>_<detail>`.
# All parts of an asset share one pivot, the point the game places it by. Assets sit side by side for the preview.
def wood(m) = m | mat("wood", color=(0.52, 0.33, 0.20), roughness=0.8)
def darkwood(m) = m | mat("darkwood", color=(0.27, 0.16, 0.12), roughness=0.85)
def iron(m) = m | mat("iron", color=(0.20, 0.22, 0.27), metallic=0.6, roughness=0.45)
def brass(m) = m | mat("brass", color=(0.80, 0.58, 0.25), metallic=0.85, roughness=0.3)
def yellow(m) = m | mat("hook_yellow", color=(1.0, 0.76, 0.12), emissive=(1.0, 0.62, 0.05), emissive_strength=0.6, roughness=0.4)
def glow(m) = m | mat("window_glow", color=(1.0, 0.85, 0.55), emissive=(1.0, 0.72, 0.35), emissive_strength=1.5)
def paint(m) = m | mat("paint", color=(0.85, 0.80, 0.70), roughness=0.75)
def roof(m) = m | mat("roof", color=(0.62, 0.24, 0.20), roughness=0.7)
def trim(m) = m | mat("trim", color=(0.96, 0.92, 0.84), roughness=0.7)

# ---- ring: the grab point. pivot = ring centre
ring_loop = yellow(torus(0.36, 0.075, segs=40, rings=14, rot=(90, 0, 0)) | smooth(50)) | pivot((0, 0, 0))
ring_clamp = iron(box(0.22, 0.24, 0.26, at=(0, 0, 0.46)) | bevel(all, 0.04, segs=2)) | pivot((0, 0, 0))
ring_eye = iron(torus(0.09, 0.03, segs=24, rings=10, rot=(0, 90, 0), at=(0, 0, 0.66)) | smooth(50)) | pivot((0, 0, 0))

# ---- deck: 2 m platform tile, pivot = middle of the walking surface
_d = (4, 0, 0)
deck_planks = wood([box(0.46, 2.6, 0.12, at=(3.25 + 0.5 * i, 0, -0.06)) | bevel(all, 0.02) for i in range(4)]) | pivot(_d)
deck_beams = darkwood([box(2.0, 0.22, 0.34, at=(4, y, -0.28)) for y in [-1.05, 0, 1.05]]) | pivot(_d)
deck_edge = iron([box(2.0, 0.05, 0.10, at=(4, s * 1.32, -0.08)) for s in [-1, 1]]) | pivot(_d)

# ---- houses, hanging upside down: floor at the top against the rock, roof ridge pointing down. pivot = top centre
def gable(w, d, h, z) = extrude2d([(-w / 2, 0), (w / 2, 0), (0, -h)], -d / 2, d / 2) | rot(90, 0, 0) | move(0, 0, z)
def pane(x, y, z) = box(0.80, 0.10, 1.05, at=(x, y, z))
def frame(x, y, z) = box(1.04, 0.14, 1.30, at=(x, y, z)) | cut(box(0.76, 0.5, 1.0, at=(x, y, z)))
_a = (12, 0, 0)
housea_walls = paint(box(5, 4.4, 5.2, at=(12, 0, -2.6))) | pivot(_a)
housea_roof = roof(gable(6.2, 5.2, 2.7, 0) | move(12, 0, -5.2)) | pivot(_a)
housea_glow = glow([pane(12 + x, -2.2, z) for (x, z) in [(-1.4, -1.5), (1.4, -1.5), (-1.4, -3.7)]]) | pivot(_a)
housea_frames = trim([frame(12 + x, -2.23, z) for (x, z) in [(-1.4, -1.5), (1.4, -1.5), (-1.4, -3.7)]] + [box(5.2, 4.6, 0.20, at=(12, 0, -0.15))]) | pivot(_a)
housea_door = darkwood(box(1.1, 0.16, 2.0, at=(13.4, -2.2, -3.75)) | bevel(vertical, 0.05)) | pivot(_a)
housea_chimney = darkwood(box(0.7, 0.7, 2.2, at=(13.7, 0.5, -6.8))) | pivot(_a)
_b = (21, 0, 0)
houseb_walls = paint(box(4, 4, 8.0, at=(21, 0, -4.0))) | pivot(_b)
houseb_roof = roof(extrude2d([(-2.5, -2.5), (2.5, -2.5), (2.5, 2.5), (-2.5, 2.5)], -8.35, -8.0) | add(cone(0.12, 2.9, 2.6, segs=4) | rot(0, 0, 45) | move(21 - 21, 0, -9.65)) | move(21, 0, 0)) | pivot(_b)
houseb_glow = glow([pane(21 + x, -2.0, z) for (x, z) in [(-0.95, -1.5), (0.95, -1.5), (0.95, -3.7), (-0.95, -5.9), (0.95, -5.9)]]) | pivot(_b)
houseb_frames = trim([frame(21 + x, -2.03, z) for (x, z) in [(-0.95, -1.5), (0.95, -1.5), (0.95, -3.7), (-0.95, -5.9), (0.95, -5.9)]] + [box(4.2, 4.2, 0.18, at=(21, 0, z)) for z in [-0.12, -4.8]]) | pivot(_b)
_c = (31, 0, 0)
housec_walls = paint(cyl(2.5, 5.6, segs=40, at=(31, 0, -2.8)) | smooth(40)) | pivot(_c)
housec_roof = roof(revolve([(0, -9.0), (0.16, -8.8), (0.9, -7.2), (2.0, -6.1), (3.1, -5.55), (3.1, -5.35), (0, -5.35)], segs=40) | move(31, 0, 0) | smooth(35)) | pivot(_c)
housec_glow = glow([cyl(0.62, 0.12, segs=32, axis=y, at=(31, -2.48, z)) for z in [-1.5, -3.8]]) | pivot(_c)
housec_frames = trim([torus(0.66, 0.10, segs=32, rings=10, rot=(90, 0, 0), at=(31, -2.52, z)) for z in [-1.5, -3.8]] + [torus(2.5, 0.10, segs=48, rings=10, at=(31, 0, -2.65))]) | pivot(_c)

# ---- rock: ceiling boulder, squashed and scaled by the game. pivot = centre
rock_mass = icosphere(1, subdiv=1) | scale(1.0, 0.9, 0.8) | flat() | move(38, 0, 0) | mat("rock", color=(0.24, 0.20, 0.27), roughness=0.95) | pivot((38, 0, 0))

# ---- laundry post and clothes. pivot = post foot / peg line
_p = (42, 0, 0)
post_pole = darkwood(cyl(0.10, 2.0, segs=20, at=(42, 0, 1.0))) | pivot(_p)
post_cap = brass(sphere(0.15, segs=24, rings=12, at=(42, 0, 2.05)) | smooth(50)) | pivot(_p)
_k = (45, 0, 0)
shirt_cloth = extrude2d([(-0.32, 0), (-0.72, -0.22), (-0.56, -0.54), (-0.34, -0.42), (-0.36, -1.15), (0.36, -1.15), (0.34, -0.42), (0.56, -0.54), (0.72, -0.22), (0.32, 0), (0.0, -0.10)], -0.035, 0.035) | rot(90, 0, 0) | move(45, 0, 0) | mat("cloth", color=(0.95, 0.93, 0.88), roughness=0.9) | pivot(_k)
_q = (47.5, 0, 0)
sheet_cloth = box(1.7, 0.05, 1.35, at=(47.5, 0, -0.68)) | bevel(all, 0.015) | mat("cloth", color=(0.95, 0.93, 0.88), roughness=0.9) | pivot(_q)

# ---- awning: springy striped canopy, 3 m wide. pivot = middle of the top
_w = (52, 0, 0)
awning_red = [box(0.5, 2.4, 0.10, at=(50.75 + 1.0 * i, 0, -0.05)) | bevel(all, 0.02) for i in range(3)] | mat("stripe_a", color=(0.86, 0.24, 0.22), roughness=0.8) | pivot(_w)
awning_white = [box(0.5, 2.4, 0.10, at=(51.25 + 1.0 * i, 0, -0.05)) | bevel(all, 0.02) for i in range(3)] | mat("stripe_b", color=(0.97, 0.93, 0.85), roughness=0.8) | pivot(_w)
awning_springs = iron(([torus(0.13, 0.03, segs=20, rings=8, at=(50.9, 0, -0.17 - 0.10 * i)) for i in range(5)] + [torus(0.13, 0.03, segs=20, rings=8, at=(53.1, 0, -0.17 - 0.10 * i)) for i in range(5)]) | smooth(50)) | pivot(_w)
awning_base = darkwood(box(2.9, 1.2, 0.16, at=(52, 0, -0.72)) | bevel(all, 0.03)) | pivot(_w)

# ---- tram: hangs from a rail and carries a ring below. pivot = ring centre, 2.9 m under the rail
_t = (59, 0, 0)
tram_body = extrude2d([(-1.9, 0.75), (-1.65, 0.55), (1.65, 0.55), (1.9, 0.75), (1.9, 1.75), (1.7, 2.10), (-1.7, 2.10), (-1.9, 1.75)], -0.95, 0.95) | rot(90, 0, 0) | bevel(all, 0.05, segs=2) | move(59, 0, 0) | mat("tram_paint", color=(0.12, 0.48, 0.50), roughness=0.45) | pivot(_t)
tram_glow = glow([box(0.72, 1.96, 0.56, at=(59 + x, 0, 1.52)) for x in [-1.2, -0.4, 0.4, 1.2]] | bevel(vertical, 0.04)) | pivot(_t)
tram_trim = brass(box(3.86, 1.98, 0.10, at=(59, 0, 1.08)) | bevel(vertical, 0.03)) | pivot(_t)
tram_hanger = iron([box(0.14, 0.14, 0.80, at=(59 + x, 0, 2.45)) for x in [-1.2, 1.2]] + [cyl(0.24, 0.12, segs=28, axis=y, at=(59 + x, 0, 2.90)) for x in [-1.2, 1.2]] + [box(0.18, 0.18, 0.34, at=(59, 0, 0.50))]) | pivot(_t)

# ---- wheel: turning gear with four rings on its rim, radius 4 m. pivot = axle
_g = (68, 0, 0)
wheel_gear = iron(gear(28, m=0.26, h=0.5, bore=2.9) | rot(90, 0, 0) | move(68, 0, 0)) | pivot(_g)
wheel_spokes = brass([box(6.1, 0.24, 0.34, at=(0, 0, 0)) | rot(0, 45 * i, 0) | move(68, 0, 0) for i in range(4)]) | pivot(_g)
wheel_hub = iron(cyl(0.75, 0.8, segs=40, axis=y, at=(68, 0, 0)) | bevel(outer_rim, 0.08, segs=2)) | pivot(_g)

# ---- sign: swinging shop sign with the ring at the bottom. pivot = ring centre
_i = (76, 0, 0)
sign_board = wood(box(2.1, 0.20, 1.15, at=(76, 0, 1.15)) | bevel(all, 0.05, segs=2)) | pivot(_i)
sign_face = trim(box(1.8, 0.26, 0.85, at=(76, 0, 1.15)) | bevel(all, 0.03)) | pivot(_i)
sign_icon = roof(union([cyl(0.10, 0.32, segs=24, axis=y, at=(75.6, 0, 1.15)), box(0.75, 0.32, 0.12, at=(75.95, 0, 1.15)), cyl(0.24, 0.32, segs=6, axis=y, at=(76.40, 0, 1.15))])) | pivot(_i)

# ---- vent: steam pipe mouth. pivot = mouth centre, blowing up
_v = (80, 0, 0)
vent_pipe = brass(pipe(0.55, 0.42, 1.6) | move(80, 0, -0.9)) | pivot(_v)
vent_flange = iron(pipe(0.78, 0.44, 0.18) | move(80, 0, -0.09)) | pivot(_v)

# ---- lantern: checkpoint. pivot = foot
_n = (84, 0, 0)
lantern_pole = iron(union([cyl(0.09, 3.0, segs=20, at=(84, 0, 1.5)), cyl(0.32, 0.14, segs=28, at=(84, 0, 0.07)), box(0.9, 0.10, 0.10, at=(84.4, 0, 2.95))])) | pivot(_n)
lantern_cage = iron(union([cone(0.34, 0.08, 0.24, segs=6) | move(84.75, 0, 2.72), cyl(0.30, 0.07, segs=6, at=(84.75, 0, 2.0))] + [cyl(0.02, 0.62, segs=8, at=(84.75 + 0.25 * cos(pi * i / 3), 0.25 * sin(pi * i / 3), 2.31)) for i in range(6)])) | pivot(_n)
lantern_light = cyl(0.20, 0.52, segs=20, at=(84.75, 0, 2.31)) | mat("lantern_glow", color=(0.35, 0.38, 0.45), emissive=(0.2, 0.2, 0.25), roughness=0.3) | pivot(_n)

# ---- anchor: the finish, a colossal ship's anchor in the rock. pivot = foot
_o = (90, 0, 0)
anchor_iron = iron(union([box(0.7, 0.7, 6.4, at=(90, 0, 4.4)), box(3.8, 0.55, 0.55, at=(90, 0, 6.4)), arc_tube(center=(90, 0, 3.6), rx=2.6, rz=2.6, start=-160, end=-20, r=0.36)])) | pivot(_o)
anchor_flukes = brass([extrude2d([(-0.75, 0), (0.75, 0), (0, 1.3)], -0.25, 0.25) | rot(90, 0, 0) | rot(0, s * 20, 0) | move(90 + s * 2.45, 0, 2.55) for s in [-1, 1]]) | pivot(_o)
anchor_loop = yellow(torus(0.85, 0.17, segs=48, rings=14, rot=(90, 0, 0), at=(90, 0, 8.3)) | smooth(50)) | pivot(_o)

# ---- rivet: the hot one, half a metre tall. pivot = middle
_r = (98, 0, 0)
rivet_hot = revolve([(0, -0.34), (0.13, -0.34), (0.15, -0.30), (0.15, 0.06), (0.32, 0.06), (0.34, 0.12), (0.30, 0.24), (0.18, 0.34), (0, 0.37)], segs=36) | move(98, 0, 0) | smooth(40) | mat("rivet_glow", color=(1.0, 0.32, 0.08), emissive=(1.0, 0.25, 0.03), emissive_strength=3, roughness=0.5) | pivot(_r)
rivet_tongs = iron(union([torus(0.17, 0.035, segs=28, rings=10, at=(98, 0, -0.10)), box(0.07, 0.07, 0.62, at=(98, 0, -0.68))])) | pivot(_r)
