# Halcyon: long, low red capsule motorcycle. Domed hub covers, tall clear windscreen over a stepped tank,
# black bucket seat set into a tall tail hump, chunky stepped swingarm. See SPEC.md.
# Meters, Z-up, X forward, wheels on the ground at z=0.
wr = 0.34
tr = 0.11
wb = 1.74
fx = wb / 2
rx = -wb / 2
kf = 1.4
kr = 1.8

# Side-profile helper: polygon in (x, z), extruded symmetrically across Y.
def side(pts, w) = extrude2d(pts, -w / 2, w / 2) | rot(90, 0, 0)
def well(x, k) = cyl(wr + 0.035, 2 * (tr * k + 0.055), segs=48, axis=y, at=(x, 0, wr))

# Wheels: fat tires (rear fatter), big domed red hub covers, thin silver ring where cover meets tire.
def tire(x, k) = torus(wr - tr, tr, segs=56, rings=18, rot=(90, 0, 0), at=(x, 0, wr)) | scale(1, k, 1)
def dome(x, k) = revolve([(0, -(tr * k + 0.035)), (0.12, -(tr * k + 0.03)), (0.22, -(tr * k + 0.012)), (0.275, -(tr * k - 0.02)), (0.275, tr * k - 0.02), (0.22, tr * k + 0.012), (0.12, tr * k + 0.03), (0, tr * k + 0.035)], segs=56)
  | rot(90, 0, 0) | move(x, 0, wr)
def ring(x, k) = [torus(0.275, 0.01, segs=56, rings=8, rot=(90, 0, 0), at=(x, s * (tr * k - 0.012), wr)) for s in [-1, 1]]
tires = [tire(fx, kf), tire(rx, kr)] | mat("rubber", color=(0.05, 0.05, 0.06), roughness=0.9)
hubs = [dome(fx, kf), dome(rx, kr)] | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)
rims = ring(fx, kf) + ring(rx, kr) | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)
# Rear hub: silver cap above center, small red pod below.
hub_caps = [cyl(0.055, 0.03, segs=32, axis=y, at=(rx + 0.04, s * (tr * kr + 0.03), wr + 0.12)) | bevel(outer_rim, 0.01) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)
hub_pods = [sphere(0.03, segs=20, rings=10) | move(rx + 0.02, s * (tr * kr + 0.025), wr - 0.13) for s in [-1, 1]]
  | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)

# Front fairing: deep block wrapping the top of the front wheel, plan-tapered toward the nose.
nose = side([(0.18, 0.40), (0.55, 0.38), (1.00, 0.40), (1.18, 0.48), (1.22, 0.60), (1.14, 0.74), (0.90, 0.80), (0.40, 0.82), (0.18, 0.80)], 0.58)
  | intersect(extrude2d([(0.1, -0.3), (0.55, -0.3), (1.3, -0.2), (1.3, 0.2), (0.55, 0.3), (0.1, 0.3)], 0, 1.2))
  | bevel(all, 0.04, segs=3)
  | cut(well(fx, kf))
  | cut(box(0.7, 0.01, 0.008), at=[(0.70, 0.29, 0.62), (0.70, -0.29, 0.62)])
  | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)

# Stepped tank under the windscreen, with a raised center ridge.
tank = [side([(0.30, 0.78), (0.30, 0.90), (0.50, 0.94), (0.85, 0.86), (0.95, 0.80)], 0.34) | bevel(all, 0.02, segs=2),
        side([(0.36, 0.90), (0.36, 0.98), (0.48, 1.00), (0.72, 0.92), (0.72, 0.88)], 0.14) | bevel(all, 0.015, segs=2)]
  | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)

# Tall clear windscreen rising from the nose to above the grips, wavy top edge.
screen = side([(1.10, 0.74), (0.85, 0.92), (0.62, 1.08), (0.50, 1.18), (0.42, 1.16), (0.40, 1.08), (0.36, 0.95), (0.36, 0.80)], 0.54)
  | intersect(extrude2d([(0.2, -0.27), (0.6, -0.27), (1.2, -0.18), (1.2, 0.18), (0.6, 0.27), (0.2, 0.27)], 0, 1.4))
  | cut(cyl(0.16, 0.5, segs=32, axis=x, at=(0.5, 0, 1.26)))
  | bevel(all, 0.02, segs=3)
  | mat("clear_glass", color=(0.85, 0.92, 0.96, 0.28), alpha=0.28, transmission=0.8, roughness=0.03)

# Handlebar through the screen, black grips outside it.
bar = cyl(0.016, 0.58, segs=20, axis=y, at=(0.44, 0, 1.0)) | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
grips = [cyl(0.026, 0.12, segs=20, axis=y, at=(0.44, s * 0.33, 1.0)) | bevel(outer_rim, 0.008) for s in [-1, 1]]
  | mat("grip_black", color=(0.06, 0.06, 0.07), roughness=0.8)

# Mid body: seat tub walls and an angular lower body flowing from the fairing to the rear.
spine = side([(-0.50, 0.30), (-0.20, 0.20), (0.40, 0.22), (0.40, 0.70), (0.20, 0.70), (-0.50, 0.66)], 0.44)
  | bevel(all, 0.03, segs=3)
  | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)
belly = side([(-0.42, 0.20), (-0.20, 0.12), (0.35, 0.14), (0.50, 0.30), (0.40, 0.34), (-0.42, 0.34)], 0.30)
  | bevel(all, 0.02, segs=2)
  | mat("gunmetal", color=(0.22, 0.23, 0.26), metallic=0.85, roughness=0.35)
# Engine cover discs, round side pods, grab rings.
covers = [cyl(0.085, 0.03, segs=40, axis=y, at=(-0.28, s * 0.23, 0.40)) | bevel(outer_rim, 0.012, segs=2)
          | cut(box(0.2, 0.012, 0.012, at=(-0.28, s * 0.245, 0.40))) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)
pods = [sphere(1, segs=32, rings=16) | scale(0.09, 0.05, 0.09) | move(-0.02, s * 0.22, 0.32) for s in [-1, 1]]
  | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)
grab_rings = [torus(0.045, 0.008, segs=32, rings=8, rot=(90, 0, 0), at=(0.10, s * 0.226, 0.55)) for s in [-1, 1]]
  | mat("chrome", color=(0.8, 0.82, 0.85), metallic=1.0, roughness=0.12)

# Tail: tall rounded hump wrapping behind the seat and over the rear wheel.
tail = side([(-0.46, 0.60), (-0.48, 0.90)] + [(-0.80 + 0.34 * cos((30 + 15 * i) * pi / 180), 0.78 + 0.38 * sin((30 + 15 * i) * pi / 180)) for i in range(13)] + [(-0.95, 0.48), (-0.55, 0.48)], 0.62)
  | intersect(extrude2d([(-1.3, -0.25), (-1.0, -0.31), (-0.4, -0.31), (-0.4, 0.31), (-1.0, 0.31), (-1.3, 0.25)], 0, 1.4))
  | bevel(all, 0.03, segs=3)
  | cut(well(rx, kr))
  | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)

# Swingarm: chunky stepped blocks from the body down to each rear hub.
def blk(sx, sy, sz, x, y, z) = box(sx, sy, sz) | bevel(all, 0.02, segs=2) | move(x, y, z)
def arm(s) = [blk(0.18, 0.12, 0.22, -0.52, s * 0.32, 0.50), blk(0.18, 0.13, 0.19, -0.68, s * 0.32, 0.44), blk(0.16, 0.12, 0.16, -0.83, s * 0.32, 0.37)]
swingarm = arm(1) + arm(-1) | mat("red_paint", color=(0.85, 0.12, 0.06), metallic=0.3, roughness=0.2)

# Black bucket seat: low pan rising to a tall back against the tail, split into cushions.
seat = side([(0.20, 0.64), (0.20, 0.70), (0.10, 0.72), (-0.30, 0.70), (-0.38, 0.74), (-0.44, 0.88), (-0.50, 1.04), (-0.58, 1.08), (-0.62, 0.96), (-0.56, 0.62)], 0.34)
  | bevel(all, 0.03, segs=3)
  | cut(box(0.014, 0.5, 0.05), at=[(-0.06, 0, 0.72), (-0.36, 0, 0.74)])
  | mat("seat_black", color=(0.07, 0.07, 0.08), roughness=0.7)

# Lamps: amber top lamp on the tail, amber markers at the fairing corners, headlight, tail light.
top_lamp = sphere(0.04, segs=24, rings=12) | scale(1.4, 1, 0.8) | move(-0.80, 0, 1.155)
  | mat("amber_lamp", color=(1.0, 0.6, 0.15), emissive=(1.0, 0.55, 0.1), emissive_strength=3)
markers = [box(0.06, 0.02, 0.025, at=(0.23, s * 0.29, 0.77)) | bevel(all, 0.006) for s in [-1, 1]]
  | mat("amber_lamp", color=(1.0, 0.6, 0.15), emissive=(1.0, 0.55, 0.1), emissive_strength=3)
headlight = cyl(0.06, 0.03, segs=32, axis=x, at=(1.215, 0, 0.58))
  | mat("white_lamp", color=(1.0, 0.95, 0.85), emissive=(1.0, 0.95, 0.85), emissive_strength=4)
taillight = box(0.03, 0.30, 0.05, at=(-1.135, 0, 0.78)) | bevel(vertical, 0.01)
  | mat("red_lamp", color=(1.0, 0.15, 0.1), emissive=(1.0, 0.1, 0.05), emissive_strength=4)
