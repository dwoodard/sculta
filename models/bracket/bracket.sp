# L-bracket, meters. Base 80x40x5 mm, back wall 80x5x50 mm, 4 mounting holes.
base = box(0.08, 0.04, 0.005, z0=0)
  | mat("steel", color=(0.55, 0.68, 0.85), metallic=0.9, roughness=0.3)
wall = box(0.08, 0.005, 0.05, at=(0, -0.0175, 0.025))
bracket = union([base, wall])
  | cut(cyl(0.004, 0.02, segs=64), at=[(-0.025, 0.006, 0.0025), (0.025, 0.006, 0.0025)])
  | cut(cyl(0.004, 0.02, segs=64, axis=y), at=[(-0.025, -0.0175, 0.035), (0.025, -0.0175, 0.035)])
features(bracket)
