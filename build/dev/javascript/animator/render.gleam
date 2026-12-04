//// Convert each shape into a list of points called a RenderPath.

import gleam/float
import gleam/int
import gleam/list
import gleam/string
import shape.{
  type Color, type Path, type Point, type Shape, Arc, Circle, Color, Cubic, Curve,
  Ellipse, EllipseArc, Line, Ngon, Paint, Point, Poly, Quad,
}

/// One path as canvas.mjs setDrawing consumes it (field by field): the
/// polyline, stroke colour/width, and the start and end times (in tenths of a second)
/// between which the reveal runs — so the renderer's clock needs no shape
/// knowledge.
pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

// ── The canvas (canvas.mjs) ───────────────────────────────────────────────────

/// Replace the drawing being animated in the page's
/// `<canvas id="animation-canvas">` element. If that element doesn't appear within
/// about 10 seconds, this logs an error to the browser console. This keeps the
/// current time, so a drawing that replaces a finished one appears complete. To
/// animate it from the start, also call reset_clock.
@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

/// Set the animation's speed, as a multiple of its normal speed: 1.0 is normal and
/// is where it starts, 0.0 pauses, and a negative rate plays it backward.
/// Time stops at the start of the drawing and when its last path finishes, so
/// playing a finished drawing again takes a call to reset_clock.
@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

/// Jump the animation back to its start, where the canvas is empty.
@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

pub fn render_path(path: Path, color: String) -> RenderPath {
  let #(points, stroke) = render_shape(path.shape, color)
  RenderPath(points, path.thickness, stroke, path.start, path.end)
}

fn render_shape(shape: Shape, fallback: String) -> #(List(Point), String) {
  case shape {
    Line(a, b) -> #([a, b], fallback)
    Circle(center, radius) -> #(
      ellipse_points(center, radius, radius, 0.0, 360.0),
      fallback,
    )
    Arc(center, radius, start_deg, end_deg) -> #(
      ellipse_points(center, radius, radius, start_deg, end_deg),
      fallback,
    )
    Ellipse(center, rx, ry) -> #(
      ellipse_points(center, rx, ry, 0.0, 360.0),
      fallback,
    )
    EllipseArc(center, rx, ry, start_deg, end_deg) -> #(
      ellipse_points(center, rx, ry, start_deg, end_deg),
      fallback,
    )
    Quad(start, control, end) -> #(quad_points(start, control, end), fallback)
    Cubic(start, c1, c2, end) -> #(
      cubic_points(start, c1, c2, end),
      fallback,
    )
    Curve(points) -> #(smooth_points(points), fallback)
    Ngon(center, radius, sides, turn) -> #(
      ngon_points(center, radius, sides, turn),
      fallback,
    )
    Poly(points) -> #(close_poly(points), fallback)
    Paint(inner, color) -> {
      let #(points, _) = render_shape(inner, fallback)
      #(points, rgb(color))
    }
  }
}

fn close_poly(points: List(Point)) -> List(Point) {
  case points {
    [] -> []
    [first, ..] -> list.append(points, [first])
  }
}

// Sample clockwise on a y-down canvas: 0° is to the right and 90° is down.
fn ellipse_points(
  center: Point,
  rx: Float,
  ry: Float,
  start_deg: Float,
  end_deg: Float,
) -> List(Point) {
  let sweep = end_deg -. start_deg
  let rx = float.absolute_value(rx)
  let ry = float.absolute_value(ry)
  case rx <=. 0.0 || ry <=. 0.0 || sweep == 0.0 {
    True -> []
    False -> {
      let steps = float.round(float.absolute_value(sweep) /. 6.0)
      let steps = case steps < 8 {
        True -> 8
        False ->
          case steps > 96 {
            True -> 96
            False -> steps
          }
      }
      sample_ellipse(center, rx, ry, start_deg, sweep, steps, 0)
    }
  }
}

fn sample_ellipse(
  center: Point,
  rx: Float,
  ry: Float,
  start_deg: Float,
  sweep: Float,
  steps: Int,
  i: Int,
) -> List(Point) {
  case i > steps {
    True -> []
    False -> {
      let deg =
        start_deg +. sweep *. int.to_float(i) /. int.to_float(steps)
      let rad = deg *. 3.141592653589793 /. 180.0
      let point =
        Point(
          center.x +. rx *. cosine(rad),
          center.y +. ry *. sine(rad),
        )
      [
        point,
        ..sample_ellipse(center, rx, ry, start_deg, sweep, steps, i + 1)
      ]
    }
  }
}

fn quad_points(start: Point, control: Point, end: Point) -> List(Point) {
  sample_quad(start, control, end, 16, 0)
}

fn sample_quad(
  start: Point,
  control: Point,
  end: Point,
  steps: Int,
  i: Int,
) -> List(Point) {
  case i > steps {
    True -> []
    False -> {
      let t = int.to_float(i) /. int.to_float(steps)
      let u = 1.0 -. t
      [
        Point(
          u *. u *. start.x +. 2.0 *. u *. t *. control.x +. t *. t *. end.x,
          u *. u *. start.y +. 2.0 *. u *. t *. control.y +. t *. t *. end.y,
        ),
        ..sample_quad(start, control, end, steps, i + 1)
      ]
    }
  }
}

fn cubic_points(start: Point, c1: Point, c2: Point, end: Point) -> List(Point) {
  sample_cubic(start, c1, c2, end, 20, 0)
}

fn sample_cubic(
  start: Point,
  c1: Point,
  c2: Point,
  end: Point,
  steps: Int,
  i: Int,
) -> List(Point) {
  case i > steps {
    True -> []
    False -> {
      let t = int.to_float(i) /. int.to_float(steps)
      let u = 1.0 -. t
      let uu = u *. u
      let tt = t *. t
      [
        Point(
          uu *. u *. start.x
            +. 3.0 *. uu *. t *. c1.x
            +. 3.0 *. u *. tt *. c2.x
            +. tt *. t *. end.x,
          uu *. u *. start.y
            +. 3.0 *. uu *. t *. c1.y
            +. 3.0 *. u *. tt *. c2.y
            +. tt *. t *. end.y,
        ),
        ..sample_cubic(start, c1, c2, end, steps, i + 1)
      ]
    }
  }
}

fn ngon_points(
  center: Point,
  radius: Float,
  sides: Int,
  turn: Float,
) -> List(Point) {
  let radius = float.absolute_value(radius)
  case sides < 3 || radius <=. 0.0 {
    True -> []
    False -> sample_ngon(center, radius, sides, turn, 0)
  }
}

fn sample_ngon(
  center: Point,
  radius: Float,
  sides: Int,
  turn: Float,
  i: Int,
) -> List(Point) {
  case i > sides {
    True -> []
    False -> {
      let deg = turn +. 360.0 *. int.to_float(i) /. int.to_float(sides)
      let rad = deg *. 3.141592653589793 /. 180.0
      [
        Point(
          center.x +. radius *. cosine(rad),
          center.y +. radius *. sine(rad),
        ),
        ..sample_ngon(center, radius, sides, turn, i + 1)
      ]
    }
  }
}

// An open Catmull-Rom spline. The first and last points are repeated so the
// curve starts on the first point and ends on the last.
fn smooth_points(points: List(Point)) -> List(Point) {
  case points {
    [] -> []
    [only] -> [only]
    [a, b] -> [a, b]
    _ -> {
      let padded = case points {
        [first, ..rest] -> [first, ..list.append(points, last_of(rest, first))]
        _ -> points
      }
      smooth_from(padded, False)
    }
  }
}

fn last_of(points: List(Point), previous: Point) -> List(Point) {
  case points {
    [] -> [previous]
    [only] -> [only]
    [_, ..rest] -> last_of(rest, previous)
  }
}

fn smooth_from(points: List(Point), skip_first: Bool) -> List(Point) {
  case points {
    [p0, p1, p2, p3, ..rest] ->
      list.append(
        catmull(p0, p1, p2, p3, 8, case skip_first {
          True -> 1
          False -> 0
        }),
        smooth_from([p1, p2, p3, ..rest], True),
      )
    _ -> []
  }
}

fn catmull(
  p0: Point,
  p1: Point,
  p2: Point,
  p3: Point,
  steps: Int,
  i: Int,
) -> List(Point) {
  case i > steps {
    True -> []
    False -> {
      let t = int.to_float(i) /. int.to_float(steps)
      let t2 = t *. t
      let t3 = t2 *. t
      [
        Point(
          0.5 *. {
            2.0 *. p1.x
            +. { p2.x -. p0.x } *. t
            +. { 2.0 *. p0.x -. 5.0 *. p1.x +. 4.0 *. p2.x -. p3.x } *. t2
            +. { 3.0 *. p1.x -. p0.x -. 3.0 *. p2.x +. p3.x } *. t3
          },
          0.5 *. {
            2.0 *. p1.y
            +. { p2.y -. p0.y } *. t
            +. { 2.0 *. p0.y -. 5.0 *. p1.y +. 4.0 *. p2.y -. p3.y } *. t2
            +. { 3.0 *. p1.y -. p0.y -. 3.0 *. p2.y +. p3.y } *. t3
          },
        ),
        ..catmull(p0, p1, p2, p3, steps, i + 1)
      ]
    }
  }
}

@external(javascript, "./canvas.mjs", "cos")
fn cosine(radians: Float) -> Float

@external(javascript, "./canvas.mjs", "sin")
fn sine(radians: Float) -> Float

fn rgb(color: Color) -> String {
  let Color(r, g, b) = color
  "#" <> hex_byte(r) <> hex_byte(g) <> hex_byte(b)
}

fn hex_byte(channel: Float) -> String {
  let n = case channel <. 0.0 {
    True -> 0
    False ->
      case channel >. 255.0 {
        True -> 255
        False -> float.round(channel)
      }
  }
  case string.length(int.to_base16(n)) {
    1 -> "0" <> int.to_base16(n)
    _ -> int.to_base16(n)
  }
}
