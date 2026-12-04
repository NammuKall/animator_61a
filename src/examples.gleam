//// The drawings that a browser with no saved library starts with: each one's
//// name and source.

pub const all = [
  #(
    "little prince",
    "fn draw(shape_slider: Int) -> List(Path) {
  list.flatten([sky(), planet(), rose(), prince(shape_slider), fox(shape_slider)])
}

fn sky() -> List(Path) {
  [
    star(Point(-320, -300), 0),
    star(Point(-160, -340), 1),
    star(Point(40, -320), 0),
    star(Point(260, -280), 2),
    star(Point(360, -80), 1),
    star(Point(-300, 20), 2),
  ]
}

fn star(p: Point, t: Int) -> Path {
  ink(Circle(p, 3), Color(230, 220, 190), t, t + 3, 2)
}

fn planet() -> List(Path) {
  let sand = Color(196, 170, 120)
  [
    ink(Arc(Point(-50, 255), 110, 200, 340), sand, 0, 10, 4),
    ink(Arc(Point(-90, 175), 16, 20, 160), sand, 4, 10, 2),
  ]
}

fn rose() -> List(Path) {
  let red = Color(214, 64, 58)
  let leaf = Color(118, 186, 108)
  [
    ink(Line(Point(-155, 155), Point(-155, 78)), leaf, 4, 12, 3),
    ink(Cubic(Point(-155, 118), Point(-196, 100), Point(-178, 78), Point(-155, 108)), leaf, 6, 14, 2),
    ink(Circle(Point(-155, 58), 16), red, 8, 16, 3),
    ink(Circle(Point(-155, 58), 6), Color(236, 196, 84), 10, 16, 2),
  ]
}

fn prince(lift: Int) -> List(Path) {
  let skin = Color(240, 220, 196)
  let gold = Color(236, 196, 84)
  let green = Color(118, 186, 108)
  let red = Color(214, 64, 58)
  let boot = Color(186, 140, 88)
  [
    ink(Circle(Point(-50, -170), 42), skin, 4, 14, 3),
    ink(Line(Point(-72, -198), Point(-86, -246)), gold, 6, 14, 3),
    ink(Line(Point(-54, -208), Point(-50, -258)), gold, 6, 14, 3),
    ink(Line(Point(-34, -202), Point(-20, -248)), gold, 6, 14, 3),
    ink(Line(Point(-24, -186), Point(-4, -214)), gold, 7, 14, 3),
    ink(Quad(Point(-68, -176), Point(-58, -190), Point(-46, -176)), skin, 10, 16, 2),
    ink(Quad(Point(-40, -176), Point(-30, -190), Point(-18, -176)), skin, 10, 16, 2),
    ink(Quad(Point(-62, -154), Point(-50, -142), Point(-36, -154)), skin, 12, 18, 2),
    ink(Line(Point(-86, -136), Point(-104, 36)), green, 8, 18, 4),
    ink(Line(Point(-14, -136), Point(4, 36)), green, 8, 18, 4),
    ink(Line(Point(-104, 36), Point(4, 36)), green, 12, 20, 4),
    ink(Line(Point(-96, -36), Point(-4, -36)), gold, 14, 20, 3),
    ink(Circle(Point(-50, -36), 5), gold, 16, 22, 2),
    ink(Ellipse(Point(-74, -128), 16, 10), red, 10, 18, 3),
    ink(Ellipse(Point(-26, -128), 16, 10), red, 10, 18, 3),
    ink(Circle(Point(-50, -128), 6), red, 12, 18, 3),
    ink(Curve([Point(-50, -120), Point(-10, -70), Point(16, -16)]), red, 14, 24, 3),
    ink(Curve([Point(-50, -120), Point(24, -50), Point(48, -16 - lift)]), red, 14, 24, 3),
    ink(Line(Point(-86, -112), Point(-124, -48)), green, 12, 22, 4),
    ink(Circle(Point(-130, -42), 9), skin, 16, 24, 3),
    ink(Line(Point(-14, -112), Point(36, -24)), green, 12, 22, 4),
    ink(Circle(Point(42, -18), 9), skin, 16, 24, 3),
    ink(Line(Point(-74, 36), Point(-82, 142)), green, 16, 26, 4),
    ink(Line(Point(-26, 36), Point(-18, 142)), green, 16, 26, 4),
    ink(Ellipse(Point(-84, 150), 18, 8), boot, 22, 30, 3),
    ink(Ellipse(Point(-16, 150), 18, 8), boot, 22, 30, 3),
  ]
}

fn fox(lift: Int) -> List(Path) {
  let fur = Color(224, 122, 48)
  let chest = Color(240, 206, 160)
  let nose = Color(240, 220, 196)
  [
    ink(Ellipse(Point(160, 86), 66, 36), fur, 6, 16, 4),
    ink(Circle(Point(82, 24), 28), fur, 8, 16, 3),
    ink(Curve([Point(62, 8), Point(52, -34), Point(78, 4)]), fur, 10, 18, 3),
    ink(Curve([Point(90, 2), Point(108, -40), Point(114, 14)]), fur, 10, 18, 3),
    ink(Curve([Point(60, 34), Point(40, 42), Point(58, 50)]), fur, 12, 18, 2),
    ink(Circle(Point(42, 44), 3), nose, 14, 18, 2),
    ink(Quad(Point(74, 16), Point(82, 4), Point(92, 16)), nose, 12, 18, 2),
    ink(Line(Point(74, 108), Point(54, 132)), fur, 16, 24, 3),
    ink(Line(Point(104, 114), Point(92, 136)), fur, 16, 24, 3),
    ink(Curve([Point(208, 70), Point(272, 8 - lift / 2), Point(248, -58 - lift / 2)]), fur, 12, 26, 5),
    ink(Curve([Point(248, -58 - lift / 2), Point(220, -78 - lift / 3), Point(206, -42)]), chest, 18, 28, 3),
  ]
}

fn ink(shape: Shape, color: Color, t0: Int, t1: Int, w: Int) -> Path {
  Path(Paint(shape, color), t0, t1, w)
}
",
  ),
  #(
    "astronaut",
    "fn draw(shape_slider: Int) -> List(Path) {
  list.flatten([sky(), rocky(), crew(16 - shape_slider * 2)])
}

fn sky() -> List(Path) {
  [
    star(Point(-380, -320), 0),
    star(Point(-200, -350), 1),
    star(Point(20, -330), 0),
    star(Point(280, -300), 2),
    star(Point(410, -150), 1),
    star(Point(-340, 30), 2),
    star(Point(370, 90), 0),
    star(Point(-140, 310), 1),
  ]
}

fn star(p: Point, t: Int) -> Path {
  ink(Circle(p, 3), Color(214, 206, 190), t, t + 3, 2)
}

fn rocky() -> List(Path) {
  let shell = Color(176, 146, 108)
  let crack = Color(96, 74, 54)
  let lit = Color(214, 190, 154)
  [
    ink(Ellipse(Point(248, 128), 64, 48), shell, 2, 12, 6),
    ink(Ngon(Point(248, 124), 28, 5, -18), crack, 6, 14, 2),
    ink(Quad(Point(228, 112), Point(248, 150), Point(272, 116)), crack, 8, 14, 2),
    ink(Curve([Point(206, 148), Point(168, 176), Point(150, 214)]), shell, 8, 16, 5),
    ink(Ellipse(Point(148, 220), 11, 7), shell, 12, 16, 4),
    ink(Curve([Point(228, 170), Point(210, 214), Point(196, 242)]), shell, 10, 18, 5),
    ink(Ellipse(Point(194, 248), 11, 7), shell, 14, 18, 4),
    ink(Curve([Point(270, 170), Point(292, 214), Point(304, 240)]), shell, 10, 18, 5),
    ink(Ellipse(Point(308, 246), 11, 7), shell, 14, 18, 4),
    ink(Curve([Point(294, 142), Point(334, 156), Point(352, 186)]), shell, 12, 20, 5),
    ink(Ellipse(Point(356, 190), 11, 7), shell, 16, 20, 4),
    ink(Curve([Point(270, 96), Point(304, 64), Point(322, 84)]), lit, 14, 22, 4),
    ink(Ellipse(Point(326, 86), 8, 6), lit, 18, 22, 3),
  ]
}

fn crew(wave: Int) -> List(Path) {
  let suit = Color(236, 228, 214)
  let gold = Color(212, 164, 72)
  let glass = Color(190, 220, 222)
  let pack = Color(86, 72, 58)
  let boot = Color(54, 48, 42)
  [
    ink(Ellipse(Point(-132, -28), 24, 40), pack, 4, 14, 5),
    ink(Ellipse(Point(-132, -28), 11, 22), gold, 10, 18, 2),
    ink(Arc(Point(0, -6), 80, 190, 350), suit, 6, 16, 6),
    ink(Quad(Point(-78, -4), Point(-88, 58), Point(-54, 118)), suit, 12, 22, 6),
    ink(Quad(Point(78, -4), Point(88, 58), Point(54, 118)), suit, 12, 22, 6),
    ink(Quad(Point(-54, 118), Point(0, 136), Point(54, 118)), suit, 16, 24, 6),
    ink(Ellipse(Point(0, -170), 68, 64), suit, 8, 20, 6),
    ink(Ellipse(Point(0, -96), 28, 11), suit, 14, 20, 4),
    ink(Line(Point(0, -106), Point(0, -6)), suit, 14, 20, 6),
    ink(Ellipse(Point(0, -174), 40, 32), gold, 16, 26, 4),
    ink(EllipseArc(Point(-14, -186), 16, 9, 210, 330), glass, 20, 28, 3),
    ink(Line(Point(10, -234), Point(24, -272)), gold, 18, 26, 3),
    ink(Circle(Point(26, -278), 5), gold, 22, 28, 3),
    ink(Ellipse(Point(0, 18), 26, 22), gold, 18, 26, 3),
    ink(Circle(Point(0, 16), 6), Color(232, 122, 64), 22, 28, 3),
    ink(Circle(Point(-14, 32), 3), gold, 22, 28, 2),
    ink(Circle(Point(14, 32), 3), gold, 22, 28, 2),
    ink(Cubic(Point(-74, 6), Point(-124, 20), Point(-156, 52), Point(-146, 82)), suit, 18, 30, 6),
    ink(Ellipse(Point(-152, 90), 15, 12), suit, 26, 32, 4),
    ink(Cubic(Point(74, 6), Point(124, 12), Point(158, wave + 40), Point(148, wave)), suit, 20, 34, 6),
    ink(Ellipse(Point(158, wave + 6), 15, 12), suit, 28, 36, 4),
    ink(Quad(Point(-22, 120), Point(-44, 172), Point(-34, 208)), suit, 26, 38, 6),
    ink(Quad(Point(22, 120), Point(44, 172), Point(34, 208)), suit, 26, 38, 6),
    ink(Ellipse(Point(-38, 216), 26, 10), boot, 34, 42, 5),
    ink(Ellipse(Point(38, 216), 26, 10), boot, 34, 42, 5),
  ]
}

fn ink(shape: Shape, color: Color, t0: Int, t1: Int, w: Int) -> Path {
  Path(Paint(shape, color), t0, t1, w)
}
",
  ),
  #(
    "fan",
    "fn draw(shape_slider: Int) -> List(Path) {
  fan(30, Point(-200, -200))
}

fn fan(n: Int, start: Point) -> List(Path) {
  case n > 0 {
    True -> [Path(Line(start, Point(n * 10, 200)), 0, 30, 3), ..fan(n - 1, start)]
    False -> []
  }
}
",
  ),
  #(
    "square_spiral",
    "fn draw(shape_slider: Int) -> List(Path) {
  let turns = 20 + shape_slider / 4
  spiral(Point(0, 0), Point(1, 0), 0, turns)
}

fn spiral(p: Point, d: Point, i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let len = { i / 2 + 1 } * 24
      let q = Point(p.x + d.x * len, p.y + d.y * len)
      [
        Path(Line(p, q), i * 3, i * 3 + 3, 3),
        ..spiral(q, Point(0 - d.y, d.x), i + 1, n)
      ]
    }
  }
}
",
  ),
  #(
    "string_art",
    "fn draw(shape_slider: Int) -> List(Path) {
  let n = 8 + shape_slider / 10
  list.flatten([
    quadrant(1, 1, n, 0),
    quadrant(-1, 1, n, n + 1),
    quadrant(-1, -1, n, { n + 1 } * 2),
    quadrant(1, -1, n, { n + 1 } * 3),
  ])
}

fn quadrant(sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  strings(0, sx, sy, n, base)
}

fn strings(i: Int, sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  case i > n {
    True -> []
    False -> {
      let a = Point(sx * 420 * i / n, 0)
      let b = Point(0, sy * 420 * { n - i } / n)
      let t = { base + i } * 2
      [Path(Line(a, b), t, t + 8, 2), ..strings(i + 1, sx, sy, n, base)]
    }
  }
}
",
  ),
  #(
    "tree",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 4 + shape_slider / 20
  branch(Point(0, 420), Point(0, -220), 0, depth)
}

fn branch(p: Point, d: Point, level: Int, depth: Int) -> List(Path) {
  case level == depth {
    True -> []
    False -> {
      let q = Point(p.x + d.x, p.y + d.y)
      let left = Point({ d.x - d.y } / 2, { d.y + d.x } / 2)
      let right = Point({ d.x + d.y } / 2, { d.y - d.x } / 2)
      [
        Path(Line(p, q), level * 4, level * 4 + 4, depth - level),
        ..list.append(
          branch(q, left, level + 1, depth),
          branch(q, right, level + 1, depth),
        )
      ]
    }
  }
}
",
  ),
]
