# Bedroom shell. Meters, Z-up. Floor top is z=0. Room x -3..3, y -2.5..2.5, walls 3 m tall.
# Back wall face is y=-2.5, left wall face is x=-3.0. Front (+y) and right (+x) are open for the cutaway view.
floor = box(6, 5, 0.1, at=(0, 0, -0.05)) | mat("carpet", color=(0.42, 0.4, 0.45), roughness=1.0)
wall_back = box(6, 0.1, 3, at=(0, -2.55, 1.5)) | mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)
wall_left = box(0.1, 5, 3, at=(-3.05, 0, 1.5))
  | cut(box(0.3, 1.6, 1.2, at=(-3.05, 0.5, 1.7)))
  | mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)
glass = box(0.02, 1.6, 1.2, at=(-3.05, 0.5, 1.7)) | mat("glass", color=(0.7, 0.85, 0.95), alpha=0.25, roughness=0.05)
