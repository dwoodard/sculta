# ceiling: slab, crown molding, glow stickers, smoke detector, stain, vent (prefix ceiling_). Underside is z 3.0.
ceiling = box(6.2, 5.2, 0.1, at=(0, 0, 3.05)) | mat("ceiling_plaster", color=(0.88, 0.85, 0.77), roughness=0.95)

# ---- crown molding: stepped cove profile (depth, height) extruded along each wall, mitered by a plan trapezoid
def ceiling_prof(L) = extrude2d([(0, 2.9), (0.02, 2.9), (0.02, 2.915), (0.055, 2.94), (0.08, 2.965), (0.08, 3.0), (0, 3.0)], -L / 2, L / 2)
def ceiling_trap(a, b, c, d) = extrude2d([a, b, c, d], 2.85, 3.05)
ceiling_crown_back = ceiling_prof(6.2) | rot(90, 0, 90) | move(0, -2.5, 0) | intersect(ceiling_trap((-3.1, -2.6), (3.1, -2.6), (2.92, -2.42), (-2.92, -2.42))) | mat("ceiling_crown_mat", color=(0.91, 0.89, 0.82), roughness=0.6)
ceiling_crown_front = ceiling_prof(6.2) | rot(90, 0, 90) | rot(0, 0, 180) | move(0, 2.5, 0) | intersect(ceiling_trap((-3.1, 2.6), (3.1, 2.6), (2.92, 2.42), (-2.92, 2.42))) | mat("ceiling_crown_mat", color=(0.91, 0.89, 0.82), roughness=0.6)
ceiling_crown_left = ceiling_prof(5.2) | rot(90, 0, 90) | rot(0, 0, -90) | move(-3.0, 0, 0) | intersect(ceiling_trap((-3.1, -2.6), (-3.1, 2.6), (-2.92, 2.42), (-2.92, -2.42))) | mat("ceiling_crown_mat", color=(0.91, 0.89, 0.82), roughness=0.6)
ceiling_crown_right = ceiling_prof(5.2) | rot(90, 0, 90) | rot(0, 0, 90) | move(3.0, 0, 0) | intersect(ceiling_trap((3.1, -2.6), (3.1, 2.6), (2.92, 2.42), (2.92, -2.42))) | mat("ceiling_crown_mat", color=(0.91, 0.89, 0.82), roughness=0.6)

# ---- glow stickers (0.005 under the slab)
def ceiling_star(r, a, x, y) = extrude2d([(r * (1 - 0.6 * (i % 2)) * cos(pi * i / 5 + pi / 2), r * (1 - 0.6 * (i % 2)) * sin(pi * i / 5 + pi / 2)) for i in range(10)], 2.994, 2.999) | rot(0, 0, a) | move(x, y, 0)
ceiling_stars = [ceiling_star(0.022 + 0.05 * rand(i, 3), 72 * rand(i, 4), -2.84 + 0.225 * (i % 8) + 0.08 * rand(i, 1), -2.3 + 0.6 * floor(i / 8) + 0.3 * rand(i, 2)) for i in range(32)] | mat("ceiling_glow", color=(0.75, 0.95, 0.35), emissive=(0.65, 0.95, 0.3), emissive_strength=0.6, roughness=0.5)
ceiling_stars_far = [ceiling_star(0.02 + 0.04 * rand(i, 8), 72 * rand(i, 9), -0.6 + 3.2 * rand(i, 6), -2.3 + 1.6 * rand(i, 7)) for i in range(8)] | mat("ceiling_glow", color=(0.75, 0.95, 0.35), emissive=(0.65, 0.95, 0.3), emissive_strength=0.6, roughness=0.5)
ceiling_stars_dipper = [ceiling_star(0.03 + 0.012 * (i % 3), 20 * i, -2.3 + 0.12 * i * (1 + 0.1 * (i % 2)), -1.5 + 0.1 * (i % 4) * (1 - 0.5 * (i % 2)) + 0.03 * i) for i in range(7)] | mat("ceiling_glow", color=(0.75, 0.95, 0.35), emissive=(0.65, 0.95, 0.3), emissive_strength=0.6, roughness=0.5)

_ring = torus(0.2, 0.012, segs=40, rings=8) | scale(1, 1, 0.3) | rot(0, 0, 25)
_disc = sphere(0.11, segs=24, rings=12) | scale(1, 1, 0.1)
_planet = [_disc, _ring] | move(-1.9, -0.55, 2.993)
_small = sphere(0.05, segs=16, rings=8) | scale(1, 1, 0.12) | move(-1.25, -2.0, 2.994)
_tiny = sphere(0.03, segs=12, rings=6) | scale(1, 1, 0.15) | move(-2.7, -0.4, 2.995)
_moon = cyl(0.09, 0.008, segs=32) | cut(cyl(0.075, 0.03, segs=32, at=(0.04, 0.0, 0))) | rot(0, 0, 30) | move(-2.4, -2.0, 2.995)
ceiling_planets = union([_planet, _small, _tiny, _moon]) | mat("ceiling_glow", color=(0.75, 0.95, 0.35), emissive=(0.65, 0.95, 0.3), emissive_strength=0.6, roughness=0.5)

# ---- smoke detector, LED, stain, vent, tape, poster tab
ceiling_smoke_detector = union([cyl(0.075, 0.012, z0=2.988, segs=32), cyl(0.06, 0.03, z0=2.97, segs=32) | add(sphere(0.045, segs=24, rings=12) | scale(1, 1, 0.5) | move(0, 0, 2.97))]) | move(1.9, -1.4, 0) | mat("ceiling_smoke_white", color=(0.93, 0.92, 0.88), roughness=0.5)
ceiling_smoke_led = sphere(0.008, segs=8, rings=6) | move(1.93, -1.4, 2.965) | mat("ceiling_led", color=(0.9, 0.1, 0.1), emissive=(1.0, 0.1, 0.1), emissive_strength=2.0)
ceiling_stain = extrude2d([(0.3 * (1 + 0.22 * sin(pi * i / 2 + 0.35) + 0.1 * cos(pi * i / 3)) * cos(pi * i / 6), 0.22 * (1 + 0.22 * sin(pi * i / 2 + 0.35) + 0.1 * cos(pi * i / 3)) * sin(pi * i / 6)) for i in range(12)], 2.996, 3.0) | rot(0, 0, 20) | move(2.2, 1.0, 0) | mat("ceiling_stain_mat", color=(0.72, 0.6, 0.38), roughness=1.0)
ceiling_vent = box(0.4, 0.22, 0.025, at=(0, 0, 2.9875)) | cut(box(0.32, 0.012, 0.04, at=(0, 0, 2.975)), at=[(0, -0.075 + 0.03 * i, 2.975) for i in range(6)]) | rot(0, 0, 8) | move(-0.2, -1.8, 0) | mat("ceiling_vent_mat", color=(0.85, 0.84, 0.8), roughness=0.5)
ceiling_tape = [box(0.05, 0.02, 0.004, at=(0, 0, 2.998)) | rot(0, 0, 60 * i + 15) | move(-2.4 + 0.5 * i, -2.0 + 0.3 * (i % 2) - 0.3 * floor(i / 2), 0) for i in range(4)] | mat("ceiling_tape_mat", color=(0.94, 0.9, 0.7), roughness=0.4)
ceiling_poster_tab = box(0.14, 0.08, 0.004, at=(0, 0, 2.998)) | rot(0, 0, 38) | move(-2.85, -2.35, 0) | mat("ceiling_tab_mat", color=(0.85, 0.3, 0.55), roughness=0.8)
