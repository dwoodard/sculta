# music: guitar leaning on a combo amp, basketball, trophy, shoebox, cable (prefix music_). Zone x 1.7..2.9, y 0.5..1.7.
# Objects are built at the origin, rotated, then moved into place.

# ---- electric guitar (upright along z, front faces -y, lean tilts the top toward +y)
def music_G(m) = m | rot(0, 0, 180) | rot(15, 0, 0) | rot(0, 0, -8) | move(2.5, 1.235, 0.007)

music_guitar_body = music_G(union([cyl(0.15, 0.045, axis=y, at=(0, 0, 0.15)), cyl(0.11, 0.045, axis=y, at=(0, 0, 0.34)), box(0.22, 0.045, 0.2, at=(0, 0, 0.25)), cyl(0.05, 0.045, axis=y, at=(0.085, 0, 0.42))]) | mat("music_guitar_red", color=(0.62, 0.09, 0.08), metallic=0.2, roughness=0.3))
music_guitar_neck = music_G(box(0.04, 0.03, 0.55, at=(0, 0, 0.6)) | mat("music_maple", color=(0.78, 0.6, 0.35), roughness=0.5))
music_guitar_fretboard = music_G(box(0.045, 0.006, 0.48, at=(0, -0.017, 0.64)) | mat("music_rosewood", color=(0.2, 0.1, 0.07), roughness=0.6))
music_guitar_head = music_G(box(0.07, 0.02, 0.16, at=(0, 0, 0.95)) | mat("music_guitar_head_red", color=(0.62, 0.09, 0.08), metallic=0.2, roughness=0.3))
music_guitar_pickups = music_G(union([box(0.075, 0.012, 0.022, at=(0, -0.0265, 0.335)), box(0.075, 0.012, 0.022, at=(0, -0.0265, 0.225))]) | mat("music_pickup", color=(0.08, 0.08, 0.08), roughness=0.4))
music_guitar_bridge = music_G(box(0.095, 0.012, 0.018, at=(0, -0.027, 0.12)) | mat("music_chrome", color=(0.75, 0.76, 0.8), metallic=0.9, roughness=0.25))
music_guitar_knobs = music_G(union([cyl(0.014, 0.022, axis=y, at=(0.075, -0.031, 0.07)), cyl(0.014, 0.022, axis=y, at=(0.04, -0.031, 0.035))]) | mat("music_knob", color=(0.06, 0.06, 0.06), roughness=0.5))
music_guitar_pegs = music_G(union([cyl(0.006, 0.02, axis=x, at=((floor(k / 3) * 2 - 1) * 0.042, 0, 0.9 + 0.05 * (k % 3))) for k in range(6)]) | mat("music_chrome", color=(0.75, 0.76, 0.8), metallic=0.9, roughness=0.25))
music_guitar_strings = music_G(union([tube([((i - 2.5) * 0.0145, -0.031, 0.12), ((i - 2.5) * 0.0075, -0.026, 0.88), ((i - 2.5) * 0.008, -0.016, 0.97)], r=0.0018) for i in range(6)]) | mat("music_string", color=(0.82, 0.82, 0.85), metallic=0.95, roughness=0.2))

# ---- combo amp, slightly crooked
def music_A(m) = m | rot(0, 0, 186) | move(2.55, 0.95, 0)

music_amp_body = music_A(box(0.5, 0.24, 0.42, z0=0) | mat("music_tolex", color=(0.1, 0.1, 0.11), roughness=0.85))
music_amp_grill = music_A(box(0.42, 0.02, 0.27, at=(0, -0.115, 0.19)) | mat("music_grill", color=(0.72, 0.62, 0.4), roughness=0.9))
music_amp_panel = music_A(box(0.46, 0.012, 0.07, at=(0, -0.121, 0.375)) | mat("music_panel", color=(0.7, 0.7, 0.72), metallic=0.6, roughness=0.35))
music_amp_knobs = music_A(union([cyl(0.014, 0.022, axis=y, at=(-0.12 + 0.06 * i, -0.134, 0.375)) for i in range(5)]) | mat("music_knob", color=(0.06, 0.06, 0.06), roughness=0.5))
music_amp_jack = music_A(cyl(0.01, 0.016, axis=y, at=(-0.19, -0.133, 0.375)) | mat("music_chrome", color=(0.75, 0.76, 0.8), metallic=0.9, roughness=0.25))
music_amp_led = music_A(sphere(0.007, segs=12, at=(0.19, -0.13, 0.375)) | mat("music_led", color=(0.9, 0.1, 0.05), emissive=(1.0, 0.1, 0.05), emissive_strength=2.0))
music_amp_logo = music_A(box(0.08, 0.006, 0.02, at=(0.14, -0.122, 0.03)) | mat("music_logo", color=(0.85, 0.7, 0.3), metallic=0.8, roughness=0.3))
music_amp_handle = music_A(tube([(-0.1, 0, 0.41), (-0.1, 0, 0.47), (0.1, 0, 0.47), (0.1, 0, 0.41)], r=0.01) | mat("music_handle", color=(0.05, 0.05, 0.05), roughness=0.7))

# ---- guitar cable from the amp jack, snaking over the floor
music_cable = tube([(2.72, 1.08, 0.36), (2.73, 1.12, 0.2), (2.72, 1.19, 0.05), (2.64, 1.27, 0.007), (2.52, 1.34, 0.007), (2.42, 1.42, 0.007), (2.5, 1.5, 0.007), (2.62, 1.54, 0.007), (2.72, 1.48, 0.007), (2.8, 1.52, 0.007), (2.78, 1.6, 0.007)], r=0.006) | mat("music_cable", color=(0.07, 0.07, 0.08), roughness=0.6)
music_plug = cyl(0.009, 0.04, axis=x, at=(0, 0, 0)) | mat("music_chrome", color=(0.75, 0.76, 0.8), metallic=0.9, roughness=0.25) | rot(0, 0, 100) | move(2.78, 1.62, 0.009)

# ---- basketball
music_ball = sphere(0.12, segs=32) | mat("music_ball_orange", color=(0.85, 0.4, 0.1), roughness=0.8) | move(2.0, 0.75, 0.12)
music_ball_seams = union([torus(0.121, 0.004), torus(0.121, 0.004) | rot(90, 0, 0), torus(0.121, 0.004) | rot(0, 90, 0)]) | mat("music_ball_seam", color=(0.1, 0.06, 0.04), roughness=0.8) | rot(25, 10, 40) | move(2.0, 0.75, 0.12)

# ---- trophy
music_trophy_gold = union([revolve([(0, 0.03), (0.03, 0.03), (0.03, 0.042), (0.012, 0.05), (0.008, 0.1), (0.025, 0.115), (0.04, 0.17), (0.04, 0.18), (0, 0.18)]), tube([(0.038, 0, 0.165), (0.065, 0, 0.15), (0.065, 0, 0.125), (0.03, 0, 0.115)], r=0.004), tube([(-0.038, 0, 0.165), (-0.065, 0, 0.15), (-0.065, 0, 0.125), (-0.03, 0, 0.115)], r=0.004)]) | mat("music_gold", color=(0.9, 0.72, 0.2), metallic=0.9, roughness=0.3) | rot(0, 0, 35) | move(2.1, 1.1, 0)
music_trophy_base = box(0.09, 0.09, 0.032, z0=0) | mat("music_trophy_base", color=(0.12, 0.09, 0.07), roughness=0.5) | rot(0, 0, 35) | move(2.1, 1.1, 0)

# ---- shoebox with lid half off
music_shoebox = box(0.32, 0.2, 0.12, z0=0) | shell(0.008, open_top=true) | mat("music_shoebox", color=(0.75, 0.2, 0.18), roughness=0.85) | rot(0, 0, -10) | move(1.93, 1.4, 0)
music_shoebox_lid = box(0.33, 0.21, 0.02) | mat("music_shoebox_lid", color=(0.8, 0.25, 0.2), roughness=0.85) | rot(0, 6, 0) | move(0.14, 0.02, 0.132) | rot(0, 0, 8) | move(1.93, 1.4, 0)
