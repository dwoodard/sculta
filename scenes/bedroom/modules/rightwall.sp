# rightwall: decor on the interior of the right wall (face x=3.0), prefix walls_right_dec_.
# In-plane coords (dy, dz) are offsets from the item pivot (Y, Z) on the wall. d0 = distance off the wall toward -x.
# Local x is depth: item spans x -(d0+dep)..-d0 before the final move to x=3.0.
def CM(m, cr, cg, cb) = m | mat("wrd_" + cr + "_" + cg + "_" + cb, color=(cr / 255, cg / 255, cb / 255), roughness=0.9)
def TM(m, t, Y, Z) = m | rot(t, 0, 0) | move(3.0, Y, Z)
def BX(dep, w, h, dy, dz, d0) = box(dep, w, h, at=(-(d0 + dep / 2), dy, dz))
def CY(rad, dep, dy, dz, d0) = cyl(rad, dep, axis=x, at=(-(d0 + dep / 2), dy, dz))
def SP(rad, dep, dy, dz, d0) = sphere(rad, segs=16, rings=10) | scale(dep / (2 * rad), 1, 1) | move(-(d0 + dep / 2), dy, dz)
# polygon in-plane (u=y, v=z), thickness 0.004 starting d0 off the wall
def PG(pts, d0) = extrude2d(pts, 0, 0.004) | rot(90, 0, 0) | rot(0, 0, 90) | move(-(d0 + 0.004), 0, 0)
def RB(dep, w, h, dy, dz, d0, cr, cg, cb, t, Y, Z) = TM(CM(BX(dep, w, h, dy, dz, d0), cr, cg, cb), t, Y, Z)
def RY(rad, dep, dy, dz, d0, cr, cg, cb, t, Y, Z) = TM(CM(CY(rad, dep, dy, dz, d0), cr, cg, cb), t, Y, Z)
def RP(pts, d0, cr, cg, cb, t, Y, Z) = TM(CM(PG(pts, d0), cr, cg, cb), t, Y, Z)
def TP(dy, dz, a, d0, t, Y, Z) = box(0.002, 0.1, 0.028) | rot(a, 0, 0) | move(-(d0 + 0.001), dy, dz) | rot(t, 0, 0) | move(3.0, Y, Z)
def FR(dep, w, h, bw, dy, dz, d0) = BX(dep, w, h, dy, dz, d0) | cut(box(dep + 0.1, w - 2 * bw, h - 2 * bw, at=(-(d0 + dep / 2), dy, dz)))
def TAPE(m) = m | mat("wrd_tape", color=(0.9, 0.86, 0.62), roughness=0.6)

# ---- 1 band poster (y -2.35..-1.55, z 1.5..2.6), tilt 3
walls_right_dec_band_base = RB(0.002, 0.8, 1.1, 0, 0, 0.005, 24, 18, 44, 3, -1.95, 2.05)
walls_right_dec_band_banner = RB(0.002, 0.72, 0.16, 0, 0.42, 0.0065, 214, 40, 52, 3, -1.95, 2.05)
walls_right_dec_band_title = RB(0.002, 0.5, 0.05, 0, 0.42, 0.0072, 250, 214, 60, 3, -1.95, 2.05)
walls_right_dec_band_sun = RY(0.27, 0.002, 0, 0.02, 0.0065, 240, 72, 150, 3, -1.95, 2.05)
walls_right_dec_band_sun2 = RY(0.17, 0.002, 0, 0.02, 0.0072, 252, 190, 54, 3, -1.95, 2.05)
walls_right_dec_band_figs = TM(CM(union([SP(0.045, 0.004, -0.14, 0.05, 0.0079), SP(0.045, 0.004, 0.0, 0.1, 0.0079), SP(0.045, 0.004, 0.14, 0.05, 0.0079), BX(0.004, 0.09, 0.2, -0.14, -0.07, 0.0079), BX(0.004, 0.09, 0.24, 0.0, -0.02, 0.0079), BX(0.004, 0.09, 0.2, 0.14, -0.07, 0.0079)]), 14, 12, 20), 3, -1.95, 2.05)
walls_right_dec_band_ground = RB(0.002, 0.72, 0.2, 0, -0.42, 0.0065, 44, 190, 204, 3, -1.95, 2.05)
walls_right_dec_band_lines = RB(0.002, 0.6, 0.03, 0, -0.36, 0.0072, 240, 236, 222, 3, -1.95, 2.05)
walls_right_dec_band_logo = RB(0.002, 0.3, 0.05, 0.0, -0.46, 0.0072, 250, 214, 60, 3, -1.95, 2.05)
walls_right_dec_band_tape = TAPE(union([TP(0.38, 0.55, 40, 0.0085, 3, -1.95, 2.05), TP(-0.38, 0.55, -35, 0.0085, 3, -1.95, 2.05), TP(0.39, -0.54, -40, 0.0085, 3, -1.95, 2.05), TP(-0.38, -0.54, 38, 0.0085, 3, -1.95, 2.05)]))

# ---- 2 skateboard poster (y -1.4..-0.9, z 1.35..2.05), tilt -5
walls_right_dec_skate_base = RB(0.002, 0.5, 0.7, 0, 0, 0.005, 40, 160, 140, -5, -1.15, 1.7)
walls_right_dec_skate_deck = RB(0.002, 0.18, 0.56, 0.0, 0.0, 0.0065, 236, 120, 44, -5, -1.15, 1.7)
walls_right_dec_skate_stripe = RB(0.002, 0.18, 0.06, 0.0, 0.1, 0.0072, 250, 214, 60, -5, -1.15, 1.7)
walls_right_dec_skate_wheels = TM(CM(union([CY(0.03, 0.004, 0.12, 0.24, 0.0072), CY(0.03, 0.004, -0.12, 0.24, 0.0072), CY(0.03, 0.004, 0.12, -0.24, 0.0072), CY(0.03, 0.004, -0.12, -0.24, 0.0072)]), 20, 20, 20), -5, -1.15, 1.7)
walls_right_dec_skate_title = RB(0.002, 0.44, 0.07, 0, -0.3, 0.0065, 22, 22, 22, -5, -1.15, 1.7)
walls_right_dec_skate_dot = RY(0.035, 0.002, 0.0, -0.3, 0.0072, 244, 70, 140, -5, -1.15, 1.7)

# ---- 3 small movie poster (y -1.35..-1.0, z 2.15..2.65), tilt 7
walls_right_dec_movie_base = RB(0.002, 0.35, 0.5, 0, 0, 0.005, 20, 30, 60, 7, -1.2, 2.4)
walls_right_dec_movie_glow = RY(0.12, 0.002, 0, 0.05, 0.0065, 230, 110, 40, 7, -1.2, 2.4)
walls_right_dec_movie_title = RB(0.002, 0.28, 0.06, 0, -0.17, 0.0065, 238, 232, 214, 7, -1.2, 2.4)
walls_right_dec_movie_tape = TAPE(union([TP(0.16, 0.24, 35, 0.0085, 7, -1.2, 2.4), TP(-0.16, 0.24, -40, 0.0085, 7, -1.2, 2.4)]))

# ---- 4 pennants under the band poster (z 1.12..1.45)
walls_right_dec_penn_a = RP([(-0.25, 0.08), (-0.25, -0.08), (0.28, 0)], 0.005, 196, 40, 48, -8, -2.05, 1.32)
walls_right_dec_penn_a_txt = RP([(-0.2, 0.025), (-0.2, -0.025), (0.0, 0)], 0.0065, 240, 236, 220, -8, -2.05, 1.32)
walls_right_dec_penn_b = RP([(-0.25, 0.08), (-0.25, -0.08), (0.26, 0)], 0.0065, 40, 96, 170, 6, -1.85, 1.25)
walls_right_dec_penn_b_txt = RP([(-0.2, 0.025), (-0.2, -0.025), (0.0, 0)], 0.008, 250, 214, 60, 6, -1.85, 1.25)
walls_right_dec_penn_c = RP([(-0.25, 0.08), (-0.25, -0.08), (0.3, 0)], 0.005, 240, 170, 40, -3, -1.55, 1.18)
walls_right_dec_penn_c_txt = RP([(-0.2, 0.025), (-0.2, -0.025), (0.0, 0)], 0.0065, 30, 30, 30, -3, -1.55, 1.18)
walls_right_dec_penn_d = RP([(-0.22, 0.07), (-0.22, -0.07), (0.24, 0)], 0.005, 34, 130, 80, 12, -2.2, 1.14)

# ---- 5 corkboard with flyers (y -0.85..-0.3, z 1.2..1.8)
walls_right_dec_cork_frame = TM(FR(0.03, 0.58, 0.62, 0.025, 0, 0, 0.003) | mat("wrd_wood", color=(0.5, 0.33, 0.18), roughness=0.7), -2, -0.57, 1.5)
walls_right_dec_cork = RB(0.02, 0.54, 0.58, 0, 0, 0.004, 186, 140, 90, -2, -0.57, 1.5)
walls_right_dec_cork_flyer1 = RB(0.002, 0.16, 0.22, 0.12, 0.12, 0.025, 244, 238, 130, 4, -0.57, 1.5)
walls_right_dec_cork_flyer2 = RB(0.002, 0.2, 0.14, -0.1, 0.18, 0.025, 240, 110, 150, -8, -0.57, 1.5)
walls_right_dec_cork_flyer3 = RB(0.002, 0.14, 0.2, -0.12, -0.08, 0.025, 120, 200, 230, 10, -0.57, 1.5)
walls_right_dec_cork_flyer4 = RB(0.002, 0.18, 0.12, 0.1, -0.14, 0.025, 250, 250, 250, -5, -0.57, 1.5)
walls_right_dec_cork_ticket = RB(0.002, 0.1, 0.05, 0.0, 0.02, 0.027, 230, 70, 60, 20, -0.57, 1.5)
walls_right_dec_cork_pins_r = TM(CM(CY(0.012, 0.01, 0.12, 0.21, 0.027), 220, 40, 40), -2, -0.57, 1.5)
walls_right_dec_cork_pins_b = TM(CM(union([CY(0.012, 0.01, -0.14, 0.23, 0.027), CY(0.012, 0.01, -0.12, 0.0, 0.027), CY(0.012, 0.01, 0.1, -0.08, 0.027)]), 40, 90, 200), -2, -0.57, 1.5)
walls_right_dec_cork_pins_y = TM(CM(union([CY(0.012, 0.01, 0.05, -0.2, 0.027), CY(0.012, 0.01, 0.0, 0.03, 0.029), CY(0.012, 0.01, 0.16, 0.04, 0.027)]), 250, 214, 40), -2, -0.57, 1.5)

# ---- 6 wall clock stuck at 4:20 (y -0.55, z 2.35), tilt 7
def TK(i) = CY(0.011, 0.006, -0.15 * sin(2 * pi * i / 12), 0.15 * cos(2 * pi * i / 12), 0.046)
def HD(L, w, a, d0) = box(0.006, w, L, at=(-(d0 + 0.003), 0, L / 2)) | rot(a, 0, 0)
walls_right_dec_clock_rim = RY(0.22, 0.05, 0, 0, 0.0, 200, 50, 60, 7, -0.55, 2.35)
walls_right_dec_clock_face = RY(0.19, 0.045, 0, 0, 0.0, 244, 240, 228, 7, -0.55, 2.35)
walls_right_dec_clock_ticks = TM(CM(union([TK(i) for i in range(12)]), 30, 30, 30), 7, -0.55, 2.35)
walls_right_dec_clock_hour = TM(CM(HD(0.1, 0.02, 130, 0.049), 25, 25, 30), 7, -0.55, 2.35)
walls_right_dec_clock_min = TM(CM(HD(0.15, 0.014, 120, 0.056), 25, 25, 30), 7, -0.55, 2.35)
walls_right_dec_clock_cap = RY(0.018, 0.01, 0, 0, 0.062, 200, 50, 60, 7, -0.55, 2.35)

# ---- 7 headphones on a peg (y -0.08, z 1.55)
walls_right_dec_hp_peg = RY(0.012, 0.07, 0, 0.1, 0.0, 120, 120, 125, 0, -0.08, 1.5)
walls_right_dec_hp_band = TM(CM(torus(0.1, 0.012, segs=24, rings=8) | rot(0, 90, 0) | cut(box(0.2, 0.4, 0.3, at=(0, 0, -0.15))) | move(-0.03, 0, 0.0), 30, 30, 36), 5, -0.08, 1.5)
walls_right_dec_hp_cups = TM(CM(union([CY(0.045, 0.04, 0.1, -0.03, 0.012), CY(0.045, 0.04, -0.1, -0.03, 0.012)]), 40, 40, 48), 5, -0.08, 1.5)
walls_right_dec_hp_pads = TM(CM(union([CY(0.038, 0.012, 0.1, -0.03, 0.052), CY(0.038, 0.012, -0.1, -0.03, 0.052)]), 200, 60, 60), 5, -0.08, 1.5)

# ---- 8 pull-down world map (y 0.28..1.28, z 1.68..2.52), tilt -1.5
walls_right_dec_map_sheet = RB(0.002, 1.0, 0.85, 0, 0, 0.004, 52, 104, 168, -1.5, 0.78, 2.1)
walls_right_dec_map_na = RP([(0.18, 0.28), (0.4, 0.26), (0.42, 0.12), (0.32, 0.0), (0.22, 0.0), (0.14, 0.1), (0.1, 0.2)], 0.0055, 90, 160, 80, -1.5, 0.78, 2.1)
walls_right_dec_map_sa = RP([(0.22, -0.02), (0.32, -0.04), (0.28, -0.2), (0.2, -0.3), (0.16, -0.15)], 0.0055, 100, 170, 84, -1.5, 0.78, 2.1)
walls_right_dec_map_eu = RP([(-0.02, 0.28), (0.08, 0.26), (0.08, 0.14), (-0.02, 0.12), (-0.08, 0.2)], 0.0055, 96, 164, 80, -1.5, 0.78, 2.1)
walls_right_dec_map_af = RP([(0.0, 0.1), (0.08, 0.06), (0.06, -0.12), (-0.02, -0.22), (-0.1, -0.08), (-0.08, 0.06)], 0.0055, 210, 180, 100, -1.5, 0.78, 2.1)
walls_right_dec_map_as = RP([(-0.1, 0.26), (-0.3, 0.27), (-0.36, 0.12), (-0.28, 0.03), (-0.16, 0.05), (-0.1, 0.14)], 0.0055, 190, 190, 100, -1.5, 0.78, 2.1)
walls_right_dec_map_au = RP([(-0.3, -0.1), (-0.2, -0.08), (-0.18, -0.2), (-0.3, -0.22)], 0.0055, 220, 170, 90, -1.5, 0.78, 2.1)
walls_right_dec_map_legend = RB(0.002, 0.9, 0.05, 0, -0.38, 0.0055, 240, 236, 220, -1.5, 0.78, 2.1)
walls_right_dec_map_pins = TM(CM(union([CY(0.012, 0.008, 0.3, 0.1, 0.0065), CY(0.012, 0.008, -0.25, 0.14, 0.0065), CY(0.012, 0.008, 0.05, -0.05, 0.0065)]), 230, 50, 50), -1.5, 0.78, 2.1)
walls_right_dec_map_roller = TM(CM(cyl(0.025, 1.04, axis=y, at=(-0.04, 0, 0.45)), 235, 232, 220), -1.5, 0.78, 2.1)
walls_right_dec_map_caps = TM(CM(union([cyl(0.032, 0.025, axis=y, at=(-0.04, 0.52, 0.45)), cyl(0.032, 0.025, axis=y, at=(-0.04, -0.52, 0.45))]), 130, 80, 40), -1.5, 0.78, 2.1)
walls_right_dec_map_bar = TM(CM(cyl(0.014, 1.0, axis=y, at=(-0.02, 0, -0.43)), 130, 80, 40), -1.5, 0.78, 2.1)
walls_right_dec_map_cord = TM(CM(union([tube([(-0.02, 0.0, -0.43), (-0.03, 0.0, -0.6)], r=0.004), torus(0.018, 0.005, segs=16, rings=6) | rot(0, 90, 0) | move(-0.03, 0, -0.62)]), 235, 232, 220), -1.5, 0.78, 2.1)

# ---- 9 shelf of CDs, tapes and a boombox (y 1.4..2.4, top z 1.57)
walls_right_dec_shelf_board = box(0.16, 1.0, 0.03, at=(2.92, 1.9, 1.55)) | rot(0, 0, 0) | mat("wrd_shelf", color=(0.45, 0.3, 0.16), roughness=0.7)
walls_right_dec_shelf_brackets = union([box(0.14, 0.02, 0.02, at=(2.93, 1.55, 1.52)), box(0.02, 0.02, 0.14, at=(2.99, 1.55, 1.46)), box(0.14, 0.02, 0.02, at=(2.93, 2.25, 1.52)), box(0.02, 0.02, 0.14, at=(2.99, 2.25, 1.46))]) | mat("wrd_bracket", color=(0.1, 0.1, 0.12), metallic=0.6, roughness=0.4)
def CD(i, y0, c) = box(0.125, 0.011, 0.14, z0=0) | rot((rand(i, 3) - 0.5) * 3 + max(0, 1 - abs(i - 4)) * 14, 0, 0) | move(2.92, y0 + i * 0.0135, 1.565)
walls_right_dec_shelf_cd_a = union([CD(i, 1.45, 0) for i in range(0, 6)]) | mat("wrd_cd_a", color=(0.1, 0.1, 0.13), roughness=0.3)
walls_right_dec_shelf_cd_b = union([CD(i, 1.45, 0) for i in range(7, 10)]) | mat("wrd_cd_b", color=(0.7, 0.2, 0.3), roughness=0.3)
walls_right_dec_shelf_cd_c = union([CD(i, 1.45, 0) for i in range(11, 14)]) | mat("wrd_cd_c", color=(0.2, 0.5, 0.65), roughness=0.3)
walls_right_dec_shelf_cd_lean = box(0.125, 0.011, 0.14, z0=0) | rot(-24, 0, 0) | move(2.92, 1.67, 1.565) | mat("wrd_cd_d", color=(0.9, 0.75, 0.2), roughness=0.3)
def CS(i) = box(0.11, 0.07, 0.014, z0=0) | rot(0, 0, (rand(i, 5) - 0.5) * 14) | move(2.92, 1.88 + (rand(i, 6) - 0.5) * 0.012, 1.565 + i * 0.0145)
walls_right_dec_shelf_tapes_a = union([CS(i) for i in range(0, 5)]) | mat("wrd_tape_a", color=(0.2, 0.22, 0.25), roughness=0.4)
walls_right_dec_shelf_tapes_b = box(0.11, 0.07, 0.014, z0=0) | rot(0, 0, 9) | move(2.92, 1.89, 1.565 + 5 * 0.0145) | mat("wrd_tape_b", color=(0.9, 0.35, 0.2), roughness=0.4)
walls_right_dec_shelf_box = box(0.13, 0.3, 0.12, z0=0) | bevel(vertical, 0.015) | rot(0, 0, 3) | move(2.9, 2.18, 1.565) | mat("wrd_boombox", color=(0.55, 0.55, 0.58), roughness=0.5)
walls_right_dec_shelf_spk = union([CY(0.04, 0.012, 2.1, 1.625, 0.158), CY(0.04, 0.012, 2.26, 1.625, 0.158)]) | move(3.0, 0, 0) | mat("wrd_spk", color=(0.12, 0.12, 0.14), roughness=0.6)

# ---- 10 wall-mounted record (y 1.52, z 2.2)
walls_right_dec_rec_disc = RY(0.17, 0.008, 0, 0, 0.01, 20, 20, 24, 0, 1.52, 2.2)
walls_right_dec_rec_label = RY(0.055, 0.003, 0, 0, 0.0085, 214, 50, 56, 0, 1.52, 2.2)
walls_right_dec_rec_hook = RY(0.012, 0.012, 0, 0, 0.0, 200, 200, 205, 0, 1.52, 2.2)

# ---- 11 framed photo collage (y 1.82..2.28, z 1.9..2.3), tilt -4
walls_right_dec_col_frame = TM(FR(0.03, 0.46, 0.4, 0.03, 0, 0, 0.003) | mat("wrd_wood2", color=(0.15, 0.12, 0.1), roughness=0.6), -4, 2.05, 2.1)
walls_right_dec_col_back = RB(0.012, 0.4, 0.34, 0, 0, 0.004, 238, 230, 210, -4, 2.05, 2.1)
walls_right_dec_col_p1 = RB(0.002, 0.14, 0.1, -0.1, 0.08, 0.018, 90, 150, 200, -4, 2.05, 2.1)
walls_right_dec_col_p2 = RB(0.002, 0.1, 0.13, 0.08, 0.06, 0.018, 220, 120, 100, -4, 2.05, 2.1)
walls_right_dec_col_p3 = RB(0.002, 0.12, 0.09, 0.0, -0.09, 0.018, 120, 190, 120, -4, 2.05, 2.1)
walls_right_dec_col_p4 = RB(0.002, 0.08, 0.08, -0.14, -0.07, 0.018, 240, 210, 90, 12, 2.05, 2.1)
walls_right_dec_col_p5 = RB(0.002, 0.07, 0.09, 0.14, -0.08, 0.018, 180, 120, 190, -10, 2.05, 2.1)

# ---- 12 stickers
walls_right_dec_sticker_face = RY(0.045, 0.002, 0, 0, 0.005, 250, 220, 50, 0, 0.3, 1.5)
walls_right_dec_sticker_eyes = TM(CM(union([CY(0.007, 0.002, -0.015, 0.012, 0.0065), CY(0.007, 0.002, 0.015, 0.012, 0.0065)]), 20, 20, 20), 0, 0.3, 1.5)
walls_right_dec_sticker_rect = RB(0.002, 0.12, 0.06, 0, 0, 0.005, 60, 200, 120, 15, 1.35, 1.25)

# ---- 13 calendar with scribbles (y -0.02, z 2.15), tilt 4
walls_right_dec_cal_page = RB(0.003, 0.22, 0.3, 0, 0, 0.005, 246, 242, 230, 4, -0.02, 2.1)
walls_right_dec_cal_head = RB(0.003, 0.22, 0.09, 0, 0.105, 0.0055, 50, 130, 190, 4, -0.02, 2.1)
def DAY(i) = BX(0.002, 0.026, 0.026, -0.08 + (i % 5) * 0.04, 0.03 - floor(i / 5) * 0.04, 0.0085)
walls_right_dec_cal_days = TM(CM(union([DAY(i) for i in range(15)]), 226, 222, 208), 4, -0.02, 2.1)
walls_right_dec_cal_x = TM(CM(union([BX(0.002, 0.035, 0.004, -0.08, 0.03, 0.0095) | rot(45, 0, 0) | move(0, 0, 0), BX(0.002, 0.035, 0.004, -0.04, 0.03, 0.0095)]), 200, 40, 40), 4, -0.02, 2.1)
walls_right_dec_cal_ring = RY(0.012, 0.004, 0, 0.145, 0.0, 120, 120, 125, 4, -0.02, 2.1)

# ---- 14 lightning bolt sticker and star sticker
walls_right_dec_bolt = RP([(0.0, 0.1), (-0.05, 0.0), (-0.01, 0.0), (-0.04, -0.1), (0.05, 0.02), (0.01, 0.02), (0.04, 0.1)], 0.005, 252, 226, 40, 10, 0.55, 1.35)

# ---- 15 keep-out sign hanging below the corkboard, torn poster scrap, star sticker
walls_right_dec_sign_board = RB(0.006, 0.2, 0.07, 0, 0, 0.0, 214, 40, 52, 0, -0.35, 1.08)
walls_right_dec_sign_text = RB(0.002, 0.15, 0.02, 0, 0, 0.006, 250, 245, 235, 0, -0.35, 1.08)
walls_right_dec_sign_string = TM(CM(union([tube([(-0.002, 0.07, 0.035), (-0.002, 0.0, 0.14)], r=0.003), tube([(-0.002, -0.07, 0.035), (-0.002, 0.0, 0.14)], r=0.003)]), 230, 225, 210), 0, -0.35, 1.08)
walls_right_dec_scrap = RP([(-0.06, 0.07), (0.07, 0.06), (0.05, -0.02), (0.0, -0.07), (-0.07, -0.03)], 0.0095, 240, 232, 200, 12, -2.2, 1.6)
walls_right_dec_sticker_star = RP([(0.0, 0.05), (0.012, 0.016), (0.048, 0.015), (0.02, -0.007), (0.03, -0.04), (0.0, -0.02), (-0.03, -0.04), (-0.02, -0.007), (-0.048, 0.015), (-0.012, 0.016)], 0.005, 240, 90, 160, 20, 1.45, 1.22)
