//// Drawing a program: call its draw function on the shape slider's value and
//// convert the list it returns into the Paths the animator renders.
////
//// The user's integers become the Float fields the geometry needs.

import errors.{type EvalError, BadDrawing, PathLimit}
import evaluator.{type GlobalFrame, type Value, VData, VInt, VList}
import gleam/int
import gleam/list
import gleam/result
import limits
import shape.{
  type Color, type Path, type Point, type Shape, Arc, Circle, Color, Cubic, Curve,
  Ellipse, EllipseArc, Line, Ngon, Paint, Path, Point, Poly, Quad,
}

/// Call the program's draw function on shape_slider, returning its list of
/// paths or the evaluation error, so the app can show failures.
pub fn try_draw(
  shape_slider: Int,
  global: GlobalFrame,
) -> Result(List(Path), EvalError) {
  case evaluator.run("draw", [VInt(shape_slider)], global) {
    Ok(VList(items)) ->
      // The step allowance bounds what evaluation can build, but the
      // renderer redraws every path each frame, so a finished drawing is
      // also capped.
      case list.length(items) > limits.path_limit {
        True -> Error(PathLimit)
        False -> list.try_map(items, to_path)
      }
    Ok(_) -> Error(BadDrawing("return value of draw is not a list"))
    Error(err) -> Error(err)
  }
}

fn to_path(v: Value) -> Result(Path, EvalError) {
  case v {
    VData("Path", [shape, VInt(start), VInt(end), VInt(thickness)]) -> {
      use s <- result.try(to_shape(shape))
      Ok(Path(
        s,
        int.to_float(start),
        int.to_float(end),
        int.to_float(thickness),
      ))
    }
    _ -> Error(BadDrawing("some element is not a well-formed path"))
  }
}

fn to_shape(v: Value) -> Result(Shape, EvalError) {
  case v {
    VData("Line", [start, end]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      Ok(Line(a, b))
    }
    VData("Circle", [center, VInt(radius)]) -> {
      use c <- result.try(to_point(center))
      Ok(Circle(c, int.to_float(radius)))
    }
    VData("Arc", [center, VInt(radius), VInt(start_deg), VInt(end_deg)]) -> {
      use c <- result.try(to_point(center))
      Ok(Arc(
        c,
        int.to_float(radius),
        int.to_float(start_deg),
        int.to_float(end_deg),
      ))
    }
    VData("Ellipse", [center, VInt(rx), VInt(ry)]) -> {
      use c <- result.try(to_point(center))
      Ok(Ellipse(c, int.to_float(rx), int.to_float(ry)))
    }
    VData(
      "EllipseArc",
      [center, VInt(rx), VInt(ry), VInt(start_deg), VInt(end_deg)],
    ) -> {
      use c <- result.try(to_point(center))
      Ok(EllipseArc(
        c,
        int.to_float(rx),
        int.to_float(ry),
        int.to_float(start_deg),
        int.to_float(end_deg),
      ))
    }
    VData("Quad", [start, control, end]) -> {
      use a <- result.try(to_point(start))
      use c <- result.try(to_point(control))
      use b <- result.try(to_point(end))
      Ok(Quad(a, c, b))
    }
    VData("Cubic", [start, c1, c2, end]) -> {
      use a <- result.try(to_point(start))
      use u <- result.try(to_point(c1))
      use v <- result.try(to_point(c2))
      use b <- result.try(to_point(end))
      Ok(Cubic(a, u, v, b))
    }
    VData("Curve", [VList(items)]) -> {
      use pts <- result.try(list.try_map(items, to_point))
      Ok(Curve(pts))
    }
    VData("Ngon", [center, VInt(radius), VInt(sides), VInt(turn)]) -> {
      use c <- result.try(to_point(center))
      Ok(Ngon(c, int.to_float(radius), sides, int.to_float(turn)))
    }
    VData("Poly", [VList(items)]) -> {
      use pts <- result.try(list.try_map(items, to_point))
      Ok(Poly(pts))
    }
    VData("Paint", [shape, color]) -> {
      use s <- result.try(to_shape(shape))
      use c <- result.try(to_color(color))
      Ok(Paint(s, c))
    }
    _ -> Error(BadDrawing("a Path's shape must be a recognized shape"))
  }
}

fn to_color(v: Value) -> Result(Color, EvalError) {
  case v {
    VData("Color", [VInt(r), VInt(g), VInt(b)]) ->
      Ok(Color(int.to_float(r), int.to_float(g), int.to_float(b)))
    _ -> Error(BadDrawing("expected a Color"))
  }
}

fn to_point(v: Value) -> Result(Point, EvalError) {
  case v {
    VData("Point", [VInt(x), VInt(y)]) ->
      Ok(Point(int.to_float(x), int.to_float(y)))
    _ -> Error(BadDrawing("expected a Point"))
  }
}
