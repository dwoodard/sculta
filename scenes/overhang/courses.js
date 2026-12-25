// The three districts and the Hot Rivet arena as data. Metres, x right, y up. `solids` are platforms given by their top edge.
// hooks: fixed by default. tram slides, wheel turns, sign swings, fragile drops after a grab, snap comes and goes on a timer.
const deck = (x0, x1, y, h = 0.5) => ({ x0, x1, y, h });
const ring = (x, y) => ({ kind: "fixed", x, y });
const tram = (x, y, sweep, period, phase = 0) => ({ kind: "tram", x, y, sweep, period, phase });
const wheel = (x, y, r, period) => [0, 1, 2, 3].map((i) => ({ kind: "wheel", x, y, r, period, phase: (i * Math.PI) / 2 }));
const sign = (x, y, len, period, phase = 0) => ({ kind: "sign", x, y, len, period, phase });
const fragile = (x, y) => ({ kind: "fragile", x, y });
const snap = (x, y, period, on, phase = 0) => ({ kind: "snap", x, y, period, on, phase });
const line = (x0, x1, y) => ({ kind: "line", x0, x1, y, v: 12 });
const awning = (x, y, v = 14) => ({ kind: "awning", x0: x - 1.5, x1: x + 1.5, y, v });
const vent = (x, y, h, period, on, phase = 0) => ({ x, y, h, period, on, phase });

export const COURSES = [
  {
    name: "Laundry Row", floor: -14, finish: 372, collapse: { speed: 4.6, delay: 9 }, ceiling: 15,
    story: ["Dispatch: Line crew, Laundry Row just lost a cable. That was no accident.", "Dispatch: Get to the anchor at the far end. Boots are heavy, so swing."],
    checkpoints: [{ x: 0, y: 0 }, { x: 57, y: 1 }, { x: 116, y: 0 }, { x: 178, y: 2 }, { x: 243, y: 1 }, { x: 306, y: 0 }],
    solids: [deck(-10, 9, 0), deck(20, 28, 0), deck(52, 62, 1), deck(110, 121, 0), deck(173, 183, 2), deck(236, 249, 1), deck(300, 312, 0), deck(366, 392, 1)],
    hooks: [ring(14.5, 8), ring(34, 8.5), ring(43, 9), ring(69, 9.5), ring(78, 10), ring(103, 8.5), ring(127, 8), ring(136, 9.5), ring(145, 10.5), ring(154, 9.5), ring(165, 10), ring(190, 10), ring(199, 11), ring(219, 10), ring(228, 9.5), ring(256, 9), ring(266, 10.5), ring(276, 9), ring(293, 9), ring(319, 8.5), ring(329, 10), ring(346, 10.5), ring(361, 9)],
    bouncers: [line(83, 90, 0.5), line(92, 99, 1.5), awning(159, 1), line(203, 209, 1), awning(213, 2), line(281, 288, 0), awning(337, 1), line(350, 356, 1)],
    vents: [],
  },
  {
    name: "The Tramworks", floor: -14, finish: 384, collapse: { speed: 4.7, delay: 9 }, ceiling: 17,
    story: ["Dispatch: They cut the Tramworks too. The cars are still running.", "Dispatch: Those cuts are clean. Whoever this is learned the trade from us."],
    checkpoints: [{ x: 0, y: 0 }, { x: 60, y: 0 }, { x: 122, y: 1 }, { x: 188, y: 1 }, { x: 262, y: 0 }, { x: 322, y: 2 }],
    solids: [deck(-10, 8, 0), deck(54, 65, 0), deck(117, 128, 1), deck(182, 194, 1), deck(256, 268, 0), deck(316, 328, 2), deck(378, 404, 0)],
    hooks: [tram(17, 8.5, 4, 6), ring(28, 9), tram(38, 9, 4, 6, 1.6), ring(49, 8.5), ...wheel(74, 8, 4.2, 9), ring(86, 9.5), ...wheel(98, 9, 4.2, -9), ring(110, 9),
      sign(134, 8, 5, 3.4), sign(144, 9, 5, 3.4, 1.4), ring(154, 9.5), sign(164, 9, 5, 3.4, 0.7), ring(175, 9), tram(204, 9.5, 5, 7), ...wheel(218, 9, 4.2, 9), sign(231, 9.5, 5, 3.4), tram(243, 9, 4, 6, 1), ring(251, 8.5), ...wheel(279, 8.5, 4.2, -8), tram(294, 10, 5, 6), ring(309, 10.5), sign(335, 9.5, 5, 3.2), ...wheel(348, 9, 4.2, 8), tram(362, 9.5, 4, 5, 2), ring(373, 8.5)],
    bouncers: [awning(33, 0), line(158, 164, 0), line(208, 214, 0), awning(301, 1), line(354, 359, 0)],
    vents: [],
  },
  {
    name: "The Last Anchor", floor: -14, finish: 398, collapse: { speed: 4.8, delay: 9 }, ceiling: 18,
    story: ["Voice: Turn back, crew. You know me. I trained every one of you.", "Voice: The island is sinking. If the city stays tied to it, everyone goes down. I'm cutting you free."],
    checkpoints: [{ x: 0, y: 0 }, { x: 62, y: 2 }, { x: 126, y: 0 }, { x: 192, y: 3 }, { x: 270, y: 1 }, { x: 334, y: 3 }],
    solids: [deck(-10, 8, 0), deck(57, 67, 2), deck(121, 132, 0), deck(186, 198, 3), deck(264, 277, 1), deck(328, 341, 3), deck(392, 418, 2)],
    hooks: [fragile(14, 8), fragile(24, 9), ring(33, 9.5), fragile(43, 10), fragile(52, 10), snap(74, 9.5, 4, 2.8), snap(83, 10, 4, 2.8, 1.2), ring(92, 10), snap(101, 10, 4, 2.8, 2.4), ring(112, 9),
      fragile(138, 9), ring(157, 11), snap(166, 11, 4, 2.8), fragile(177, 11), fragile(204, 11.5), snap(213, 12, 4, 2.8, 1), ring(231, 12), fragile(240, 11.5), snap(249, 11, 4, 2.8, 2), ring(259, 10), fragile(284, 9.5), fragile(293, 10.5), ring(311, 11), snap(321, 11, 4, 2.8), ring(347, 11), snap(352, 11.5, 4, 2.6), fragile(357, 12), snap(366, 12, 4, 2.6, 2), ring(376, 11.5), fragile(386, 10.5)],
    bouncers: [awning(106, 0), line(217, 223, 2)],
    vents: [vent(146, -2, 9, 3, 1.9), vent(150, -2, 9, 3, 1.9, 1.5), vent(226, 0, 9, 3, 1.9), vent(300, -1, 9, 3, 1.9), vent(304, -1, 9, 3, 1.9, 1.5)],
  },
  {
    name: "The Rivet Yard", arena: true, floor: -9, finish: Infinity, ceiling: 17, half: 21,
    story: ["Dispatch: Some joker left live rivets in the yard.", "Dispatch: If you're holding one, hook someone and pass it on."],
    checkpoints: [{ x: -7, y: 0 }, { x: 7, y: 0 }, { x: -16, y: 4 }, { x: 16, y: 4 }, { x: -2, y: 7.5 }, { x: 2, y: 7.5 }],   // one spawn each
    solids: [deck(-9, 9, 0), deck(-19, -13, 4), deck(13, 19, 4), deck(-4, 4, 7.5)],
    hooks: [ring(-16, 12.5), ring(16, 12.5), ring(-8.5, 9), ring(8.5, 9), ring(0, 14), ring(-11, 14), ring(11, 14)],
    bouncers: [awning(-11, -1, 17), awning(11, -1, 17)],
    vents: [],
  },
];
