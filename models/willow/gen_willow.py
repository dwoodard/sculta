"""Generate willow.sp: a weeping willow grown recursively (limbs -> branches -> twigs -> hanging whips).
Every level repeats the same motif: start up and out, then bend over under gravity (curvature grows along the length)."""
import math, random, sys
SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 7
rnd = random.Random(SEED)
U = rnd.uniform
D = math.radians

def grow(p0, az, pitch, length, droop, step=0.2, wob=0.03):
    """Return a polyline: [(x,y,z,pitch,az), ...]; pitch falls faster the further along it goes. Equal-length steps only."""
    n = max(2, int(round(length / step)))
    h = length / n
    pts = [(p0[0], p0[1], p0[2], pitch, az)]
    x, y, z = p0
    for i in range(1, n + 1):
        x += h * math.cos(pitch) * math.cos(az); y += h * math.cos(pitch) * math.sin(az); z += h * math.sin(pitch)
        pitch = max(D(-89), pitch - droop * h * (1 + 0.5 * i / n))
        az += U(-wob, wob)
        pts.append((x, y, z, pitch, az))
    return pts

def at(pts, f):
    """Point/heading at fraction f of the polyline (by index)."""
    i = min(len(pts) - 1, max(0, int(round(f * (len(pts) - 1)))))
    return pts[i]

def fmt(p): return "(%.3f, %.3f, %.3f)" % (p[0], p[1], p[2])

ROOT = (1.35, 0.0, 3.0)
limbs1, limbs2, limbs3, whips = [], [], [], []   # lists of (pts, r_start, r_end)

# ---- level 1: heavy limbs, rising steeply then arching over -----------------------------------------------------------
N1 = 5
for (az, pitch, length, droop) in [(U(-0.1, 0.1), 68, 6.2, 0.15), (D(U(65, 80)), 76, 5.8, 0.16), (D(U(140, 155)), 78, 5.6, 0.17), (D(U(-80, -65)), 76, 5.8, 0.16), (D(U(-155, -140)), 78, 5.6, 0.17)]:
    p = grow(ROOT, az, D(pitch), length, droop, step=0.25)
    limbs1.append((p, 0.25, 0.11))
# ---- the extra tier: steep leaders from the fork and steep shoots from the main limbs, so the centre rises above the rim
tier2 = []
for i in range(3):
    az = 2 * math.pi * i / 3 + U(-0.4, 0.4)
    q = grow(ROOT, az, D(U(84, 89)), U(5.2, 6.0), 0.17, step=0.25, wob=0.02)
    tier2.append((q, 0.20, 0.09))
for (p, _, _) in limbs1:
    for f in (0.34, 0.5):
        x, y, z, pi_, az = at(p, f)
        q = grow((x, y, z), az + U(-0.6, 0.6), D(U(78, 86)), U(3.4, 4.4), 0.21, step=0.25, wob=0.03)
        tier2.append((q, 0.13, 0.06))
# one near-vertical leader straight up the middle: the tallest point, with plumes pouring over it on every side
tier2.append((grow(ROOT, U(0, 6.28), D(89), 6.4, 0.055, step=0.25, wob=0.01), 0.19, 0.07))
tier2.append((grow((ROOT[0] + 0.15, 0.1, ROOT[2] + 0.4), U(0, 6.28), D(87), 5.6, 0.07, step=0.25, wob=0.01), 0.14, 0.06))
limbs_major = limbs1 + tier2

# ---- level 2: branches along each limb, alternating sides, drooping harder ------------------------------------------------
for (p, _, _) in limbs_major:
    side = 1
    for f in [0.10, 0.17, 0.24, 0.31, 0.38, 0.45, 0.52, 0.59, 0.66, 0.73, 0.80, 0.87, 0.94]:
        x, y, z, pi_, az = at(p, f)
        L = U(2.0, 3.3) * (1.2 - 0.5 * f)
        q = grow((x, y, z), az + side * D(U(28, 52)), pi_ + D(U(0, 14)), L, 0.55, step=0.2)
        limbs2.append((q, 0.07, 0.03)); side = -side
# ---- level 3: sub-branches along each level-2 branch ------------------------------------------------------------------------
for (p, _, _) in limbs2:
    side = 1
    for f in [0.35, 0.6, 0.85]:
        x, y, z, pi_, az = at(p, f)
        q = grow((x, y, z), az + side * D(U(25, 55)), pi_ + D(U(0, 15)), U(0.9, 1.5), 0.75, step=0.2, wob=0.12)
        limbs3.append((q, 0.03, 0.015)); side = -side

# ---- level 4: the whips (leaf ribbons) hang from the outer parts of every level ---------------------------------------------------
def whip_from(parent, f0, f1, spacing):
    x_, y_, z_, _, _ = parent[0]
    n_steps = len(parent) - 1
    out = []
    # distance along parent
    d = [0.0]
    for a, b in zip(parent, parent[1:]):
        d.append(d[-1] + math.dist(a[:3], b[:3]))
    total = d[-1]; s = f0 * total; side = rnd.choice([-1, 1])
    while s <= f1 * total:
        i = max(range(len(d)), key=lambda k: -abs(d[k] - s)); x, y, z, pi_, az = parent[i]
        wp, waz = grow((x, y, z), az + side * D(U(15, 80)), pi_ + D(U(-5, 30)), 0.01, 0.0)[0][3:5], None
        yield (x, y, z, pi_, az, side); side = -side; s += spacing * U(0.6, 1.0)

# (x0, x1, y0, y1, z0, z1): cabin + roof, deck + rails, ladder. Whips whose path enters one are dropped.
KEEP_OUT = [(-1.6, 0.7, -1.0, 1.3, 2.3, 4.5), (-1.7, 1.9, -1.9, 2.1, 2.2, 3.6), (-2.6, -1.1, -0.4, 1.0, 0.0, 2.6)]
def in_keepout(x, y, z, pad=0.12):
    return any(a - pad < x < b + pad and c - pad < y < d + pad and e - pad < z < f + pad for (a, b, c, d, e, f) in KEEP_OUT)
samples = {}   # spatial hash of accepted whip samples -> (x,y,z,half-width)
CELL = 0.3
def conflict(pts):
    for (x, y, z, hw) in pts:
        cx, cy, cz = int(x // CELL), int(y // CELL), int(z // CELL)
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                for dz in (-1, 0, 1):
                    for (a, b, c, h2) in samples.get((cx + dx, cy + dy, cz + dz), ()):
                        if (x - a) ** 2 + (y - b) ** 2 + (z - c) ** 2 < (0.36 * (hw + h2) + 0.002) ** 2: return True
    return False
def register(pts):
    for (x, y, z, hw) in pts:
        samples.setdefault((int(x // CELL), int(y // CELL), int(z // CELL)), []).append((x, y, z, hw))

HW = [0.15, 0.35, 0.6, 0.3, 0.95, 0.4, 0.95, 0.4, 0.65, 0.1]   # alternating wide/narrow rows give a leafy zigzag edge      # half-width profile along the ribbon (rows at these fractions)
ROWS = [0.0, 0.05, 0.14, 0.26, 0.40, 0.55, 0.70, 0.84, 0.94, 1.0]
def make_whip(x, y, z, pi_, az, side, plume=False):
    amp = U(0.05, 0.16); ph = U(0, 6.28)
    drop_max = min(6.0, z - 0.5)
    L = (U(2.0, 4.6) if plume else drop_max * U(0.4, 1.0)) * (0.75 + 0.25 * min(1.0, math.hypot(x, y) / 2.5))
    if L < 0.5: return None
    p = grow((x, y, z), az + side * D(U(10, 70)), (D(U(38, 72)) if plume else pi_ + D(U(-5, 30))), L, (U(0.8, 1.25) if plume else U(1.4, 2.2)), step=0.08, wob=0.006)
    # sample the ribbon rows by arclength fraction
    dist = [0.0]
    for a, b in zip(p, p[1:]): dist.append(dist[-1] + math.dist(a[:3], b[:3]))
    tot = dist[-1]
    wmax = U(0.05, 0.085)
    faz = p[0][4] + U(-0.6, 0.6)
    twist = U(0.8, 1.6) * rnd.choice([-1, 1])        # the ribbon turns as it hangs, so some face is always visible
    rows, cs = [], []
    def lateral(f):                                    # gentle S-curve sideways
        return amp * math.sin(2 * math.pi * 1.1 * f + ph) * min(1.0, 2 * f)
    def point_at(t):
        j = 1
        while j < len(dist) - 1 and dist[j] < t: j += 1
        u = (t - dist[j - 1]) / max(1e-9, dist[j] - dist[j - 1])
        return tuple(p[j - 1][k] + u * (p[j][k] - p[j - 1][k]) for k in range(3))
    for f, wf in zip(ROWS, HW):
        t = f * tot
        px, py, pz = point_at(t)
        a = faz + twist * (f ** 1.4)
        wd = (-math.sin(a), math.cos(a), 0.0)
        off = lateral(f); px += off * math.cos(faz + 1.57); py += off * math.sin(faz + 1.57)
        hw = wmax * wf
        rows.append(((px - wd[0] * hw, py - wd[1] * hw, pz), (px + wd[0] * hw, py + wd[1] * hw, pz)))
    for k in range(0, len(p), 2):
        f = k / max(1, len(p) - 1); off = lateral(f)
        cs.append((p[k][0] + off * math.cos(faz + 1.57), p[k][1] + off * math.sin(faz + 1.57), p[k][2], wmax * (0.15 if k < 6 else 0.9)))
    if any(in_keepout(c[0], c[1], c[2]) for c in cs): return None
    return rows, cs

n_try = n_ok = 0
parents = [(p, 0.25, 1.0, 0.07) for (p, _, _) in limbs_major] + [(p, 0.15, 1.0, 0.065) for (p, _, _) in limbs2] + [(p, 0.03, 1.0, 0.055) for (p, _, _) in limbs3]
rnd.shuffle(parents)
# the highest branches get first claim on the strand budget, so the centre of the crown fills in and rises
parents.sort(key=lambda t: -max(pt[2] for pt in t[0]) // 1.0 if max(pt[2] for pt in t[0]) > 6.5 else 0)
for (p, f0, f1, sp) in parents:
    if n_ok >= 2700: break
    for (x, y, z, pi_, az, side) in whip_from(p, f0, f1, sp):
        n_try += 1
        w = make_whip(x, y, z, pi_, az, side, plume=((z > 5.2 and rnd.random() < 0.55) or (z > 6.6 and rnd.random() < 0.85)))
        if not w: continue
        rows, cs = w
        if conflict(cs): continue
        register(cs); whips.append(rows); n_ok += 1
        if n_ok >= 2700: break
print("limbs", len(limbs1), len(limbs2), len(limbs3), " whips accepted", n_ok, "of", n_try, file=sys.stderr)
zmax = max(pt[2] for (p, _, _) in limbs_major + limbs2 + limbs3 for pt in p); rmax = max(math.hypot(pt[0], pt[1]) for (p, _, _) in limbs_major + limbs2 + limbs3 for pt in p)
print("limb apex z %.2f, limb reach %.2f" % (zmax, rmax), file=sys.stderr)

# ---- write the script --------------------------------------------------------------------------------------------------------------------------------
def tubes(items, rs, name, mat):
    segs = []
    for (p, r0, r1) in items:
        n = len(p)
        cuts = {3: [0, n // 3, 2 * n // 3, n - 1], 2: [0, n // 2, n - 1], 1: [0, n - 1]}[rs] if n > 4 else [0, n - 1]
        for a, b in zip(cuts, cuts[1:]):
            r = r0 + (r1 - r0) * ((a + b) / 2 / (n - 1))
            segs.append("tube([%s], r=%.3f)" % (", ".join(fmt(q) for q in p[a:b + 1]), r))
    chunks = [segs[i:i + 450] for i in range(0, len(segs), 450)]
    return "".join("%s%s = [%s]\n  | %s\n" % (name, ("" if len(chunks) == 1 else "_%d" % k), ",\n    ".join(c), mat) for k, c in enumerate(chunks))

out = ['# Weeping willow, version 4: grown recursively by gen_willow.py (limbs -> branches -> twigs -> hanging leaf ribbons).\n# Meters, Z-up, trunk base at the origin. Each level repeats the same motif: rise, arch over, droop.\ndef ring(z, cx, cy, r, ph) = (z, [(cx + r * (1 + 0.17 * sin(3 * (pi * k / 6) + ph) + 0.07 * sin(7 * (pi * k / 6) + ph * 2)) * cos(pi * k / 6), cy + r * (1 + 0.17 * sin(3 * (pi * k / 6) + ph) + 0.07 * sin(7 * (pi * k / 6) + ph * 2)) * sin(pi * k / 6)) for k in range(12)])\nwillow_trunk = loft([ring(-0.05, 0.00, 0.00, 1.05, 0.0), ring(0.30, 0.03, 0.01, 0.82, 0.5), ring(0.90, 0.16, 0.02, 0.68, 1.2), ring(1.60, 0.42, 0.02, 0.62, 2.0), ring(2.30, 0.85, 0.02, 0.56, 2.8), ring(3.00, 1.35, 0.00, 0.47, 3.4)], segs=24)\n  | mat("willow_bark", color=(0.28, 0.21, 0.15), roughness=0.95)\nwillow_roots = [sphere(0.3, segs=14, rings=8) | scale(2.6, 0.45, 0.32) | move(1.0 + 0.3 * rand(k, 4), 0, 0.10) | rot(0, 0, 360 * k / 9 + 17 * rand(k, 5)) for k in range(9)]\n  | mat("willow_bark", color=(0.28, 0.21, 0.15), roughness=0.95)\n\n']
out.append(tubes(limbs_major, 3, "willow_limbs_1", 'mat("willow_bark_1", color=(0.33, 0.26, 0.18), roughness=0.92)'))
out.append(tubes(limbs2, 2, "willow_limbs_2", 'mat("willow_bark_2", color=(0.40, 0.33, 0.21), roughness=0.9)'))
out.append(tubes(limbs3, 1, "willow_limbs_3", 'mat("willow_bark_3", color=(0.52, 0.46, 0.25), roughness=0.9)'))
mats = ['mat("willow_ribbon_a", color=(0.74, 0.86, 0.36), roughness=0.8, emissive=(0.45, 0.58, 0.16), emissive_strength=0.5, double_sided=true)',
        'mat("willow_ribbon_b", color=(0.62, 0.80, 0.30), roughness=0.8, emissive=(0.34, 0.50, 0.13), emissive_strength=0.5, double_sided=true)',
        'mat("willow_ribbon_c", color=(0.80, 0.86, 0.58), roughness=0.75, emissive=(0.50, 0.58, 0.32), emissive_strength=0.5, double_sided=true)']
# the engine allows at most 512 meshes in one list piped to mat(): split the ribbons into groups of <= 480, cycling the 3 shades
LIMIT = 480
ngroups = (len(whips) + LIMIT - 1) // LIMIT
for g in range(ngroups):
    sheets = []
    for i, rows in enumerate(whips):
        if i % ngroups != g: continue
        sheets.append("sheet([%s], t=0.01)" % ", ".join("[%s, %s]" % (fmt(a), fmt(b)) for a, b in rows))
    out.append("willow_ribbons_%d = [%s]\n  | %s\n" % (g, ",\n    ".join(sheets), mats[g % 3]))
# ---- treehouse: deck on the trunk, cabin with a door and windows, gable roof, rails, ladder, rope swing --------------------------
th = []
th.append(("treehouse_deck", """[box(3.0, 3.2, 0.1, at=(0.1, 0.1, 2.35)), box(3.0, 0.16, 0.2, at=(0.1, -0.9, 2.2)), box(3.0, 0.16, 0.2, at=(0.1, 1.1, 2.2)), box(0.16, 3.2, 0.2, at=(-1.0, 0.1, 2.2)), box(0.16, 3.2, 0.2, at=(1.2, 0.1, 2.2))]
  | mat("treehouse_planks", color=(0.58, 0.42, 0.26), roughness=0.9)"""))
th.append(("treehouse_cabin", """box(1.6, 1.6, 1.25, at=(-0.45, 0.1, 3.025))
  | cut(box(1.44, 1.44, 1.3, at=(-0.45, 0.1, 3.05)))
  | cut(box(0.5, 0.4, 0.95, at=(-0.45, 0.9, 2.875)))
  | cut(box(0.4, 0.4, 0.38, at=(0.35, 0.1, 3.1)))
  | cut(box(0.4, 0.4, 0.38, at=(-1.25, 0.1, 3.1)))
  | cut(box(0.38, 0.4, 0.38, at=(-0.45, -0.7, 3.1)))
  | mat("treehouse_walls", color=(0.66, 0.5, 0.32), roughness=0.9)"""))
th.append(("treehouse_roof", """extrude2d([(-1.05, 0), (1.05, 0), (0, 0.65)], -1.0, 1.0) | rot(90, 0, 0) | move(-0.45, 0.1, 3.65)
  | mat("treehouse_roof", color=(0.56, 0.22, 0.16), roughness=0.85)"""))
_posts = "[box(0.08, 0.08, 0.95, at=(-1.35 + 0.58 * i, 1.65, 2.875)) for i in range(6)] + [box(0.08, 0.08, 0.95, at=(-1.35 + 0.58 * i, -1.45, 2.875)) for i in range(6)] + [box(0.08, 0.08, 0.95, at=(1.55, -1.45 + 0.62 * i, 2.875)) for i in range(1, 5)] + [box(0.08, 0.08, 0.95, at=(-1.35, -1.45 + 0.62 * i, 2.875)) for i in [1, 2, 4, 5]] + [box(2.95, 0.06, 0.06, at=(0.1, 1.65, 3.3)), box(2.95, 0.06, 0.06, at=(0.1, -1.45, 3.3)), box(0.06, 3.1, 0.06, at=(1.55, 0.1, 3.3)), box(0.06, 1.1, 0.06, at=(-1.35, -0.9, 3.3)), box(0.06, 0.95, 0.06, at=(-1.35, 1.2, 3.3))]"
th.append(("treehouse_rails", _posts + """
  | mat("treehouse_rails", color=(0.7, 0.55, 0.36), roughness=0.9)"""))
th.append(("treehouse_ladder", """[tube([(-2.45, 0.0, 0.0), (-1.5, 0.0, 2.45)], r=0.04), tube([(-2.45, 0.6, 0.0), (-1.5, 0.6, 2.45)], r=0.04)] + [box(0.05, 0.64, 0.05, at=(-2.45 + 0.95 * (i + 0.5) / 9, 0.3, 2.45 * (i + 0.5) / 9)) for i in range(9)]
  | mat("treehouse_ladder", color=(0.5, 0.36, 0.22), roughness=0.9)"""))
sp = limbs1[0][0]; sx, sy, sz = at(sp, 0.74)[:3]
th.append(("treehouse_rope", "[tube([(%.3f, %.3f, %.3f), (%.3f, %.3f, 0.7)], r=0.018), tube([(%.3f, %.3f, %.3f), (%.3f, %.3f, 0.7)], r=0.018)]\n  | mat(\"treehouse_rope\", color=(0.78, 0.68, 0.46), roughness=1.0)" % (sx, sy - 0.25, sz - 0.1, sx, sy - 0.25, sx, sy + 0.25, sz - 0.1, sx, sy + 0.25)))
th.append(("treehouse_seat", "box(0.22, 0.62, 0.05, at=(%.3f, %.3f, 0.68))\n  | mat(\"treehouse_planks\", color=(0.58, 0.42, 0.26), roughness=0.9)" % (sx, sy)))
th.append(("treehouse_lamp_bulb", 'sphere(0.07, segs=16, rings=10, at=(0.05, 1.0, 3.45)) | mat("treehouse_lamp", color=(1.0, 0.9, 0.6), emissive=(1.0, 0.78, 0.4), emissive_strength=3.0)'))
for name, code in th:
    out.append("%s = %s\n" % (name, code))
out.append('willow_ground = cyl(7.2, 0.1, segs=48, z0=-0.1) | mat("willow_grass", color=(0.30, 0.60, 0.22), roughness=1.0)\n')
open("willow.sp", "w").write("\n".join(out))
print("wrote willow.sp, %d KB" % (len("\n".join(out)) // 1024), file=sys.stderr)
