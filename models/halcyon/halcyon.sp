# Halcyon: long, low capsule motorcycle with a swept smoked cowl, stepped saddle and hub-covered fat wheels.
# Meters, Z-up, X forward, wheels on the ground at z=0.
wr = 0.34
tr = 0.11
wb = 1.74
fx = wb / 2
rx = -wb / 2

# Side-profile helper: polygon in (x, z), extruded symmetrically across Y.
def side(pts, w) = extrude2d(pts, -w / 2, w / 2) | rot(90, 0, 0)
kf = 1.25
kr = 1.6
def well(x, k) = cyl(wr + 0.035, 2 * tr * k + 0.06, segs=48, axis=y, at=(x, 0, wr))

# Wheels: fat tires (rear wider), red hub covers with metal centers, glowing rim rings on both faces.
def tire(x, k) = torus(wr - tr, tr, segs=56, rings=18, rot=(90, 0, 0), at=(x, 0, wr)) | scale(1, k, 1)
def rim(x, k) = [torus(0.135, 0.012, segs=48, rings=10, rot=(90, 0, 0), at=(x, s * (tr * k - 0.012), wr)) for s in [-1, 1]]
def hubcap(x, k) = cyl(wr - tr - 0.02, 2 * tr * k - 0.03, segs=48, axis=y, at=(x, 0, wr)) | bevel(outer_rim, 0.02, segs=3)
  | cut(cyl(0.016, 0.6, segs=12, axis=y), at=[(x + 0.14 * cos(2 * pi * i / 5), 0, wr + 0.14 * sin(2 * pi * i / 5)) for i in range(5)])
def hubcenter(x, k) = cyl(0.06, 2 * tr * k, segs=32, axis=y, at=(x, 0, wr)) | bevel(outer_rim, 0.015, segs=2)
tires = [tire(fx, kf), tire(rx, kr)] | mat("rubber", color=(0.05, 0.05, 0.06), roughness=0.9)
rims = rim(fx, kf) + rim(rx, kr) | mat("glow_rim", color=(0.25, 0.95, 0.65), emissive=(0.2, 0.95, 0.6), emissive_strength=2)
hubs = [hubcap(fx, kf), hubcap(rx, kr)] | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)
hubcenters = [hubcenter(fx, kf), hubcenter(rx, kr)] | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)

# Front fairing: long nose that wraps the top half of the front wheel; wheel well cut inside.
nose = side([(0.22, 0.42), (0.55, 0.36), (1.02, 0.34), (1.22, 0.40), (1.27, 0.52), (1.20, 0.66), (0.95, 0.76), (0.50, 0.77), (0.22, 0.75)], 0.54)
  | intersect(extrude2d([(0.1, -0.3), (0.62, -0.3), (1.32, -0.15), (1.32, 0.15), (0.62, 0.3), (0.1, 0.3)], 0, 1.2))
  | bevel(all, 0.04, segs=3)
  | cut(well(fx, kf))
  | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)

# Side intake ducts behind the cowl, slatted.
ducts = [box(0.30, 0.08, 0.18, at=(0.36, y, 0.52)) | bevel(all, 0.02, segs=2) for y in [-0.29, 0.29]]
  | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)
slats = [box(0.022, 0.012, 0.12, at=(0.26 + 0.05 * (i // 2), 0.334 * (2 * (i % 2) - 1), 0.52)) for i in range(10)]
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)

# Twin exhaust stubs splaying back and out from the flanks.
def pipe_stub(s) = cyl(0.04, 0.26, segs=24, axis=x) | bevel(outer_rim, 0.008) | cut(cyl(0.026, 0.1, segs=20, axis=x, at=(-0.13, 0, 0))) | rot(0, 0, -20 * s) | move(-0.472, 0.344 * s, 0.60)
exhausts = [pipe_stub(1), pipe_stub(-1)] | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)

# Mid frame under the saddle, narrower than the nose.
spine = side([(-0.42, 0.34), (0.30, 0.30), (0.30, 0.70), (0.05, 0.64), (-0.48, 0.70)], 0.44)
  | bevel(all, 0.04, segs=3)
  | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)

# Rear cowl: tall hump over the rear wheel, wheel well cut inside.
tail = side([(-0.50, 0.66), (-0.62, 0.92), (-0.90, 0.98), (-1.12, 0.90), (-1.20, 0.72), (-1.16, 0.52), (-1.00, 0.48), (-0.60, 0.50)], 0.60)
  | bevel(all, 0.05, segs=3)
  | cut(well(rx, kr))
  | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)

# Belly: rounded pods along the lower flank.
pods = [sphere(1, segs=40, rings=20) | scale(0.30, 0.10, 0.13) | move(0.0, y, 0.36) for y in [-0.20, 0.20]]
  | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)
belly = box(0.80, 0.30, 0.10, at=(-0.04, 0, 0.24)) | bevel(vertical, 0.06, segs=3)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)

# Swingarm: chunky stepped blocks running back to each side of the rear hub.
def blk(sx, sz, x, y, z) = box(sx, 0.10, sz) | bevel(all, 0.025, segs=2) | move(x, y, z)
def arm(y) = [blk(0.22, 0.22, -0.48, y, 0.44), blk(0.24, 0.18, -0.67, y, 0.39), blk(0.20, 0.15, -0.84, y, wr)]
swingarm = arm(0.25) + arm(-0.25) | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)

# Stepped saddle: low rider pocket climbing to a pillion and back pad on the tail, split into cushions.
seat = side([(0.20, 0.62), (0.20, 0.71), (0.12, 0.74), (-0.28, 0.73), (-0.36, 0.77), (-0.42, 0.87), (-0.52, 0.91), (-0.58, 1.00), (-0.64, 1.06), (-0.72, 1.06), (-0.70, 0.66)], 0.36)
  | bevel(all, 0.03, segs=3)
  | cut(box(0.014, 0.5, 0.06), at=[(0.0, 0, 0.74), (-0.36, 0, 0.82), (-0.56, 0, 0.98)])
  | mat("saddle", color=(0.33, 0.19, 0.13), roughness=0.75)

# Bubble cowl over the nose, dash and grips inside.
canopy = side([(1.14, 0.66), (0.88, 0.80), (0.58, 0.98), (0.40, 1.10), (0.32, 1.11), (0.29, 1.04), (0.32, 0.90), (0.40, 0.74), (0.90, 0.74)], 0.44)
  | bevel(all, 0.06, segs=4)
  | mat("smoke_glass", color=(0.12, 0.10, 0.12, 0.55), alpha=0.55, transmission=0.5, roughness=0.05)
dash = box(0.14, 0.22, 0.07, at=(0.48, 0, 0.80)) | bevel(all, 0.015, segs=2)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
gauges = [cyl(0.025, 0.01, segs=24, axis=x, at=(0.408, y, 0.80)) for y in [-0.06, 0.06]]
  | mat("cyan_lamp", color=(0.3, 0.9, 1.0), emissive=(0.3, 0.9, 1.0), emissive_strength=3)
bars = [tube([(0.48, y * 0.08, 0.83), (0.42, y * 0.18, 0.88), (0.36, y * 0.22, 0.95)], r=0.016) for y in [-1, 1]]
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
grips = [cyl(0.024, 0.11, segs=20) | rot(0, -25, 0) | move(0.37, y * 0.22, 0.99) for y in [-1, 1]]
  | mat("red_paint", color=(0.80, 0.07, 0.05), metallic=0.3, roughness=0.18)

# Tank console: dark instrument deck between the saddle and the cowl.
console = side([(0.14, 0.68), (0.14, 0.78), (0.30, 0.84), (0.34, 0.80), (0.34, 0.68)], 0.24) | bevel(all, 0.015, segs=2)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
console_lamps = [cyl(0.018, 0.01, segs=16, rot=(0, -69, 0), at=(0.22 + 0.06 * (i // 2), 0.12 * (i % 2) - 0.06, 0.815 + 0.022 * (i // 2))) for i in range(4)]
  | mat("cyan_lamp", color=(0.3, 0.9, 1.0), emissive=(0.3, 0.9, 1.0), emissive_strength=3)

# Triangle marker lamps on the tail flanks.
tail_marks = [extrude2d([(0, -0.035), (0, 0.035), (0.06, 0)], -0.005, 0.005) | rot(90, 0, 0) | move(-0.80, y, 0.86) for y in [-0.302, 0.302]]
  | mat("amber_lamp", color=(1.0, 0.65, 0.15), emissive=(1.0, 0.6, 0.1), emissive_strength=4)

# Lamps: twin round headlights, wide tail bar.
headlights = [cyl(0.05, 0.03, segs=32, axis=x, at=(1.27, y, 0.50)) for y in [-0.12, 0.12]]
  | mat("white_lamp", color=(1.0, 0.95, 0.85), emissive=(1.0, 0.95, 0.85), emissive_strength=4)
taillight = box(0.03, 0.30, 0.05, at=(-1.205, 0, 0.78)) | bevel(vertical, 0.01)
  | mat("red_lamp", color=(1.0, 0.15, 0.1), emissive=(1.0, 0.1, 0.05), emissive_strength=4)
