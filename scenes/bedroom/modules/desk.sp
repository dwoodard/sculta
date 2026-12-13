# desk module: desk, PC, CRT, chair, clutter. Zone x 1.0..3.0, y -2.5..-0.3
# --- desk body ---
desk_top = box(1.8, 0.7, 0.04) | rot(0, 0, 0.8) | move(2.05, -2.14, 0.73)
  | mat("desk_wood", color=(0.62, 0.45, 0.28), roughness=0.8)
desk_side = box(0.04, 0.66, 0.71, z0=0) | move(1.2, -2.15, 0)
  | mat("desk_wood", color=(0.62, 0.45, 0.28), roughness=0.8)
desk_back = box(1.6, 0.02, 0.4, z0=0.3) | move(2.05, -2.47, 0)
  | mat("desk_wood", color=(0.62, 0.45, 0.28), roughness=0.8)
desk_unit = box(0.55, 0.66, 0.71, z0=0) | move(2.62, -2.15, 0)
  | mat("desk_wood_dark", color=(0.5, 0.36, 0.22), roughness=0.85)
# closed drawer fronts (thin plates, slightly off the unit face)
desk_front_mid = box(0.5, 0.02, 0.2, z0=0.27) | rot(0, 0, 1) | move(2.62, -1.804, 0)
  | mat("desk_drawer", color=(0.7, 0.55, 0.36), roughness=0.8)
desk_front_low = box(0.5, 0.02, 0.2, z0=0.04) | rot(0, 0, -1.5) | move(2.62, -1.804, 0)
  | mat("desk_drawer", color=(0.7, 0.55, 0.36), roughness=0.8)
# top drawer pulled out a little and crooked
desk_drawer_open = box(0.5, 0.3, 0.12) | add(box(0.5, 0.02, 0.2, at=(0, 0.16, 0.03))) | rot(0, 0, 4) | move(2.62, -1.7, 0.57)
  | mat("desk_drawer", color=(0.7, 0.55, 0.36), roughness=0.8)
desk_knobs = [cyl(0.012, 0.03, axis=y, at=(2.62 + 0.0, -1.79, z)) for z in [0.37, 0.14]]
  | mat("desk_knob", color=(0.15, 0.15, 0.15), roughness=0.4)

# --- PC tower (beige) ---
desk_pc = box(0.2, 0.44, 0.42, z0=0) | bevel(vertical, 0.01) | rot(0, 0, -5) | move(1.33, -2.22, 0.749)
  | mat("desk_beige", color=(0.82, 0.78, 0.65), roughness=0.6)
desk_pc_drive = box(0.15, 0.01, 0.03) | rot(0, 0, -5) | move(1.3, -1.995, 1.05)
  | mat("desk_dark", color=(0.18, 0.18, 0.17), roughness=0.5)
desk_pc_led = box(0.015, 0.012, 0.012) | rot(0, 0, -5) | move(1.38, -1.995, 0.95)
  | mat("desk_led", color=(0.1, 0.8, 0.2), emissive=(0.1, 1.0, 0.2), emissive_strength=2.0)

# --- CRT monitor ---
desk_crt_body = box(0.44, 0.1, 0.38) | add(cone(0.17, 0.08, 0.3, rot=(90, 0, 0), at=(0, -0.2, -0.01)) ) | rot(0, 0, 7) | move(2.12, -2.14, 0.96)
  | mat("desk_beige", color=(0.82, 0.78, 0.65), roughness=0.6)
desk_crt_screen = box(0.33, 0.012, 0.26) | rot(0, 0, 7) | move(2.12 - 0.006, -2.14 + 0.05 + 0.001 + 0.0, 0.96)
  | mat("desk_screen", color=(0.05, 0.2, 0.15), emissive=(0.1, 0.9, 0.55), emissive_strength=1.2)
desk_crt_foot = box(0.26, 0.24, 0.03) | rot(0, 0, 7) | move(2.12, -2.2, 0.764)
  | mat("desk_dark", color=(0.18, 0.18, 0.17), roughness=0.5)

# --- keyboard and mouse ---
desk_kbd = box(0.46, 0.17, 0.03) | rot(0, 0, -6) | move(2.1, -1.93, 0.765)
  | mat("desk_beige", color=(0.82, 0.78, 0.65), roughness=0.6)
desk_kbd_keys = box(0.42, 0.12, 0.012) | rot(0, 0, -6) | move(2.1, -1.93, 0.786)
  | mat("desk_keys", color=(0.55, 0.53, 0.47), roughness=0.5)
desk_mouse = box(0.06, 0.1, 0.03) | bevel(vertical, 0.015) | rot(0, 0, 20) | move(2.5, -1.95, 0.765)
  | mat("desk_beige", color=(0.82, 0.78, 0.65), roughness=0.6)
desk_mouse_cord = tube([(2.53, -2.0, 0.768), (2.6, -2.08, 0.762), (2.45, -2.2, 0.762), (2.3, -2.2, 0.762), (2.3, -2.35, 0.762), (1.6, -2.4, 0.762), (1.4, -2.3, 0.78), (1.38, -2.1, 0.78)], r=0.004)
  | mat("desk_dark", color=(0.18, 0.18, 0.17), roughness=0.5)

# --- chair, pushed out at an angle ---
desk_chair_seat = box(0.46, 0.44, 0.07) | bevel(vertical, 0.04) | rot(5, -4, 0) | move(0, 0, 0.47) | rot(0, 0, 190) | move(2.08, -1.5, 0)
  | mat("desk_chair_fab", color=(0.15, 0.2, 0.4), roughness=0.9)
desk_chair_back = box(0.42, 0.06, 0.38) | rot(-8, 0, 0) | move(0.0, -0.2, 0.69) | rot(5, -4, 0) | rot(0, 0, 190) | move(2.08, -1.5, 0)
  | mat("desk_chair_fab", color=(0.15, 0.2, 0.4), roughness=0.9)
desk_chair_post = cyl(0.025, 0.4, z0=0.1) | move(0, 0, 0.0) | rot(0, 0, 190) | move(2.08, -1.5, 0)
  | mat("desk_chrome", color=(0.5, 0.5, 0.52), metallic=0.8, roughness=0.3)
desk_chair_legs = [box(0.3, 0.045, 0.035) | move(0.15, 0, 0.07) | rot(0, 0, 72 * i + 10) for i in range(5)] | rot(0, 0, 190) | move(2.08, -1.5, 0)
  | mat("desk_chair_base", color=(0.12, 0.12, 0.13), roughness=0.5)
desk_chair_wheels = [sphere(0.03, segs=10, rings=6) | move(0.3, 0, 0.03) | rot(0, 0, 72 * i + 10) for i in range(5)] | rot(0, 0, 190) | move(2.08, -1.5, 0)
  | mat("desk_wheel", color=(0.05, 0.05, 0.05), roughness=0.6)

# --- clutter ---
# pizza box with a missing slice
desk_pizza_box = box(0.34, 0.34, 0.045) | shell(0.008, open_top=true) | rot(0, 0, 8) | move(1.66, -1.97, 0.77)
  | mat("desk_cardboard", color=(0.7, 0.58, 0.38), roughness=0.9)
desk_pizza_lid = box(0.34, 0.34, 0.008) | move(0, 0.17, 0) | rot(105, 0, 0) | rot(0, 0, 8) | move(1.684, -2.138, 0.79)
  | mat("desk_cardboard", color=(0.7, 0.58, 0.38), roughness=0.9)
desk_pizza = cyl(0.15, 0.012) | cut(extrude2d([(0, 0), (0.3, -0.1), (0.3, 0.1)], -0.1, 0.1)) | rot(0, 0, 8) | move(1.66, -1.97, 0.783)
  | mat("desk_pizza", color=(0.85, 0.55, 0.2), roughness=0.8)
# soda cans, some tipped over
desk_cans_red = [cyl(0.033, 0.12) | move(2.78, -2.3, 0.81), cyl(0.033, 0.12, axis=x, at=(0, 0, 0.785)) | rot(0, 0, 25) | move(1.85, -1.88, 0)]
  | mat("desk_can_red", color=(0.8, 0.1, 0.1), metallic=0.6, roughness=0.3)
desk_cans_blue = [cyl(0.033, 0.12, axis=y, at=(2.35, -2.38, 0.785)), cyl(0.033, 0.12) | move(1.5, -2.42, 0.81)]
  | mat("desk_can_blue", color=(0.1, 0.25, 0.75), metallic=0.6, roughness=0.3)
desk_can_floor = cyl(0.033, 0.12, axis=x) | rot(0, 0, -30) | move(2.3, -1.45, 0.034)
  | mat("desk_can_green", color=(0.1, 0.55, 0.25), metallic=0.6, roughness=0.3)
# loose paper sheets
desk_papers = [box(0.21, 0.297, 0.002) | rot(0, 0, 25 * rand(i, 3) * 4 - 40) | move(2.35 + 0.2 * rand(i, 1), -2.0 + 0.1 * rand(i, 2) - 0.05, 0.751 + 0.003 * i) for i in range(5)]
  | mat("desk_paper", color=(0.93, 0.92, 0.88), roughness=0.9)
# desk lamp
desk_lamp_base = cyl(0.07, 0.02, z0=0.75, at=(2.8, -2.35, 0.75))
  | mat("desk_lamp", color=(0.1, 0.35, 0.3), roughness=0.4)
desk_lamp_arm = tube([(2.8, -2.35, 0.76), (2.78, -2.3, 1.0), (2.7, -2.25, 1.1)], r=0.01)
  | mat("desk_lamp", color=(0.1, 0.35, 0.3), roughness=0.4)
desk_lamp_head = cone(0.07, 0.03, 0.1, rot=(70, 0, 15), at=(2.66, -2.22, 1.1))
  | mat("desk_lamp", color=(0.1, 0.35, 0.3), roughness=0.4)
desk_lamp_bulb = sphere(0.018, segs=12, rings=8) | move(2.653, -2.193, 1.09)
  | mat("desk_bulb", color=(1.0, 0.92, 0.65), emissive=(1.0, 0.8, 0.45), emissive_strength=4.0)
# mug
desk_mug = cyl(0.04, 0.09, z0=0) | shell(0.006, open_top=true) | add(arc_tube(center=(0.04, 0, 0.045), rx=0.025, rz=0.03, start=-85, end=85, r=0.007)) | move(2.58, -2.28, 0.749)
  | mat("desk_mug", color=(0.9, 0.85, 0.2), roughness=0.4)
# floppy disks and CDs
desk_floppies = [box(0.09, 0.09, 0.003) | rot(0, 0, 30 * rand(i, 5) - 12) | move(1.5 + 0.01 * rand(i, 6), -2.2, 0.751 + 0.0045 * i) for i in range(7)]
  | mat("desk_floppy", color=(0.12, 0.12, 0.16), roughness=0.5)
desk_cds = [cyl(0.06, 0.0012) | move(0.012 * rand(i, 8), 0.01 * rand(i, 9), 0.0016 * i) for i in range(5)] | rot(0, 0, 0) | move(1.78, -2.4, 0.749)
  | mat("desk_cd", color=(0.75, 0.78, 0.85), metallic=0.7, roughness=0.2)
