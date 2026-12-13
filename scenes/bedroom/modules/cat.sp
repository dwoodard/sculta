# Sleeping cat on the bed comforter. Prefix cat_. Built at the origin (bottom z=0), then placed.
# Local frame: body long axis x, head tucked at front (+x,+y) facing +y (toward the open side of the room).

def cat_om(m) = m | mat("cat_orange", color=(0.93, 0.56, 0.2), roughness=0.95)
def cat_dm(m) = m | mat("cat_dark", color=(0.74, 0.34, 0.1), roughness=0.95)
def cat_wm(m) = m | mat("cat_white", color=(0.98, 0.95, 0.9), roughness=0.95)
def cat_pm(m) = m | mat("cat_pink", color=(0.96, 0.56, 0.62), roughness=0.8)
def cat_km(m) = m | mat("cat_line", color=(0.22, 0.1, 0.07), roughness=0.7)

def cat_w(m) = m | rot(0, 0, -8) | move(-2.42, -1.2, 0.552)
def cat_hd(m) = m | rot(0, 4, -20) | move(0.1, 0.11, 0.078)
def cat_h(m) = cat_w(cat_hd(m))
def cat_b(r, sx, sy, sz, x, y, z) = sphere(r, segs=20, rings=12) | scale(sx, sy, sz) | move(x, y, z)

# point on the head ellipsoid (radii 0.0784, 0.07, 0.0644): az from +y toward +x, el up, k = radial scale
def cat_ep(az, el, k) = (0.0784 * k * cos(el * pi / 180) * sin(az * pi / 180), 0.07 * k * cos(el * pi / 180) * cos(az * pi / 180), 0.0644 * k * sin(el * pi / 180))
def cat_arc(a1, e1, a2, e2, r) = tube([cat_ep(a1 + (a2 - a1) * i / 5, e1 + (e2 - e1) * i / 5, 1.0) for i in range(6)], r=r)

# ---- body
cat_body = cat_om(cat_w(union([
    cat_b(0.1, 1.7, 1.25, 0.88, 0, 0, 0.082),
    cat_b(0.1, 1.0, 1.0, 0.85, -0.09, -0.03, 0.08)
  ])))
cat_body_chest = cat_wm(cat_w(cat_b(0.05, 1.0, 1.0, 0.8, 0.1, 0.075, 0.05)))
cat_body_belly = cat_wm(cat_w(cat_b(0.07, 1.4, 1.0, 0.5, 0.0, 0.07, 0.035)))

def cat_s(x) = sqrt(max(0.0001, 1 - (x / 0.17) * (x / 0.17)))
def cat_bp(x, a) = (x, 0.125 * cat_s(x) * sin(a * pi / 180), 0.082 + 0.088 * cat_s(x) * cos(a * pi / 180))
def cat_stripe(x0, lean) = cat_dm(cat_w(tube([cat_bp(x0 + lean * sin((i - 4) * 12 * pi / 180), (i - 4) * 12 - 8) for i in range(9)], r=0.0085)))

cat_stripe_00 = cat_stripe(-0.13, 0.02)
cat_stripe_01 = cat_stripe(-0.1, 0.025)
cat_stripe_02 = cat_stripe(-0.07, 0.025)
cat_stripe_03 = cat_stripe(-0.04, 0.02)
cat_stripe_04 = cat_stripe(-0.01, 0.02)
cat_stripe_05 = cat_stripe(0.02, 0.02)
cat_stripe_06 = cat_stripe(0.05, 0.015)
cat_stripe_07 = cat_stripe(0.08, 0.01)
cat_stripe_spine = cat_dm(cat_w(tube([(-0.14 + 0.025 * i, 0.0, 0.082 + 0.088 * cat_s(-0.14 + 0.025 * i) + 0.001) for i in range(11)], r=0.0065)))

# comforter pushed up around the cat's weight (static)
def cat_gm(m) = m | mat("cat_comforter", color=(0.1, 0.3, 0.2), roughness=1.0)
cat_dent = cat_gm(cat_w(torus(0.2, 0.024, segs=36, rings=10) | scale(1.15, 0.88, 0.55) | move(0, 0, -0.012)))

# ---- paws
cat_paw_l = cat_wm(cat_w(cat_b(0.026, 1.3, 1.0, 0.8, 0.17, 0.165, 0.022)))
cat_paw_r = cat_wm(cat_w(cat_b(0.026, 1.3, 1.0, 0.8, 0.08, 0.2, 0.022)))
cat_paw_hind = cat_wm(cat_w(cat_b(0.028, 1.4, 1.0, 0.8, -0.13, 0.1, 0.024)))
cat_pad_l = cat_pm(cat_w(cat_b(0.009, 1.0, 1.0, 0.7, 0.19, 0.18, 0.026)))
cat_pad_r = cat_pm(cat_w(cat_b(0.009, 1.0, 1.0, 0.7, 0.1, 0.215, 0.026)))

# ---- head (built facing +y, then tilted and placed by cat_h)
cat_head = cat_om(cat_h(cat_b(0.07, 1.12, 1.0, 0.92, 0, 0, 0)))
cat_head_muzzle = cat_wm(cat_h(cat_b(0.03, 1.2, 0.9, 0.8, 0, 0.05, -0.025)))
cat_head_cheek_l = cat_wm(cat_h(cat_b(0.026, 1.0, 1.0, 0.85, -0.03, 0.048, -0.03)))
cat_head_cheek_r = cat_wm(cat_h(cat_b(0.026, 1.0, 1.0, 0.85, 0.03, 0.048, -0.03)))
cat_head_nose = cat_pm(cat_h(cat_b(0.009, 1.3, 0.8, 0.9, 0, 0.0745, -0.0135)))
cat_head_blush_l = cat_pm(cat_h(cat_b(0.011, 1.0, 0.4, 0.8, -0.05, 0.047, -0.01)))
cat_head_blush_r = cat_pm(cat_h(cat_b(0.011, 1.0, 0.4, 0.8, 0.05, 0.047, -0.01)))

def cat_my(x, z) = 0.05 + 0.027 * sqrt(max(0.0001, 1 - (x / 0.036) * (x / 0.036) - ((z + 0.025) / 0.024) * ((z + 0.025) / 0.024))) + 0.0015
def cat_mouth(s) = tube([(s * 0.026 * i / 4, cat_my(s * 0.026 * i / 4, -0.04 + 0.012 * (i / 4) * (i / 4)), -0.04 + 0.012 * (i / 4) * (i / 4)) for i in range(5)], r=0.0015)
cat_head_mouth_l = cat_km(cat_h(cat_mouth(-1)))
cat_head_mouth_r = cat_km(cat_h(cat_mouth(1)))
cat_head_mouth_c = cat_km(cat_h(tube([(0, cat_my(0, -0.022), -0.022), (0, cat_my(0, -0.04), -0.04)], r=0.0015)))

# closed eyes: downward curve, relaxed
def cat_eye(s) = tube([cat_ep(s * 27 + (i - 3) * 3.4, 7 - 7 * (1 - ((i - 3) / 3) * ((i - 3) / 3)), 1.0) for i in range(7)], r=0.0022)
cat_head_eye_l = cat_km(cat_h(cat_eye(-1)))
cat_head_eye_r = cat_km(cat_h(cat_eye(1)))

# forehead M and extra tabby stripes
cat_head_m = cat_dm(cat_h(tube([cat_ep(-24, 42, 1.0), cat_ep(-12, 62, 1.0), cat_ep(0, 45, 1.0), cat_ep(12, 62, 1.0), cat_ep(24, 42, 1.0)], r=0.0035)))
cat_head_fs_c = cat_dm(cat_h(cat_arc(0, 66, 0, 82, 0.0035)))
cat_head_fs_l = cat_dm(cat_h(cat_arc(-14, 68, -18, 82, 0.0032)))
cat_head_fs_r = cat_dm(cat_h(cat_arc(14, 68, 18, 82, 0.0032)))
cat_head_cs_l1 = cat_dm(cat_h(cat_arc(-68, 18, -84, 22, 0.003)))
cat_head_cs_l2 = cat_dm(cat_h(cat_arc(-70, 6, -88, 8, 0.003)))
cat_head_cs_l3 = cat_dm(cat_h(cat_arc(-68, -6, -84, -8, 0.003)))
cat_head_cs_r1 = cat_dm(cat_h(cat_arc(68, 18, 84, 22, 0.003)))
cat_head_cs_r2 = cat_dm(cat_h(cat_arc(70, 6, 88, 8, 0.003)))
cat_head_cs_r3 = cat_dm(cat_h(cat_arc(68, -6, 84, -8, 0.003)))

# whisker dots and whiskers
cat_head_dot_l = cat_km(cat_h(union([cat_b(0.0035, 1, 1, 1, -0.017 - 0.008 * (i % 2), cat_my(-0.017 - 0.008 * (i % 2), -0.026 - 0.008 * floor(i / 2)), -0.026 - 0.008 * floor(i / 2)) for i in range(4)])))
cat_head_dot_r = cat_km(cat_h(union([cat_b(0.0035, 1, 1, 1, 0.017 + 0.008 * (i % 2), cat_my(0.017 + 0.008 * (i % 2), -0.026 - 0.008 * floor(i / 2)), -0.026 - 0.008 * floor(i / 2)) for i in range(4)])))
cat_head_whisker_l1 = cat_wm(cat_h(tube([(-0.03, 0.074, -0.026), (-0.065, 0.085, -0.016), (-0.1, 0.082, -0.016)], r=0.0013)))
cat_head_whisker_l2 = cat_wm(cat_h(tube([(-0.03, 0.073, -0.032), (-0.065, 0.08, -0.034), (-0.098, 0.075, -0.042)], r=0.0013)))
cat_head_whisker_r1 = cat_wm(cat_h(tube([(0.03, 0.074, -0.026), (0.065, 0.085, -0.016), (0.1, 0.082, -0.016)], r=0.0013)))
cat_head_whisker_r2 = cat_wm(cat_h(tube([(0.03, 0.073, -0.032), (0.065, 0.08, -0.034), (0.098, 0.075, -0.042)], r=0.0013)))

# ---- ears: base marker at the ear base, ear tilts outward and back
def cat_ear(s, h) = cone(0.03, 0.004, h) | align_z0(0) | scale(1, 0.45, 1) | rot(8, s * 22, 0) | move(s * 0.047, -0.004, 0.04)
def cat_ear_in(s, h) = cone(0.019, 0.003, h) | align_z0(0.003) | scale(1, 0.3, 1) | rot(8, s * 22, 0) | move(s * 0.047, 0.002, 0.04)
cat_ear_l = cat_om(cat_h(cat_ear(-1, 0.055)))
cat_ear_r = cat_om(cat_h(cat_ear(1, 0.055)))
cat_ear_l_inner = cat_pm(cat_h(cat_ear_in(-1, 0.042)))
cat_ear_r_inner = cat_pm(cat_h(cat_ear_in(1, 0.042)))
cat_earbase_l = cat_om(cat_h(sphere(0.006, segs=8, rings=6) | move(-0.047, -0.004, 0.042)))
cat_earbase_r = cat_om(cat_h(sphere(0.006, segs=8, rings=6) | move(0.047, -0.004, 0.042)))
cat_neck = cat_om(cat_w(sphere(0.007, segs=8, rings=6) | move(0.07, 0.05, 0.06)))

# ---- tail: 12 tapered segments around the -y side, alternating bands
def cat_ta(i) = (178 - 7.5 * i) * pi / 180
def cat_tr(i) = 0.026 - 0.0011 * i
def cat_tx(i) = (0.2 - 0.04 * max(0, 1 - i / 2)) * cos(cat_ta(i))
def cat_ty(i) = (0.165 - 0.035 * max(0, 1 - i / 2) - 0.002 * i) * sin(cat_ta(i))
def cat_tseg(i) = cat_w(tube([(cat_tx(i), cat_ty(i), cat_tr(i) + 0.002), (cat_tx(i + 1), cat_ty(i + 1), cat_tr(i + 1) + 0.002)], r=cat_tr(i)) | add(sphere(cat_tr(i + 1), segs=14, rings=8) | move(cat_tx(i + 1), cat_ty(i + 1), cat_tr(i + 1) + 0.002)))
cat_tail_00 = cat_om(cat_tseg(0))
cat_tail_01 = cat_dm(cat_tseg(1))
cat_tail_02 = cat_om(cat_tseg(2))
cat_tail_03 = cat_dm(cat_tseg(3))
cat_tail_04 = cat_om(cat_tseg(4))
cat_tail_05 = cat_dm(cat_tseg(5))
cat_tail_06 = cat_om(cat_tseg(6))
cat_tail_07 = cat_dm(cat_tseg(7))
cat_tail_08 = cat_om(cat_tseg(8))
cat_tail_09 = cat_dm(cat_tseg(9))
cat_tail_10 = cat_om(cat_tseg(10))
cat_tail_11 = cat_wm(cat_tseg(11))
cat_tailbase = cat_om(cat_w(sphere(0.007, segs=8, rings=6) | move(cat_tx(0), cat_ty(0), 0.03)))
