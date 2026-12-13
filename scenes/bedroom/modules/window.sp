# window: painted frame, sill, header, lock, rod, curtains and roller blind on the left wall (prefix window_).
# Opening y -0.3..1.3, z 1.1..2.3, wall x -3.1..-3.0, glass at x -3.05 (room.sp). Curtains + rod stay inside y -0.65..1.47, x -3.0..-2.88.
# Animation contract: window_curtain_l* / window_curtain_r* sway (by name), window_blind* static, everything else static.

# ---- sash: outer rail ring, center mullion (y 0.5) and meeting rail (z 1.7) -> 2 x 2 lights
window_sash = union([
    box(0.06, 1.62, 1.22, at=(-3.05, 0.5, 1.7)) | cut(box(0.2, 1.5, 1.1, at=(-3.05, 0.5, 1.7))),
    box(0.06, 0.045, 1.12, at=(-3.05, 0.5, 1.7)),
    box(0.06, 1.52, 0.045, at=(-3.05, 0.5, 1.7))
  ]) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)

# ---- muntins: thin bars, a cross in each of the four lights (light centers y 0.12 / 0.88, z 1.43 / 1.99)
window_muntin_v0 = box(0.04, 0.012, 0.52, at=(-3.05, 0.12, 1.43)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_v1 = box(0.04, 0.012, 0.52, at=(-3.05, 0.88, 1.43)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_v2 = box(0.04, 0.012, 0.52, at=(-3.05, 0.12, 1.99)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_v3 = box(0.04, 0.012, 0.52, at=(-3.05, 0.88, 1.99)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_h0 = box(0.04, 0.70, 0.012, at=(-3.05, 0.12, 1.43)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_h1 = box(0.04, 0.70, 0.012, at=(-3.05, 0.88, 1.43)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_h2 = box(0.04, 0.70, 0.012, at=(-3.05, 0.12, 1.99)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)
window_muntin_h3 = box(0.04, 0.70, 0.012, at=(-3.05, 0.88, 1.99)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)

# ---- casing on the room face: two side jambs, apron under the sill
window_casing = union([
    box(0.035, 0.08, 1.3, at=(-2.9825, -0.34, 1.7)),
    box(0.035, 0.08, 1.3, at=(-2.9825, 1.34, 1.7)),
    box(0.035, 1.76, 0.07, at=(-2.9825, 0.5, 1.045))
  ]) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)

# ---- header: top trim with a small drip cap
window_header = union([
    box(0.045, 1.9, 0.07, at=(-2.9775, 0.5, 2.335)),
    box(0.06, 1.9, 0.02, at=(-2.97, 0.5, 2.38))
  ]) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)

# ---- sill: sticks out to x -2.92, 0.03 thick, y -0.4..1.4
window_sill = box(0.1, 1.8, 0.03, at=(-2.97, 0.5, 1.115)) | mat("window_paint", color=(0.93, 0.92, 0.87), roughness=0.55)

# ---- sash lock on the meeting rail (left light) and latch on the right stile
window_lock = union([
    box(0.016, 0.1, 0.04, at=(-3.012, 0.2, 1.7)),
    cyl(0.014, 0.02, axis=x, at=(-3.006, 0.2, 1.7)),
    box(0.012, 0.07, 0.014, at=(-3.002, 0.23, 1.7))
  ]) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)
window_latch = union([
    box(0.012, 0.04, 0.07, at=(-3.014, 1.235, 1.78)),
    box(0.03, 0.02, 0.014, at=(-3.002, 1.235, 1.808))
  ]) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)

# ---- curtain rod, brackets, finials (rod axis along y at x -2.93, z 2.42)
window_rod = cyl(0.014, 2.0, axis=y, at=(-2.93, 0.42, 2.42)) | mat("window_wood", color=(0.45, 0.28, 0.14), roughness=0.6)
window_bracket_a = union([box(0.075, 0.02, 0.02, at=(-2.965, -0.5, 2.42)), box(0.012, 0.04, 0.05, at=(-2.995, -0.5, 2.42))]) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)
window_bracket_b = union([box(0.075, 0.02, 0.02, at=(-2.965, 1.38, 2.42)), box(0.012, 0.04, 0.05, at=(-2.995, 1.38, 2.42))]) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)
window_finial_a = union([sphere(0.03, segs=20, rings=12, at=(-2.93, -0.60, 2.42)), cyl(0.019, 0.03, axis=y, at=(-2.93, -0.575, 2.42))]) | mat("window_wood", color=(0.45, 0.28, 0.14), roughness=0.6)
window_finial_b = union([sphere(0.03, segs=20, rings=12, at=(-2.93, 1.43, 2.42)), cyl(0.019, 0.03, axis=y, at=(-2.93, 1.405, 2.42))]) | mat("window_wood", color=(0.45, 0.28, 0.14), roughness=0.6)

# ---- roller blind, rolled at the top inside the opening, static
window_blind_roll = cyl(0.035, 1.5, axis=y, at=(-3.0, 0.5, 2.2)) | mat("window_blind_cream", color=(0.9, 0.86, 0.7), roughness=0.9)
window_blind_flap = box(0.008, 1.48, 0.1, at=(-2.965, 0.5, 2.145)) | mat("window_blind_cream", color=(0.9, 0.86, 0.7), roughness=0.9)
window_blind_hem = box(0.02, 1.48, 0.016, at=(-2.968, 0.5, 2.088)) | mat("window_blind_hem", color=(0.55, 0.42, 0.28), roughness=0.6)
window_blind_cap_a = cyl(0.012, 0.03, axis=y, at=(-3.0, -0.27, 2.2)) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)
window_blind_cap_b = cyl(0.012, 0.03, axis=y, at=(-3.0, 1.27, 2.2)) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)
window_blind_ring = torus(0.014, 0.004, segs=16, rings=8) | rot(0, 90, 0) | move(-2.955, 0.5, 2.06) | mat("window_brass", color=(0.78, 0.62, 0.28), metallic=0.85, roughness=0.3)

# ---- curtain folds: thin tapered loft panels. Wide at the rod, pinched at the tie-back (z 1.66), flaring to the hem (z 1.15).
def window_rc(xc, yc, w) = [(xc - 0.008, yc - w / 2), (xc + 0.008, yc - w / 2), (xc + 0.008, yc + w / 2), (xc - 0.008, yc + w / 2)]
def window_fold(s, yt, yk, yb, jit) = loft([
    (2.40, window_rc(-2.93 + 0.010 * s, yt, 0.105)),
    (2.20, window_rc(-2.93 + 0.016 * s, yt + (yk - yt) * 0.27, 0.088)),
    (1.95, window_rc(-2.93 + 0.022 * s, yt + (yk - yt) * 0.6, 0.064)),
    (1.66, window_rc(-2.93 + 0.028 * s, yk, 0.034)),
    (1.45, window_rc(-2.93 + 0.026 * s, yk + (yb - yk) * 0.45, 0.05)),
    (1.15 + jit, window_rc(-2.93 + 0.030 * s, yb, 0.068))
  ], segs=8)

# tie-backs (static is fine, they are separate from the swaying folds)
window_tieback_l = box(0.09, 0.2, 0.03, at=(-2.94, -0.4, 1.66)) | mat("window_tie", color=(0.55, 0.42, 0.28), roughness=0.8)
window_tieback_r = box(0.09, 0.2, 0.03, at=(-2.94, 1.25, 1.66)) | mat("window_tie", color=(0.55, 0.42, 0.28), roughness=0.8)
window_tassel_l = union([cyl(0.006, 0.05, at=(-2.905, -0.3, 1.6)), sphere(0.012, segs=12, rings=8, at=(-2.905, -0.3, 1.565))]) | mat("window_tie", color=(0.55, 0.42, 0.28), roughness=0.8)
window_tassel_r = union([cyl(0.006, 0.05, at=(-2.905, 1.15, 1.6)), sphere(0.012, segs=12, rings=8, at=(-2.905, 1.15, 1.565))]) | mat("window_tie", color=(0.55, 0.42, 0.28), roughness=0.8)

# ---- left curtain (rose / cream stripes, tied back at the window's -y edge)
window_curtain_l0 = window_fold(-1, -0.531, -0.488, -0.593, 0.00) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_l1 = window_fold(1, -0.434, -0.463, -0.538, 0.03) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
window_curtain_l2 = window_fold(-1, -0.336, -0.438, -0.483, 0.01) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_l3 = window_fold(1, -0.239, -0.413, -0.428, 0.04) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
window_curtain_l4 = window_fold(-1, -0.141, -0.388, -0.373, 0.02) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_l5 = window_fold(1, -0.044, -0.363, -0.318, 0.00) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
window_curtain_l6 = window_fold(-1, 0.054, -0.338, -0.263, 0.03) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_l7 = window_fold(1, 0.151, -0.313, -0.208, 0.01) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)

# ---- right curtain (same fabric, tied back at the +y edge)
window_curtain_r0 = window_fold(-1, 0.726, 1.163, 1.008, 0.02) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_r1 = window_fold(1, 0.819, 1.188, 1.063, 0.00) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
window_curtain_r2 = window_fold(-1, 0.911, 1.213, 1.118, 0.04) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_r3 = window_fold(1, 1.004, 1.238, 1.173, 0.01) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
window_curtain_r4 = window_fold(-1, 1.096, 1.263, 1.228, 0.03) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_r5 = window_fold(1, 1.189, 1.288, 1.283, 0.02) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
window_curtain_r6 = window_fold(-1, 1.281, 1.313, 1.338, 0.00) | mat("window_fabric_rose", color=(0.78, 0.38, 0.48), roughness=0.95)
window_curtain_r7 = window_fold(1, 1.374, 1.338, 1.393, 0.03) | mat("window_fabric_cream", color=(0.93, 0.88, 0.72), roughness=0.95)
