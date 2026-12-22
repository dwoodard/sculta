# Halcyon v4: long, low red capsule motorcycle slung between two oversized fat wheels, open mid-section
# with trellis frame, finned V-twin and chrome exhaust. See SPEC.md.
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

# Wheels: fat tires with tread grooves and gold sidewall stripes, domed red hub covers, silver ring at the tire.
def tire(x, k) = torus(wr - tr, tr, segs=64, rings=20, rot=(90, 0, 0), at=(x, 0, wr))
  | cut([torus(wr - tr + sqrt(tr * tr - g * g), 0.007, segs=64, rings=8, rot=(90, 0, 0), at=(x, g, wr)) for g in [-0.04, 0, 0.04]])
  | scale(1, k, 1)
def dome(x, k) = revolve([(0, -(tr * k + 0.035)), (0.13, -(tr * k + 0.03)), (0.24, -(tr * k + 0.012)), (0.30, -(tr * k - 0.02)), (0.30, tr * k - 0.02), (0.24, tr * k + 0.012), (0.13, tr * k + 0.03), (0, tr * k + 0.035)], segs=64)
  | rot(90, 0, 0) | move(x, 0, wr)
  | cut([torus(0.20, 0.007, segs=64, rings=8, rot=(90, 0, 0), at=(x, s * (tr * k + 0.019), wr)) for s in [-1, 1]])
def ports(x, k) = [cyl(0.022, 0.03, segs=20, axis=y, at=(x + 0.13 * cos(pi * (i // 2) / 3), (2 * (i % 2) - 1) * (tr * k + 0.03), wr + 0.13 * sin(pi * (i // 2) / 3))) for i in range(12)]
def ring(x, k) = [torus(0.30, 0.01, segs=64, rings=8, rot=(90, 0, 0), at=(x, s * (tr * k - 0.012), wr)) for s in [-1, 1]]
def stripe(x, k) = [torus(0.33, 0.006, segs=64, rings=8, rot=(90, 0, 0), at=(x, s * k * 0.0894, wr)) for s in [-1, 1]]
tires = [tire(fx, kf), tire(rx, kr)] | mat("rubber", color=(0.05, 0.05, 0.06), roughness=0.9)
stripes = stripe(fx, kf) + stripe(rx, kr) | mat("gold", color=(0.85, 0.65, 0.2), metallic=0.6, roughness=0.35)
hubs = [dome(fx, kf) | cut(ports(fx, kf)), dome(rx, kr)] | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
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
  | cut([box(0.014, 0.03, 0.12, at=(0.30 + 0.04 * (i // 2), (2 * (i % 2) - 1) * 0.235, 0.55)) for i in range(8)])
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)
sensors = [cyl(0.025, 0.012, segs=24, axis=y, at=(0.75, s * 0.238, 0.64)) | bevel(outer_rim, 0.004) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)

# Stepped tank on the upper body, raised faceted center ridge.
tank = [side([(0.30, 0.82), (0.30, 0.93), (0.50, 0.96), (0.80, 0.88), (0.90, 0.82)], 0.30) | bevel(all, 0.02, segs=2),
        side([(0.46, 0.93), (0.46, 0.97), (0.55, 0.99), (0.76, 0.94), (0.76, 0.90)], 0.14) | bevel(all, 0.015, segs=2)]
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Windscreen: thin smoked sheet, open at the bottom and rear, tapered in plan, center dip between two horns.
_scr = side([(0.50, 0.80), (0.97, 0.80), (0.88, 0.89), (0.76, 0.99), (0.64, 1.08), (0.56, 1.15), (0.52, 1.18), (0.50, 1.18)], 0.42)
  | intersect(extrude2d([(0.4, -0.21), (0.5, -0.21), (1.0, -0.14), (1.0, 0.14), (0.5, 0.21), (0.4, 0.21)], 0, 1.5))
screen = _scr
  | cut(_scr | move(-0.50, 0, -0.80) | scale(1.051, 0.97, 0.985) | move(0.47, 0, 0.79))
  | cut(cyl(0.12, 0.8, segs=40, axis=x, at=(0.60, 0, 1.22)))
  | mat("smoke_glass", color=(0.06, 0.06, 0.08, 0.6), alpha=0.6, transmission=0.3, roughness=0.04, double_sided=true)

# Clip-on grips: stubs rise from the fairing top edge outside the screen; grips angle 15 deg down, 10 deg back.
clipons = [tube([(0.62, s * 0.205, 0.82), (0.615, s * 0.215, 0.88), (0.61, s * 0.225, 0.925)], r=0.016) for s in [-1, 1]]
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
grips = [tube([(0.61, s * 0.22, 0.925), (0.58, s * 0.34, 0.895)], r=0.026) for s in [-1, 1]]
  | mat("grip_black", color=(0.06, 0.06, 0.07), roughness=0.8)

# Open mid-section. Trellis frame: top and bottom rails per side joined by zigzag diagonals.
def rails(s) = [tube([(0.30, s * 0.145, 0.60), (-0.44, s * 0.145, 0.58)], r=0.012), tube([(0.30, s * 0.145, 0.43), (-0.44, s * 0.145, 0.44)], r=0.012)]
def zig(s) = [tube([(0.28 - 0.17 * j, s * 0.145, 0.595), (0.195 - 0.17 * j, s * 0.145, 0.435)], r=0.01) for j in range(4)]
def zag(s) = [tube([(0.195 - 0.17 * j, s * 0.145, 0.435), (0.11 - 0.17 * j, s * 0.145, 0.595)], r=0.01) for j in range(4)]
frame = rails(1) + rails(-1) + zig(1) + zig(-1) + zag(1) + zag(-1) | mat("frame_black", color=(0.05, 0.05, 0.06), metallic=0.6, roughness=0.45)
# Knee panels close the mid-section above z=0.45: shallow knee recesses, a window showing the cylinder fins.
knee_panels = side([(0.24, 0.45), (0.24, 0.62), (-0.42, 0.60), (-0.42, 0.45)], 0.40) | bevel(all, 0.02, segs=2)
  | cut(box(0.15, 0.06, 0.18), at=[(0.125, 0.20, 0.62), (0.125, -0.20, 0.62)])
  | cut(box(0.26, 0.5, 0.10, at=(-0.03, 0, 0.52)))
  | mat("red_paint", color=(0.88, 0.16, 0.08), metallic=0.3, roughness=0.2)

# Engine: V-twin. Rounded crankcase, two finned cylinders leaning 30 degrees fore and aft, heads under the seat.
crankcase = box(0.40, 0.24, 0.22, at=(-0.02, 0, 0.30)) | bevel(all, 0.03, segs=3)
  | mat("alloy", color=(0.62, 0.63, 0.66), metallic=0.9, roughness=0.35)
def jug(p, bx) = ([cyl(0.05, 0.22, segs=32, at=(0, 0, 0.11))] + [cyl(0.075, 0.007, segs=32, at=(0, 0, 0.03 + 0.022 * i)) for i in range(8)]) | rot(0, p, 0) | move(bx, 0, 0.40)
cylinders = [jug(30, 0.03), jug(-30, -0.07)] | mat("fin_dark", color=(0.12, 0.12, 0.13), metallic=0.7, roughness=0.4)
heads = [box(0.12, 0.12, 0.05, at=(0, 0, 0.235)) | bevel(all, 0.012) | rot(0, p, 0) | move(bx, 0, 0.40) for (p, bx) in [(30, 0.03), (-30, -0.07)]]
  | mat("alloy", color=(0.62, 0.63, 0.66), metallic=0.9, roughness=0.35)
covers = [cyl(0.07, 0.02, segs=40, axis=y, at=(-0.02, s * 0.128, 0.30)) | bevel(outer_rim, 0.008, segs=2)
          | cut(box(0.16, 0.012, 0.012, at=(-0.02, s * 0.138, 0.30))) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)

# Exhaust: two chrome headers merging into one right-side muffler under the swingarm.
headers = [tube([(0.16, 0.04, 0.56), (0.19, 0.08, 0.45), (0.20, 0.12, 0.30), (0.15, 0.14, 0.18), (-0.05, 0.16, 0.15), (-0.30, 0.18, 0.15), (-0.42, 0.26, 0.18), (-0.47, 0.30, 0.21)], r=0.022),
           tube([(-0.22, 0.04, 0.56), (-0.28, 0.08, 0.46), (-0.32, 0.10, 0.30), (-0.36, 0.14, 0.20), (-0.42, 0.24, 0.18), (-0.48, 0.30, 0.21)], r=0.022)]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)
muffler = cyl(0.06, 0.42, segs=40, axis=x, at=(-0.68, 0.30, 0.21)) | bevel(outer_rim, 0.012, segs=2)
  | cut(cyl(0.04, 0.1, segs=32, axis=x, at=(-0.89, 0.30, 0.21)))
  | mat("titanium", color=(0.35, 0.36, 0.40), metallic=0.95, roughness=0.25)

# Rear-set footpegs on brackets off the lower frame rail; slotted heel guard on the exhaust side.
pegs = [cyl(0.013, 0.10, segs=20, axis=y, at=(-0.14, s * 0.25, 0.30)) | cut([cyl(0.016, 0.004, segs=20, axis=y, at=(-0.14, s * (0.21 + 0.02 * i), 0.30)) for i in range(5)]) for s in [-1, 1]]
  | mat("alloy", color=(0.62, 0.63, 0.66), metallic=0.9, roughness=0.35)
peg_brackets = [box(0.04, 0.05, 0.17, at=(-0.14, s * 0.175, 0.37)) | bevel(all, 0.008) for s in [-1, 1]]
  | mat("frame_black", color=(0.05, 0.05, 0.06), metallic=0.6, roughness=0.45)
heel_guard = box(0.20, 0.006, 0.10, at=(-0.24, 0.195, 0.36)) | bevel(vertical, 0.02)
  | cut(box(0.012, 0.02, 0.06), at=[(-0.31 + 0.035 * i, 0.195, 0.36) for i in range(5)])
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
skid = side([(0.30, 0.27), (0.14, 0.12), (-0.24, 0.12), (-0.42, 0.26), (-0.36, 0.28), (-0.20, 0.18), (0.10, 0.18), (0.24, 0.29)], 0.26)
  | bevel(all, 0.01)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)

# Seat: low quilted pan with side bolsters, low padded bum-stop backed by the tail hood.
seat = [side([(0.18, 0.62), (0.18, 0.67), (0.10, 0.69), (-0.38, 0.69), (-0.40, 0.62)], 0.36) | bevel(all, 0.025, segs=3)
        | cut(box(0.014, 0.5, 0.04), at=[(-0.02, 0, 0.69), (-0.20, 0, 0.69)])
        | cut(box(0.50, 0.012, 0.03, at=(-0.10, 0, 0.69)), at=[(-0.10, -0.07, 0.69), (-0.10, 0.07, 0.69)]),
        side([(-0.38, 0.64), (-0.38, 0.84), (-0.41, 0.86), (-0.46, 0.86), (-0.46, 0.64)], 0.32) | bevel(all, 0.02, segs=3)]
  | mat("seat_black", color=(0.07, 0.07, 0.08), roughness=0.7)
bolsters = [sphere(1, segs=32, rings=16) | scale(0.25, 0.035, 0.03) | move(-0.10, s * 0.165, 0.69) for s in [-1, 1]]
  | mat("seat_black", color=(0.07, 0.07, 0.08), roughness=0.7)
leds = [tube([(-0.375, s * 0.15, 0.68), (-0.375, s * 0.15, 0.83)], r=0.006) for s in [-1, 1]]
  | mat("blue_led", color=(0.2, 0.5, 1.0), emissive=(0.2, 0.5, 1.0), emissive_strength=4)

# Tail: narrow rounded hood rising behind the rider's lower back, then a long fender sloping over the rear tire.
_hood = side([(-0.42, 0.60), (-0.44, 0.95), (-0.48, 1.08), (-0.54, 1.13), (-0.64, 1.12), (-0.70, 1.04), (-0.70, 0.60)], 0.40)
  | intersect(union([cyl(0.20, 0.6, segs=40, axis=x, at=(-0.56, 0, 0.93)), box(0.6, 0.40, 0.40, at=(-0.56, 0, 0.73))]))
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

# Fit check: hidden 1.75 m rider in a 35-degree tuck (SPEC section 14). Helpers only, never exported.
# To see the rider, append rider_view.sp:  cat halcyon.sp rider_view.sp | sculta eval --scene --render out.png
# limb(): tapered segment from (x0,y0,z0) to (x1,y1,z1), radius r0 at the start and r1 at the end.
def len3(dx, dy, dz) = sqrt(dx * dx + dy * dy + dz * dz)
def limb(x0, y0, z0, x1, y1, z1, r0, r1) = cone(r0, r1, len3(x1 - x0, y1 - y0, z1 - z0), segs=24)
  | rot(0, acos((z1 - z0) / len3(x1 - x0, y1 - y0, z1 - z0)) * 180 / pi, 0) | rot(0, 0, atan2(y1 - y0, x1 - x0) * 180 / pi)
  | move((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
def blob(sx, sy, sz, p, x, y, z) = sphere(1, segs=24, rings=14) | scale(sx, sy, sz) | rot(0, p, 0) | move(x, y, z)
# Joints: shoulder S, elbow E, wrist W, hip H, knee K, ankle A (mirrored in y by s).
def arm(s) = [sphere(0.058, segs=20, rings=10) | move(0.13, s * 0.185, 1.075), limb(0.13, s * 0.185, 1.075, 0.37, s * 0.28, 0.90, 0.048, 0.038), sphere(0.039, segs=20, rings=10) | move(0.37, s * 0.28, 0.90), limb(0.37, s * 0.28, 0.90, 0.56, s * 0.295, 0.912, 0.038, 0.029)]
def leg(s) = [limb(-0.30, s * 0.10, 0.78, 0.13, s * 0.25, 0.66, 0.08, 0.052), sphere(0.052, segs=20, rings=10) | move(0.13, s * 0.25, 0.66), limb(0.13, s * 0.25, 0.66, -0.20, s * 0.27, 0.37, 0.05, 0.036)]
_r_jacket = union([limb(-0.30, 0, 0.82, 0.08, 0, 1.03, 0.12, 0.14), blob(0.15, 0.15, 0.11, -30, -0.10, 0, 0.93), blob(0.17, 0.20, 0.125, -30, 0.04, 0, 1.01), limb(0.11, 0, 1.07, 0.20, 0, 1.16, 0.08, 0.072) | cut(limb(0.09, 0, 1.05, 0.24, 0, 1.20, 0.056, 0.05))] + arm(1) + arm(-1))
_r_pants = union([blob(0.13, 0.17, 0.11, -30, -0.28, 0, 0.82)] + leg(1) + leg(-1))
_r_skin = union([limb(0.15, 0, 1.10, 0.23, 0, 1.18, 0.048, 0.042), blob(0.095, 0.075, 0.105, -10, 0.28, 0, 1.24), blob(0.055, 0.06, 0.045, 0, 0.325, 0, 1.185), cone(0.013, 0.005, 0.02, segs=12) | rot(0, 100, 0) | move(0.372, 0, 1.235), blob(0.012, 0.008, 0.028, 0, 0.27, 0.077, 1.24), blob(0.012, 0.008, 0.028, 0, 0.27, -0.077, 1.24)])
_r_hair = union([blob(0.105, 0.083, 0.105, -10, 0.265, 0, 1.255) | cut(box(0.2, 0.3, 0.2, at=(0.43, 0, 1.18))), limb(0.22, 0, 1.33, 0.13, 0, 1.36, 0.03, 0.004), limb(0.20, 0.05, 1.32, 0.12, 0.09, 1.33, 0.025, 0.004), limb(0.20, -0.05, 1.32, 0.12, -0.09, 1.33, 0.025, 0.004), limb(0.31, 0, 1.33, 0.37, 0, 1.31, 0.025, 0.004)])
_r_gloves = union([blob(0.05, 0.045, 0.032, 0, 0.59, s * 0.29, 0.913) for s in [-1, 1]] + [blob(0.022, 0.012, 0.012, 0, 0.585, s * 0.255, 0.93) for s in [-1, 1]])
_r_boots = union([limb(-0.20, s * 0.27, 0.37, -0.0845, s * 0.2675, 0.4715, 0.042, 0.045) for s in [-1, 1]] + [blob(0.12, 0.045, 0.042, 11.6, -0.14, s * 0.26, 0.322) for s in [-1, 1]] + [box(0.05, 0.08, 0.03, at=(-0.235, s * 0.26, 0.31)) for s in [-1, 1]])
_rider = union([_r_jacket, _r_pants, _r_skin, _r_hair, _r_gloves, _r_boots])
