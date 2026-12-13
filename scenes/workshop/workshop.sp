# Workshop showcase scene. Meters, Z-up. Room is open on the front (+y) and right (+x) for a cutaway view.
floor = box(6, 5, 0.1, at=(0, 0, -0.05)) | mat("concrete", color=(0.45, 0.45, 0.47), roughness=0.9)
wall_back = box(6, 0.1, 3, at=(0, -2.55, 1.5)) | mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)
wall_left = box(0.1, 5, 3, at=(-3.05, 0, 1.5))
  | cut(box(0.3, 1.6, 1.2, at=(-3.05, 0.5, 1.7)))
  | mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)
glass = box(0.02, 1.6, 1.2, at=(-3.05, 0.5, 1.7)) | mat("glass", color=(0.7, 0.85, 0.95), alpha=0.25, roughness=0.05)
rug = box(2, 1.4, 0.01, at=(0, 0.6, 0.005)) | mat("rug", color=(0.2, 0.3, 0.5), roughness=1.0)

# Workbench: top and four legs
bench_top = box(2.4, 0.7, 0.06, at=(0, -2.1, 0.9)) | mat("oak", color=(0.62, 0.45, 0.27), roughness=0.7)
bench_legs = union([box(0.08, 0.08, 0.87, at=(x, y, 0.435)) for (x, y) in [(-1.12, -2.4), (-1.12, -1.8), (1.12, -2.4), (1.12, -1.8)]])
  | mat("steel_dark", color=(0.25, 0.26, 0.28), metallic=0.8, roughness=0.4)

# Pegboard with a grid of holes
_holes = [(-1.08 + 0.12 * (k % 19), -2.47, 1.06 + 0.12 * floor(k / 19)) for k in range(95)]
pegboard = box(2.4, 0.04, 0.6, at=(0, -2.47, 1.3))
  | cut(cyl(0.012, 0.1, axis=y), at=_holes)
  | mat("pegboard", color=(0.55, 0.4, 0.25), roughness=0.85)

# Shelf with supports, paint cans and books
shelf = box(2.4, 0.3, 0.04, at=(0, -2.35, 1.8)) | mat("oak", color=(0.62, 0.45, 0.27), roughness=0.7)
shelf_supports = union([box(0.04, 0.25, 0.25, at=(sx * 1.0, -2.37, 1.655)) for sx in [-1, 1]])
  | mat("steel_dark", color=(0.25, 0.26, 0.28), metallic=0.8, roughness=0.4)
cans = union([cyl(0.06, 0.14, at=(0.4 + 0.15 * i, -2.35, 1.89)) for i in range(4)])
  | mat("paint_red", color=(0.75, 0.15, 0.12), metallic=0.3, roughness=0.5)
books = union([box(0.04, 0.2, 0.2 + 0.03 * (i % 3), at=(-1.0 + 0.045 * i, -2.35, 1.82 + (0.2 + 0.03 * (i % 3)) / 2)) for i in range(10)])
  | mat("books", color=(0.2, 0.45, 0.4), roughness=0.8)

# On the bench: two meshing gears, a toolbox and the bracket
gear_a = gear(20, module=0.008, h=0.02, bore=0.015) | move(0.5, -2.1, 0.94)
  | mat("brass", color=(0.8, 0.62, 0.25), metallic=1.0, roughness=0.3)
gear_b = gear(14, module=0.008, h=0.02, bore=0.012) | rot(0, 0, 180 / 14) | move(0.636, -2.1, 0.94)
  | mat("brass", color=(0.8, 0.62, 0.25), metallic=1.0, roughness=0.3)
toolbox = box(0.5, 0.25, 0.22, at=(-0.7, -2.1, 1.04)) | mat("toolbox_red", color=(0.7, 0.1, 0.08), metallic=0.4, roughness=0.45)
toolbox_handle = box(0.2, 0.03, 0.03, at=(-0.7, -2.1, 1.16)) | mat("steel_dark", color=(0.25, 0.26, 0.28), metallic=0.8, roughness=0.4)
bracket = load("models/bracket/bracket.glb") | move(-0.1, -2.1, 0.93)
  | mat("steel", color=(0.55, 0.68, 0.85), metallic=0.9, roughness=0.3)

# Stool
stool_seat = cyl(0.18, 0.04, at=(1.2, -0.6, 0.5)) | mat("oak", color=(0.62, 0.45, 0.27), roughness=0.7)
stool_legs = union([cyl(0.02, 0.48, at=(1.2 + 0.12 * cos(a), -0.6 + 0.12 * sin(a), 0.24)) for a in [0, 2.094, 4.189]])
  | mat("steel_dark", color=(0.25, 0.26, 0.28), metallic=0.8, roughness=0.4)

# Hanging lamp with glowing bulb
lamp_cord = cyl(0.01, 0.7, at=(0, -2.0, 2.65)) | mat("cord", color=(0.05, 0.05, 0.05))
lamp_shade = cone(0.08, 0.3, 0.25, at=(0, -2.0, 2.2)) | mat("lamp_shade", color=(0.1, 0.35, 0.2), metallic=0.5, roughness=0.4)
bulb = sphere(0.07, at=(0, -2.0, 2.05)) | mat("bulb", color=(1.0, 0.9, 0.6), emissive=(1.0, 0.78, 0.45), emissive_strength=3.0)
