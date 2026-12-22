# Halcyon: build prompt

Model a long, low, red capsule-style sport motorcycle as a multi-part Sculta scene. Meters, Z-up, +X forward, wheels on the ground at z=0, centered on y=0, left/right mirror-symmetric. Overall about 2.45 m long, 0.65 m wide at the rear tire, 1.20 m tall at the top of the windscreen. It reads as one smooth, glossy red shell with the mechanics hidden, sitting on two very fat black tires whose centers are fully covered by domed red hub covers.

## 1. Silhouette and proportions
1. Wheelbase 1.74 m, wheel radius 0.34 m. Front axle x=+0.87, rear axle x=-0.87.
2. Side view: a low wedge. The front fairing top sits at about z=0.80, the seat dips to about z=0.70, and the tail rises to the highest body point at about z=1.16 just behind the seat back.
3. The windscreen is the tallest element, peaking at about z=1.18 above the handlebar.
4. Plan view: narrow at the nose (about 0.40 m), widest at the rear tire (about 0.62 m), pinched at the seat (about 0.44 m).
5. Every body edge is softly rounded (bevel radius 3-5 cm). No sharp creases except the stepped tank panels.

## 2. Wheels
1. Tires: very fat, smooth, rounded-shoulder black rubber with no visible tread from the side. The front is about 0.30 m wide and the rear about 0.40 m, so the rear is clearly fatter.
2. Hub covers: one large red dome on each face of each wheel. The dome covers nearly the whole wheel face, out to about 0.275 m radius, so only a black tire band of about 6 cm shows around it. The face bulges gently outward toward the center.
3. Rim ring: a thin polished-silver ring where the dome meets the tire.
4. Rear hub detail, outer faces only: a round silver cap of about 11 cm diameter, set above and slightly forward of the axle, and a small red button-pod below it.
5. No spokes, discs, chain or visible axle.

## 3. Front fairing (nose)
1. A deep, closed red block from x=+0.18 to x=+1.22 that wraps over the top half of the front wheel. Its sides drop to about axle height (z≈0.40), so the lower half of the wheel shows beneath.
2. The nose front is a rounded vertical face from z≈0.48 to z≈0.74. A single round headlight is centered low on it.
3. In plan, the side panels taper inward toward the nose: full width at the rear, about 0.40 m at the tip.
4. Panel lines: one horizontal crease along each flank at about z=0.62, and a vertical seam where the fairing meets the mid body.
5. The wheel well is cut inside with clearance, so the tire never touches the shell.
6. A small amber marker lamp sits at each rear-top corner of the fairing, near x=+0.23, z=0.77.

## 4. Tank and handlebar (under the windscreen)
1. A stepped, angular red tank sits on top of the fairing from x≈+0.30 to x≈+0.95, sloping down toward the nose.
2. On it sits a narrower raised center ridge (about 0.14 m wide) with flat facets, like layered armor plates.
3. The handlebar is a straight dark-metal bar across the bike at x≈+0.44, z≈1.0. It passes through the windscreen, with fat black rubber grips sticking out beyond the screen's sides to about y=±0.39.

## 5. Windscreen
1. Tall, clear, slightly blue-tinted, highly transparent.
2. It rises from the front edge of the fairing (x≈+1.10, z≈0.74) in a steep curve back to a peak at about x≈+0.48, z≈1.18, then drops almost vertically behind the handlebar.
3. Its sides wrap down onto the fairing flanks, and it narrows toward the front in plan.
4. The top edge has a soft wave: a low dip in the middle and a higher curl at each side, as on a race fairing.

## 6. Mid body and seat tub
1. Behind the fairing, the body forms a tub that holds the seat. Its red side walls rise to about z=0.70 and slope down slightly toward the rear.
2. Lower body: an angular belly flowing from under the fairing back to the swingarm, with a chamfered front underside. A dark gunmetal skid plate runs beneath it.
3. On each lower flank:
   - a large round silver engine cover (about 17 cm diameter) with a single slot across it, near x≈-0.28, z≈0.40
   - a small round red pod ahead of and below it, near x≈-0.02, z≈0.32
   - a chrome grab ring (about 9 cm diameter) at the front of the seat area, near x≈+0.10, z≈0.55

## 7. Seat
1. A black, slightly glossy bucket seat. The low seat pan runs from x≈+0.20 to x≈-0.35 at about z=0.70.
2. A tall backrest rises from x≈-0.38 to a top at about x≈-0.55, z≈1.06, leaning back about 20 degrees.
3. Cushion seams: two cross seams on the pan and one across the backrest.
4. The backrest nests into the front curve of the tail, so the tail wraps around it like a cockpit hood.

## 8. Tail
1. A tall, rounded red hump from x≈-0.46 to x≈-1.18. It rises steeply from behind the seat to its top (z≈1.16 at x≈-0.68), then rolls down over the rear wheel to about z≈0.55 at the back.
2. It is wide enough to enclose the rear tire's top, with the wheel well cut inside.
3. A small amber dome lamp sits on top of the hump, centered.
4. A horizontal red tail-light bar sits on the rear face.

## 9. Swingarm
1. On each side, outboard of the rear tire, there is a chunky, boxy, stepped arm made of three blocky segments. Each segment is slightly smaller and lower than the one before as it runs from the body (x≈-0.45, z≈0.48) back and down to the rear hub center.
2. The segments look like segmented armor, with rounded edges and visible seams between them.
3. The last segment ends over the hub dome.

## 10. Materials
| Part | Finish |
|---|---|
| Body, hubs, tank, swingarm, tail | Glossy candy red (sRGB 0.85, 0.12, 0.06), light metallic 0.3, roughness 0.2 |
| Tires | Matte black rubber |
| Seat | Black vinyl, roughness 0.7 |
| Grips | Matte black |
| Rim rings, engine covers, grab rings, hub caps | Polished chrome |
| Skid plate, handlebar | Dark gunmetal |
| Windscreen | Clear glass, alpha about 0.3, transmission 0.8 |
| Lamps | Emissive: white headlight, amber markers and top lamp, red tail bar |

## 11. Decals (not modeled)
The original artwork carries sponsor and insignia stickers:
- a star roundel on the fairing flank
- brand name plates below it
- a triangle emblem and a round badge on the front hub cover
- small stickers near the front wheel

Leave them out of the geometry. If you want them later, add them as decal slots on those flat panels.

## 12. Build rules
1. Each named part is watertight. Use `strict` and export with `--scene`.
2. No part touches a tire. Leave at least 2 cm of clearance in the wheel wells.
3. Check the side, front, top and iso views against the proportions above before exporting.
