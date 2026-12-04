//// The drawing Path types produced by the evaluator and rendered by the
//// animator.
////
//// The canvas maps a 1000-wide box centred on the origin onto its full size, and
//// x, y, and thickness are all in those units.

/// A point in world coordinates.
pub type Point {
  Point(x: Float, y: Float)
}

/// A stroke color. Each channel is in 0..255.
pub type Color {
  Color(r: Float, g: Float, b: Float)
}

pub type Shape {
  Line(start: Point, end: Point)
  // A full circle. Radius is in the same units as Point.
  Circle(center: Point, radius: Float)
  // Part of a circle. Angles are degrees clockwise from the right, so 90 is
  // downward, matching a canvas whose y grows downward.
  Arc(center: Point, radius: Float, start_deg: Float, end_deg: Float)
  // A full oval. rx and ry are the horizontal and vertical radii.
  Ellipse(center: Point, rx: Float, ry: Float)
  // Part of an oval, using the same angles as Arc.
  EllipseArc(
    center: Point,
    rx: Float,
    ry: Float,
    start_deg: Float,
    end_deg: Float,
  )
  // A bend with one control point.
  Quad(start: Point, control: Point, end: Point)
  // A bend with two control points.
  Cubic(start: Point, c1: Point, c2: Point, end: Point)
  // A smooth open curve that passes through every point, in order.
  Curve(points: List(Point))
  // A regular polygon. turn rotates it, in degrees.
  Ngon(center: Point, radius: Float, sides: Int, turn: Float)
  // A closed outline through these points, in order.
  Poly(points: List(Point))
  // The same shape, stroked in color instead of the app's palette.
  Paint(shape: Shape, color: Color)
}

pub type Path {
  // start and end are the times (in tenths of a second) between which the path is
  // drawn: the reveal runs linearly from nothing at start to the complete shape at
  // end. A path with end <= start appears complete the moment it starts.
  Path(shape: Shape, start: Float, end: Float, thickness: Float)
}
