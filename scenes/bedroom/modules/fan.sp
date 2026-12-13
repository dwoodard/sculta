# fan: 1990s ceiling fan (prefix fan_). Axis x 0.0, y 0.6. Built at the origin, then moved to the axis.
# Blades are ONE part (blades + arms + flywheel hub) centered on the axis so the viewer can spin it.

# ---- blade: tapered paddle from r 0.20 to 0.65, pitched 12 degrees about its long axis
def fan_blade(i) = extrude2d([(0.20, -0.050), (0.45, -0.058), (0.60, -0.068), (0.645, -0.040), (0.65, 0.0), (0.645, 0.040), (0.60, 0.068), (0.45, 0.058), (0.20, 0.050)], -0.007, 0.007) | rot(12, 0, 0) | move(0, 0, 2.575) | rot(0, 0, 72 * i)
def fan_arm(i) = box(0.22, 0.032, 0.010, at=(0.19, 0, 2.575)) | rot(0, 0, 72 * i)
_hub = cyl(0.10, 0.07, z0=2.54)
_blades = [fan_blade(i) for i in range(5)]
_arms = [fan_arm(i) for i in range(5)]
fan_blades = union([_hub, union(_blades), union(_arms)]) | mat("fan_wood", color=(0.45, 0.29, 0.15), roughness=0.7) | move(0, 0.6, 0)

# ---- motor housing (brass), centered exactly on the axis
fan_motor = revolve([(0, 2.60), (0.10, 2.60), (0.125, 2.63), (0.128, 2.69), (0.11, 2.74), (0.06, 2.77), (0, 2.77)], segs=48) | mat("fan_brass", color=(0.78, 0.60, 0.25), metallic=0.85, roughness=0.3) | move(0, 0.6, 0)

# ---- ceiling plate, canopy, downrod
fan_mount = cyl(0.10, 0.02, z0=2.98) | mat("fan_brass", color=(0.78, 0.60, 0.25), metallic=0.85, roughness=0.3) | move(0, 0.6, 0)
fan_canopy = revolve([(0, 2.86), (0.05, 2.86), (0.085, 2.90), (0.10, 2.97), (0, 2.97)], segs=40) | mat("fan_canopy_brass", color=(0.74, 0.56, 0.22), metallic=0.85, roughness=0.32) | move(0, 0.6, 0)
fan_rod = cyl(0.014, 0.14, z0=2.76) | mat("fan_rod_dark", color=(0.28, 0.2, 0.12), metallic=0.6, roughness=0.4) | move(0, 0.6, 0)

# ---- light kit: switch housing, frosted bowl, bulb
fan_switch = cyl(0.06, 0.07, z0=2.47) | mat("fan_brass", color=(0.78, 0.60, 0.25), metallic=0.85, roughness=0.3) | move(0, 0.6, 0)
fan_light_bowl = revolve([(0, 2.30), (0.06, 2.31), (0.11, 2.34), (0.14, 2.40), (0.145, 2.46), (0.135, 2.47), (0.13, 2.40), (0.10, 2.36), (0.05, 2.325), (0, 2.322)], segs=40) | mat("fan_frosted_glass", color=(0.95, 0.93, 0.85), alpha=0.35, roughness=0.6, double_sided=true) | move(0, 0.6, 0)
fan_lamp_bulb = sphere(0.045, segs=16, rings=10, at=(0, 0, 2.395)) | mat("fan_bulb", color=(1.0, 0.85, 0.55), emissive=(1.0, 0.75, 0.4), emissive_strength=4.0, roughness=0.3) | move(0, 0.6, 0)

# ---- pull chains (one long, one short), hung from the motor rim
fan_chain_long = tube([(0.095, 0.04, 2.61), (0.096, 0.042, 2.45), (0.097, 0.043, 2.28)], r=0.0025) | mat("fan_chain", color=(0.7, 0.6, 0.35), metallic=0.9, roughness=0.3) | move(0, 0.6, 0)
fan_bead_long = sphere(0.009, segs=10, rings=8, at=(0.097, 0.043, 2.272)) | mat("fan_chain", color=(0.7, 0.6, 0.35), metallic=0.9, roughness=0.3) | move(0, 0.6, 0)
fan_chain_short = tube([(-0.085, -0.06, 2.61), (-0.086, -0.062, 2.5), (-0.087, -0.063, 2.38)], r=0.0025) | mat("fan_chain", color=(0.7, 0.6, 0.35), metallic=0.9, roughness=0.3) | move(0, 0.6, 0)
fan_bead_short = sphere(0.009, segs=10, rings=8, at=(-0.087, -0.063, 2.372)) | mat("fan_chain", color=(0.7, 0.6, 0.35), metallic=0.9, roughness=0.3) | move(0, 0.6, 0)
