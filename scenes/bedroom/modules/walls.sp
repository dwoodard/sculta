# walls (W14): front wall with door, right wall, trim, baseboards, plates, string lights. Prefixes wall_front, wall_right, walls_*.
# Front wall y 2.5..2.6 (x -3.1..3.1), right wall x 3.0..3.1 (y -2.6..2.6). Interior faces y=2.5 and x=3.0.
wall_front = box(6.2, 0.1, 3, at=(0, 2.55, 1.5))
  | cut(box(0.9, 0.3, 2.15, at=(0.75, 2.55, 0.975)))
  | mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)
wall_right = box(0.1, 5.2, 3, at=(3.05, 0, 1.5)) | mat("plaster", color=(0.82, 0.8, 0.74), roughness=0.95)

# door frame: casing on the interior face around the opening x 0.3..1.2, z 0..2.05
walls_front_door_frame = [box(0.08, 0.03, 2.13, at=(0.26, 2.485, 1.065)), box(0.08, 0.03, 2.13, at=(1.24, 2.485, 1.065)), box(1.06, 0.03, 0.08, at=(0.75, 2.485, 2.09))] | mat("walls_trim", color=(0.9, 0.88, 0.8), roughness=0.6)
# dark gap behind the door
walls_front_door_gap = box(0.9, 0.03, 2.05, at=(0.75, 2.585, 1.025)) | mat("walls_gap", color=(0.03, 0.03, 0.04), roughness=1.0)

# door (built with hinge edge at x=0, y=0, then swung 18 degrees into the room about the hinge at x 1.185, y 2.53)
walls_front_door = box(0.86, 0.04, 2.03, at=(-0.43, 0, 1.025))
  | cut(box(0.26, 0.02, 0.75, at=[(-0.215, -0.02, 0.62), (-0.645, -0.02, 0.62)]))
  | cut(box(0.26, 0.02, 0.7, at=[(-0.215, -0.02, 1.55), (-0.645, -0.02, 1.55)]))
  | rot(0, 0, 18) | move(1.185, 2.53, 0)
  | mat("walls_door", color=(0.6, 0.43, 0.27), roughness=0.8)
walls_front_door_knob = cyl(0.009, 0.04, axis=y, at=(-0.8, -0.04, 1.05))
  | add(cyl(0.034, 0.008, axis=y, at=(-0.8, -0.024, 1.05)))
  | add(sphere(0.03, segs=14, rings=10, at=(-0.8, -0.065, 1.05)))
  | rot(0, 0, 18) | move(1.185, 2.53, 0)
  | mat("walls_brass", color=(0.78, 0.62, 0.3), metallic=0.8, roughness=0.35)
walls_front_door_hinges = cyl(0.011, 0.12, at=[(0, -0.022, 0.3), (0, -0.022, 1.0), (0, -0.022, 1.75)])
  | add(box(0.045, 0.006, 0.11), at=[(-0.0225, -0.0235, 0.3), (-0.0225, -0.0235, 1.0), (-0.0225, -0.0235, 1.75)])
  | rot(0, 0, 18) | move(1.185, 2.53, 0)
  | mat("walls_steel", color=(0.45, 0.45, 0.47), metallic=0.8, roughness=0.4)
walls_front_door_hook = box(0.3, 0.01, 0.05, at=(-0.43, -0.0245, 1.8))
  | add(cyl(0.007, 0.05, axis=y, at=[(-0.52, -0.05, 1.8), (-0.43, -0.05, 1.8), (-0.34, -0.05, 1.8)]))
  | add(sphere(0.013, segs=10, rings=8, at=[(-0.52, -0.075, 1.8), (-0.43, -0.075, 1.8), (-0.34, -0.075, 1.8)]))
  | rot(0, 0, 18) | move(1.185, 2.53, 0)
  | mat("walls_steel", color=(0.45, 0.45, 0.47), metallic=0.8, roughness=0.4)

# baseboards 0.12 high, 0.02 deep; corners butt without overlap
walls_front_baseboard = [box(3.22, 0.02, 0.12, at=(-1.39, 2.49, 0.06)), box(1.72, 0.02, 0.12, at=(2.14, 2.49, 0.06))] | mat("walls_trim", color=(0.9, 0.88, 0.8), roughness=0.6)
walls_right_baseboard = box(0.02, 4.96, 0.12, at=(2.99, 0, 0.06)) | mat("walls_trim", color=(0.9, 0.88, 0.8), roughness=0.6)
walls_baseboard_back = box(6, 0.02, 0.12, at=(0, -2.49, 0.06)) | mat("walls_trim", color=(0.9, 0.88, 0.8), roughness=0.6)
walls_baseboard_left = box(0.02, 4.96, 0.12, at=(-2.99, 0, 0.06)) | mat("walls_trim", color=(0.9, 0.88, 0.8), roughness=0.6)

# switch plate and outlets
walls_front_switch = box(0.075, 0.012, 0.12, at=(1.45, 2.494, 1.25))
  | add(box(0.014, 0.012, 0.034, at=(1.45, 2.484, 1.255)))
  | mat("walls_plate", color=(0.92, 0.9, 0.82), roughness=0.5)
walls_front_outlet = box(0.075, 0.012, 0.12, at=(-1.2, 2.494, 0.3))
  | cut(cyl(0.011, 0.01, axis=y, at=[(-1.2, 2.491, 0.33), (-1.2, 2.491, 0.27)]))
  | mat("walls_plate", color=(0.92, 0.9, 0.82), roughness=0.5)
walls_right_outlet = box(0.012, 0.075, 0.12, at=(2.994, 1.5, 0.3))
  | cut(cyl(0.011, 0.01, axis=x, at=[(2.991, 1.5, 0.33), (2.991, 1.5, 0.27)]))
  | mat("walls_plate", color=(0.92, 0.9, 0.82), roughness=0.5)

# string lights, same look as deco.sp back wall
def walls_sg(i) = 2.86 - 0.36 * (i % 8) / 8 * (1 - (i % 8) / 8)
walls_front_wire = tube([(-2.97 + i * 0.10661, 2.465, walls_sg(i)) for i in range(57)], r=0.004) | mat("deco_wire", color=(0.1, 0.25, 0.12), roughness=0.7)
walls_front_bulbs = [sphere(0.016, segs=8, rings=6, at=(-2.97 + (8 * floor(k / 3) + 2 * (k % 3) + 2) * 0.10661, 2.465, walls_sg(8 * floor(k / 3) + 2 * (k % 3) + 2) - 0.025)) for k in range(21)] | mat("deco_bulb", color=(1.0, 0.82, 0.5), emissive=(1.0, 0.72, 0.35), emissive_strength=3.0, roughness=0.3)
walls_right_wire = tube([(2.965, -2.45 + i * 0.1536, walls_sg(i)) for i in range(33)], r=0.004) | mat("deco_wire", color=(0.1, 0.25, 0.12), roughness=0.7)
walls_right_bulbs = [sphere(0.016, segs=8, rings=6, at=(2.965, -2.45 + (8 * floor(k / 3) + 2 * (k % 3) + 2) * 0.1536, walls_sg(8 * floor(k / 3) + 2 * (k % 3) + 2) - 0.025)) for k in range(12)] | mat("deco_bulb", color=(1.0, 0.82, 0.5), emissive=(1.0, 0.72, 0.35), emissive_strength=3.0, roughness=0.3)
