# Halcyon v2: long, low red capsule motorcycle slung between two oversized fat wheels. See SPEC.md.
# Meters, Z-up, X forward, wheels on the ground at z=0.
wr = 0.37
tr = 0.12
wb = 1.80
fx = wb / 2
rx = -wb / 2
kf = 1.25
kr = 1.667

# Side-profile helper: polygon in (x, z), extruded symmetrically across Y.
def side(pts, w) = extrude2d(pts, -w / 2, w / 2) | rot(90, 0, 0)
# Section helper: polygon in (y, z), extruded along X from x0 to x1.
def xsect(pts, x0, x1) = extrude2d(pts, x0, x1) | rot(90, 0, 0) | rot(0, 0, 90)
def well(x, k) = cyl(wr + 0.02, 2 * (tr * k + 0.055), segs=56, axis=y, at=(x, 0, wr))

# Wheels: fat smooth tires, big domed red hub covers, thin silver ring where cover meets tire.
def tire(x, k) = torus(wr - tr, tr, segs=64, rings=20, rot=(90, 0, 0), at=(x, 0, wr)) | scale(1, k, 1)
def dome(x, k) = revolve([(0, -(tr * k + 0.035)), (0.13, -(tr * k + 0.03)), (0.24, -(tr * k + 0.012)), (0.30, -(tr * k - 0.02)), (0.30, tr * k - 0.02), (0.24, tr * k + 0.012), (0.13, tr * k + 0.03), (0, tr * k + 0.035)], segs=64)
  | rot(90, 0, 0) | move(x, 0, wr)
def ring(x, k) = [torus(0.30, 0.01, segs=64, rings=8, rot=(90, 0, 0), at=(x, s * (tr * k - 0.012), wr)) for s in [-1, 1]]
tires = [tire(fx, kf), tire(rx, kr)] | mat("rubber", color=(0.05, 0.05, 0.06), roughness=0.9)
hubs = [dome(fx, kf), dome(rx, kr)] | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
rims = ring(fx, kf) + ring(rx, kr) | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)
hub_caps = [cyl(0.055, 0.03, segs=32, axis=y, at=(rx + 0.08, s * (tr * kr + 0.03), wr + 0.17)) | bevel(outer_rim, 0.01) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)

# Front fairing: narrow upper body over a wider lower flank, shoulder crease between, raked nose.
# The lower flanks hang beside the front wheel; the chin cuts diagonally behind it into the keel.
fairing_upper = side([(0.20, 0.60), (0.99, 0.60), (1.00, 0.70), (0.95, 0.80), (0.80, 0.84), (0.20, 0.83)], 0.40)
  | bevel(all, 0.035, segs=3)
  | cut(well(fx, kf))
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
fairing_lower = side([(0.24, 0.26), (0.53, 0.42), (0.98, 0.42), (1.03, 0.50), (1.02, 0.62), (0.97, 0.72), (0.22, 0.72)], 0.47)
  | bevel(all, 0.03, segs=3)
  | cut(well(fx, kf))
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Stepped tank on the upper body, raised faceted center ridge.
tank = [side([(0.30, 0.82), (0.30, 0.93), (0.50, 0.96), (0.80, 0.88), (0.90, 0.82)], 0.30) | bevel(all, 0.02, segs=2),
        side([(0.36, 0.93), (0.36, 1.00), (0.48, 1.02), (0.72, 0.95), (0.72, 0.91)], 0.14) | bevel(all, 0.015, segs=2)]
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Windscreen: thin clear sheet, open at the bottom and rear, tapered in plan, center dip between two horns.
_scr = side([(0.40, 0.80), (0.97, 0.80), (0.88, 0.89), (0.76, 0.99), (0.62, 1.09), (0.50, 1.19), (0.44, 1.23), (0.40, 1.23)], 0.42)
  | intersect(extrude2d([(0.3, -0.21), (0.5, -0.21), (1.0, -0.14), (1.0, 0.14), (0.5, 0.21), (0.3, 0.21)], 0, 1.5))
screen = _scr
  | cut(_scr | move(-0.40, 0, -0.80) | scale(1.045, 0.97, 0.985) | move(0.37, 0, 0.79))
  | cut(cyl(0.16, 0.8, segs=40, axis=x, at=(0.55, 0, 1.25)))
  | mat("clear_glass", color=(0.85, 0.93, 0.97, 0.25), alpha=0.25, transmission=0.8, roughness=0.03, double_sided=true)

# Handlebar: short bar, fat grips angled back and down, ending just past the screen.
bar = tube([(0.44, -0.20, 1.02), (0.44, 0.20, 1.02)], r=0.016)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
grips = [tube([(0.44, s * 0.19, 1.02), (0.41, s * 0.31, 1.0)], r=0.026) for s in [-1, 1]]
  | mat("grip_black", color=(0.06, 0.06, 0.07), roughness=0.8)

# Seat tub: pinched mid body with low side walls.
spine = side([(-0.46, 0.44), (0.30, 0.44), (0.30, 0.68), (-0.46, 0.66)], 0.42)
  | bevel(all, 0.03, segs=3)
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Keel: faceted V-bottom, lowest under the seat front, rising to the chin and to the swingarm pivot.
keel = side([(0.42, 0.40), (0.28, 0.26), (0.08, 0.15), (-0.12, 0.15), (-0.46, 0.46), (-0.46, 0.52), (0.42, 0.52)], 0.40)
  | intersect(xsect([(-0.05, 0.08), (0.05, 0.08), (0.20, 0.36), (0.20, 0.60), (-0.20, 0.60), (-0.20, 0.36)], -0.6, 0.6))
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
keel_strip = tube([(0.36, 0, 0.36), (0.26, 0, 0.27), (0.08, 0, 0.17), (-0.12, 0, 0.17), (-0.40, 0, 0.43)], r=0.022)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)

# Flank details: slotted silver engine covers, small red pods, chrome grab rings.
covers = [cyl(0.085, 0.03, segs=40, axis=y, at=(-0.28, s * 0.215, 0.44)) | bevel(outer_rim, 0.012, segs=2)
          | cut(box(0.2, 0.012, 0.012, at=(-0.28, s * 0.23, 0.44))) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)
pods = [sphere(1, segs=32, rings=16) | scale(0.07, 0.05, 0.07) | move(-0.12, s * 0.17, 0.30) for s in [-1, 1]]
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
grab_rings = [torus(0.045, 0.008, segs=32, rings=8, rot=(90, 0, 0), at=(0.10, s * 0.216, 0.56)) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)

# Black bucket seat: low pan, tall backrest leaning back, cushion seams.
seat = side([(0.20, 0.62), (0.20, 0.70), (0.10, 0.72), (-0.28, 0.70), (-0.34, 0.74), (-0.40, 0.88), (-0.46, 1.04), (-0.53, 1.07), (-0.57, 0.96), (-0.52, 0.60)], 0.34)
  | bevel(all, 0.03, segs=3)
  | cut(box(0.014, 0.5, 0.05), at=[(-0.06, 0, 0.72), (-0.34, 0, 0.75)])
  | mat("seat_black", color=(0.07, 0.07, 0.08), roughness=0.7)

# Tail: narrow rounded hood arching around the backrest, then a long fender sloping over the rear tire.
_hood = side([(-0.42, 0.60), (-0.44, 0.95), (-0.48, 1.08), (-0.54, 1.13), (-0.64, 1.12), (-0.70, 1.04), (-0.70, 0.60)], 0.40)
  | intersect(union([cyl(0.20, 0.6, segs=40, axis=x, at=(-0.56, 0, 0.93)), box(0.6, 0.40, 0.40, at=(-0.56, 0, 0.73))]))
  | cut(box(0.12, 0.35, 0.42, rot=(0, -20, 0), at=(-0.47, 0, 0.87)))
_fender = side([(-0.50, 0.46), (-0.56, 1.08), (-0.72, 1.00), (-0.88, 0.90), (-1.00, 0.82), (-1.07, 0.77), (-1.09, 0.73), (-1.05, 0.70), (-0.90, 0.62), (-0.70, 0.50)], 0.48)
  | bevel(all, 0.03, segs=3)
tail = union([_hood, _fender]) | cut(well(rx, kr))
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Swingarm: one massive stepped arm per side on a diagonal from the body pivot to the rear hub center.
def seg(len, h, t, u, s) = box(len, t, h) | bevel(all, 0.025, segs=2) | rot(0, -9.1, 0) | move(-0.40 - 0.5 * u, s * 0.30, 0.45 - 0.08 * u)
def arm(s) = [seg(0.21, 0.24, 0.14, 0.17, s), seg(0.20, 0.21, 0.125, 0.50, s), seg(0.19, 0.18, 0.11, 0.83, s)]
swingarm = arm(1) + arm(-1) | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
arm_caps = [cyl(0.075, 0.03, segs=40, axis=y, at=(rx, s * 0.37, wr)) | bevel(outer_rim, 0.012, segs=2) for s in [-1, 1]]
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Lamps: headlight low on the nose, amber corner markers, amber top lamp, red tail bar under the fender tip.
headlight = cyl(0.035, 0.025, segs=32, axis=x) | rot(0, -25, 0) | move(0.968, 0, 0.775)
  | mat("white_lamp", color=(1.0, 0.95, 0.85), emissive=(1.0, 0.95, 0.85), emissive_strength=4)
markers = [box(0.06, 0.02, 0.025, at=(0.23, s * 0.20, 0.79)) | bevel(all, 0.006) for s in [-1, 1]]
  | mat("amber_lamp", color=(1.0, 0.6, 0.15), emissive=(1.0, 0.55, 0.1), emissive_strength=3)
top_lamp = sphere(0.04, segs=24, rings=12) | scale(1.4, 1, 0.8) | move(-0.58, 0, 1.13)
  | mat("amber_lamp", color=(1.0, 0.6, 0.15), emissive=(1.0, 0.55, 0.1), emissive_strength=3)
taillight = box(0.02, 0.24, 0.03, at=(-1.09, 0, 0.745)) | bevel(vertical, 0.008)
  | mat("red_lamp", color=(1.0, 0.15, 0.1), emissive=(1.0, 0.1, 0.05), emissive_strength=4)
