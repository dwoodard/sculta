# Overhang: the line worker. Meters, Z-up, +X is forward. Rigid parts named `<bone>_<detail>`.
# Every part of a bone shares that bone's joint as its pivot, so the game can pose the nodes directly.
# The oversized arm sits on -Y (the camera side) and rests pointing along +X, so aiming is one rotation.
def ball(sx, sy, sz, x, y, z) = sphere(1, segs=36, rings=20) | scale(sx, sy, sz) | move(x, y, z)
def suit(m) = m | mat("suit", color=(0.90, 0.33, 0.16), roughness=0.62)
def steel(m) = m | mat("steel", color=(0.62, 0.66, 0.70), metallic=0.75, roughness=0.32)
def dark(m) = m | mat("dark", color=(0.10, 0.11, 0.14), metallic=0.2, roughness=0.6)
def leather(m) = m | mat("leather", color=(0.33, 0.18, 0.10), roughness=0.75)
def yellow(m) = m | mat("yellow", color=(1.0, 0.76, 0.12), metallic=0.1, roughness=0.4)
def brass(m) = m | mat("brass", color=(0.80, 0.58, 0.25), metallic=0.85, roughness=0.3)

# ---- torso: a barrel in overalls, pivot at the hips
_h = (0, 0, 0.60)
torso_body = suit(revolve([(0, 0.50), (0.20, 0.50), (0.29, 0.58), (0.335, 0.72), (0.33, 0.88), (0.28, 1.02), (0.19, 1.11), (0, 1.12)], segs=48) | scale(1, 1.06, 1) | smooth(50)) | pivot(_h)
torso_belt = leather(torus(0.325, 0.045, segs=48, rings=12) | scale(1, 1.06, 1.3) | move(0, 0, 0.665) | smooth(50)) | pivot(_h)
torso_buckle = brass(box(0.05, 0.16, 0.12, at=(0.355, 0, 0.665)) | bevel(all, 0.015, segs=2)) | pivot(_h)
torso_pouches = leather([box(0.17, 0.10, 0.17, at=(x, s * 0.375, 0.60)) | bevel(all, 0.025, segs=2) for (x, s) in [(-0.10, -1), (0.12, -1), (0.0, 1)]]) | pivot(_h)
torso_straps = leather([tube([(0.335, s * 0.13, 0.70), (0.330, s * 0.14, 0.88), (0.25, s * 0.15, 1.03), (0.08, s * 0.16, 1.12), (-0.12, s * 0.16, 1.11), (-0.27, s * 0.15, 0.99)], r=0.028) for s in [-1, 1]]) | pivot(_h)
torso_collar = steel(torus(0.19, 0.045, segs=40, rings=12) | move(0, 0, 1.115) | smooth(50)) | pivot(_h)
# cable drum on the back
torso_drum = steel([cyl(0.235, 0.035, segs=40, axis=y, at=(-0.45, s * 0.15, 0.86)) | bevel(outer_rim, 0.01) | cut([cyl(0.040, 0.1, segs=16, axis=y, at=(-0.45 + 0.14 * cos(pi * i / 3), s * 0.15, 0.86 + 0.14 * sin(pi * i / 3))) for i in range(6)]) for s in [-1, 1]]) | pivot(_h)
torso_cable = yellow([torus(0.155, 0.028, segs=36, rings=10, rot=(90, 0, 0), at=(-0.45, -0.112 + 0.045 * i, 0.86)) for i in range(6)] | smooth(50)) | pivot(_h)
torso_mount = dark(box(0.22, 0.20, 0.12, at=(-0.36, 0, 0.86)) | bevel(all, 0.02) | add(cyl(0.05, 0.36, segs=20, axis=y, at=(-0.45, 0, 0.86)))) | pivot(_h)

# ---- head: round hard hat over a dark visor with two bright eyes, pivot at the neck
_n = (0, 0, 1.12)
_inner = ball(0.255, 0.27, 0.25, 0.01, 0, 1.35)
head_face = dark(_inner) | pivot(_n)
head_shell = suit(ball(0.30, 0.315, 0.30, -0.01, 0, 1.37) | cut(box(0.60, 0.46, 0.22, at=(0.36, 0, 1.32)) | bevel(all, 0.07, segs=4)) | cut(ball(0.262, 0.277, 0.257, 0.01, 0, 1.35)) | smooth(40)) | pivot(_n)
head_brim = yellow(torus(0.305, 0.026, segs=56, rings=12) | scale(1, 1.05, 0.8) | rot(0, -4, 0) | move(-0.01, 0, 1.47) | smooth(50)) | pivot(_n)
head_crest = yellow(arc_tube(center=(-0.01, 0, 1.37), rx=0.30, rz=0.30, start=35, end=165, r=0.030) | smooth(50)) | pivot(_n)
head_eyes = [ball(0.022, 0.040, 0.062, 0.252, s * 0.088, 1.335) for s in [-1, 1]] | mat("eye_glow", color=(1.0, 0.93, 0.70), emissive=(1.0, 0.88, 0.55), emissive_strength=3) | pivot(_n)
head_lampbody = steel(cyl(0.085, 0.10, segs=32, axis=x) | bevel(outer_rim, 0.012, segs=2) | rot(0, -12, 0) | move(0.255, 0, 1.575)) | pivot(_n)
head_lamp = cyl(0.066, 0.02, segs=32, axis=x) | rot(0, -12, 0) | move(0.310, 0, 1.587) | mat("lamp_glow", color=(1.0, 0.95, 0.8), emissive=(1.0, 0.9, 0.65), emissive_strength=4) | pivot(_n)
head_ears = steel([cyl(0.085, 0.06, segs=32, axis=y, at=(-0.02, s * 0.315, 1.35)) | bevel(outer_rim, 0.015, segs=2) for s in [-1, 1]]) | pivot(_n)

# ---- legs: short trousers into huge boots. thigh pivots at the hip, boot at the ankle
def leg(s) = suit(cone(0.125, 0.150, 0.30, segs=32) | move(0, s * 0.165, 0.42) | smooth(50))
def boot(s) = dark(union([cyl(0.145, 0.22, segs=36, at=(-0.02, s * 0.175, 0.25)), sphere(1, segs=36, rings=20) | scale(0.27, 0.165, 0.18) | move(0.09, s * 0.175, 0.12) | cut(box(1, 1, 0.4, at=(0, 0, -0.14)))]) | smooth(45))
def sole(s) = brass(extrude2d([(0.095 + 0.285 * cos(2 * pi * i / 40), 0.178 * sin(2 * pi * i / 40)) for i in range(40)], 0, 0.075) | bevel(outer_rim, 0.012) | move(0, s * 0.175, 0) | smooth(40))
def cuff(s) = leather(torus(0.142, 0.032, segs=36, rings=10) | move(-0.02, s * 0.175, 0.355) | smooth(50))
def cap(s) = steel(ball(0.15, 0.135, 0.115, 0.235, s * 0.175, 0.115) | cut(box(1, 1, 0.4, at=(0, 0, -0.13))) | cut(box(0.4, 1, 1, at=(0.0, 0, 0.3))) | smooth(45))
legr_leg = leg(-1) | pivot((0, -0.165, 0.56))
legl_leg = leg(1) | pivot((0, 0.165, 0.56))
bootr_boot = boot(-1) | pivot((-0.02, -0.175, 0.30))
bootl_boot = boot(1) | pivot((-0.02, 0.175, 0.30))
bootr_sole = sole(-1) | pivot((-0.02, -0.175, 0.30))
bootl_sole = sole(1) | pivot((-0.02, 0.175, 0.30))
bootr_cuff = cuff(-1) | pivot((-0.02, -0.175, 0.30))
bootl_cuff = cuff(1) | pivot((-0.02, 0.175, 0.30))
bootr_cap = cap(-1) | pivot((-0.02, -0.175, 0.30))
bootl_cap = cap(1) | pivot((-0.02, 0.175, 0.30))

# ---- small arm on +Y, hanging down, pivot at the shoulder
_l = (0, 0.34, 0.98)
small_sleeve = suit(union([ball(0.105, 0.10, 0.105, 0, 0.345, 0.97), cone(0.075, 0.092, 0.30, segs=28) | move(0, 0.385, 0.83)]) | smooth(50)) | pivot(_l)
small_glove = leather(union([cyl(0.092, 0.07, segs=28, at=(0, 0.385, 0.68)), ball(0.092, 0.080, 0.10, 0.01, 0.385, 0.60), ball(0.035, 0.035, 0.06, 0.09, 0.375, 0.625)]) | smooth(50)) | pivot(_l)

# ---- the arm. Drawn at small size around the shoulder, then `big` scales it by 1.3: elbow x=0.598, wrist x=1.326
def big(m) = m | move(0, 0.46, -0.98) | scale(1.3, 1.3, 1.3) | move(0, -0.54, 0.98)
_s = (0, -0.54, 0.98)
_e = (0.598, -0.54, 0.98)
_w = (1.326, -0.54, 0.98)
upper_ball = big(steel(ball(0.185, 0.175, 0.185, 0, -0.46, 0.98) | smooth(50))) | pivot(_s)
upper_pad = big(suit(ball(0.235, 0.215, 0.235, 0, -0.47, 0.99) | cut(ball(0.200, 0.190, 0.200, 0, -0.46, 0.98)) | cut(box(1, 1, 0.5, at=(0, -0.47, 0.76))) | cut(box(0.5, 1, 1, at=(0.40, -0.47, 1.0))) | smooth(40))) | pivot(_s)
upper_beam = big(dark(box(0.36, 0.13, 0.15, at=(0.25, -0.46, 0.98)) | bevel(all, 0.025, segs=2))) | pivot(_s)
upper_pistons = big(steel([cyl(0.026, 0.32, segs=20, axis=x, at=(0.25, -0.46 + 0.092 * a, 0.98 + 0.075 * b)) for (a, b) in [(-1, -1), (-1, 1), (1, -1), (1, 1)]])) | pivot(_s)
fore_joint = big(brass(cyl(0.135, 0.30, segs=36, axis=y, at=(0.46, -0.46, 0.98)) | bevel(outer_rim, 0.025, segs=2))) | pivot(_e)
fore_shell = big(suit(revolve([(0.0, 0.0), (0.120, 0.0), (0.165, 0.10), (0.205, 0.30), (0.205, 0.40), (0.175, 0.44), (0, 0.44)], segs=40) | rot(0, 90, 0) | move(0.53, -0.46, 0.98) | cut(box(0.24, 0.10, 0.05), at=[(0.77, -0.46, 1.185), (0.77, -0.46, 0.775)]) | smooth(35))) | pivot(_e)
fore_band = big(yellow(cyl(0.216, 0.055, segs=40, axis=x, at=(0.87, -0.46, 0.98)) | bevel(outer_rim, 0.012))) | pivot(_e)
fore_bolts = big(steel([cyl(0.022, 0.03, segs=6) | move(0, 0, 0.222) | rot(60 * i + 30, 0, 0) | move(0.87, -0.46, 0.98) for i in range(6)])) | pivot(_e)
fore_muzzle = big(dark(pipe(0.150, 0.075, 0.08) | rot(0, 90, 0) | move(0.98, -0.46, 0.98))) | pivot(_e)

# claw: fires off the arm on the cable. fingers hinge at the palm rim and rest half open
claw_palm = big(steel(union([cyl(0.135, 0.09, segs=36, axis=x, at=(1.075, -0.46, 0.98)) | bevel(outer_rim, 0.02, segs=2), cyl(0.060, 0.10, segs=24, axis=x, at=(1.02, -0.46, 0.98))]))) | pivot(_w)
def finger(a) = yellow(extrude2d([(1.09, 0.075), (1.10, 0.150), (1.19, 0.235), (1.32, 0.225), (1.41, 0.105), (1.33, 0.145), (1.21, 0.150), (1.14, 0.075)], -0.042, 0.042) | bevel(all, 0.010) | rot(90, 0, 0) | rot(a, 0, 0) | move(0, -0.46, 0.98))
finger0_f = big(finger(0)) | pivot((1.430, -0.540, 1.123))
finger1_f = big(finger(120)) | pivot((1.430, -0.664, 0.909))
finger2_f = big(finger(240)) | pivot((1.430, -0.416, 0.909))
