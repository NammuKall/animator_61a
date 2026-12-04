//# sourceMappingURL=render.mjs.map
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  setDrawing as set_drawing,
  setSpeed as set_speed,
  resetClock as reset_clock,
  sin as sine,
  cos as cosine,
} from "./canvas.mjs";
import {
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  divideFloat,
} from "./gleam.mjs";
import * as $shape from "./shape.mjs";
import {
  Arc,
  Circle,
  Color,
  Cubic,
  Curve,
  Ellipse,
  EllipseArc,
  Line,
  Ngon,
  Paint,
  Point,
  Poly,
  Quad,
} from "./shape.mjs";

export { reset_clock, set_drawing, set_speed };

export class RenderPath extends $CustomType {
  constructor(points, thickness, color, start, end) {
    super();
    this.points = points;
    this.thickness = thickness;
    this.color = color;
    this.start = start;
    this.end = end;
  }
}
export const RenderPath$RenderPath = (points, thickness, color, start, end) =>
  new RenderPath(points, thickness, color, start, end);
export const RenderPath$isRenderPath = (value) => value instanceof RenderPath;
export const RenderPath$RenderPath$points = (value) => value.points;
export const RenderPath$RenderPath$0 = (value) => value.points;
export const RenderPath$RenderPath$thickness = (value) => value.thickness;
export const RenderPath$RenderPath$1 = (value) => value.thickness;
export const RenderPath$RenderPath$color = (value) => value.color;
export const RenderPath$RenderPath$2 = (value) => value.color;
export const RenderPath$RenderPath$start = (value) => value.start;
export const RenderPath$RenderPath$3 = (value) => value.start;
export const RenderPath$RenderPath$end = (value) => value.end;
export const RenderPath$RenderPath$4 = (value) => value.end;

function hex_byte(channel) {
  let _block;
  let $ = channel < 0.0;
  if ($) {
    _block = 0;
  } else {
    let $1 = channel > 255.0;
    if ($1) {
      _block = 255;
    } else {
      _block = $float.round(channel);
    }
  }
  let n = _block;
  let $1 = $string.length($int.to_base16(n));
  if ($1 === 1) {
    return "0" + $int.to_base16(n);
  } else {
    return $int.to_base16(n);
  }
}

function rgb(color) {
  let r = color.r;
  let g = color.g;
  let b = color.b;
  return (("#" + hex_byte(r)) + hex_byte(g)) + hex_byte(b);
}

function close_poly(points) {
  if (points instanceof $Empty) {
    return points;
  } else {
    let first = points.head;
    return $list.append(points, listPrepend(first, $List$Empty$const));
  }
}

function sample_ngon(center, radius, sides, turn, i) {
  let $ = i > sides;
  if ($) {
    return $List$Empty$const;
  } else {
    let deg = turn + (divideFloat(
      (360.0 * $int.to_float(i)),
      $int.to_float(sides)
    ));
    let rad = ((deg * 3.141592653589793)) / 180.0;
    return listPrepend(
      new Point(
        center.x + (radius * cosine(rad)),
        center.y + (radius * sine(rad)),
      ),
      sample_ngon(center, radius, sides, turn, i + 1),
    );
  }
}

function ngon_points(center, radius, sides, turn) {
  let radius$1 = $float.absolute_value(radius);
  let $ = (sides < 3) || (radius$1 <= 0.0);
  if ($) {
    return $List$Empty$const;
  } else {
    return sample_ngon(center, radius$1, sides, turn, 0);
  }
}

function catmull(p0, p1, p2, p3, steps, i) {
  let $ = i > steps;
  if ($) {
    return $List$Empty$const;
  } else {
    let t = divideFloat($int.to_float(i), $int.to_float(steps));
    let t2 = t * t;
    let t3 = t2 * t;
    return listPrepend(
      new Point(
        0.5 * ((((2.0 * p1.x) + ((p2.x - p0.x) * t)) + (((((2.0 * p0.x) - (5.0 * p1.x)) + (4.0 * p2.x)) - p3.x) * t2)) + (((((3.0 * p1.x) - p0.x) - (3.0 * p2.x)) + p3.x) * t3)),
        0.5 * ((((2.0 * p1.y) + ((p2.y - p0.y) * t)) + (((((2.0 * p0.y) - (5.0 * p1.y)) + (4.0 * p2.y)) - p3.y) * t2)) + (((((3.0 * p1.y) - p0.y) - (3.0 * p2.y)) + p3.y) * t3)),
      ),
      catmull(p0, p1, p2, p3, steps, i + 1),
    );
  }
}

function smooth_from(points, skip_first) {
  if (points instanceof $Empty) {
    return $List$Empty$const;
  } else {
    let $ = points.tail;
    if ($ instanceof $Empty) {
      return $List$Empty$const;
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return $List$Empty$const;
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          return $List$Empty$const;
        } else {
          let p0 = points.head;
          let p1 = $.head;
          let p2 = $1.head;
          let p3 = $2.head;
          let rest = $2.tail;
          return $list.append(
            catmull(
              p0,
              p1,
              p2,
              p3,
              8,
              (() => {
                if (skip_first) {
                  return 1;
                } else {
                  return 0;
                }
              })(),
            ),
            smooth_from(
              listPrepend(p1, listPrepend(p2, listPrepend(p3, rest))),
              true,
            ),
          );
        }
      }
    }
  }
}

function last_of(loop$points, loop$previous) {
  while (true) {
    let points = loop$points;
    let previous = loop$previous;
    if (points instanceof $Empty) {
      return listPrepend(previous, $List$Empty$const);
    } else {
      let $ = points.tail;
      if ($ instanceof $Empty) {
        return points;
      } else {
        let rest = $;
        loop$points = rest;
        loop$previous = previous;
      }
    }
  }
}

function smooth_points(points) {
  if (points instanceof $Empty) {
    return points;
  } else {
    let $ = points.tail;
    if ($ instanceof $Empty) {
      return points;
    } else if ($.tail instanceof $Empty) {
      return points;
    } else {
      let _block;
      if (points instanceof $Empty) {
        _block = points;
      } else {
        let first = points.head;
        let rest = points.tail;
        _block = listPrepend(first, $list.append(points, last_of(rest, first)));
      }
      let padded = _block;
      return smooth_from(padded, false);
    }
  }
}

function sample_cubic(start, c1, c2, end, steps, i) {
  let $ = i > steps;
  if ($) {
    return $List$Empty$const;
  } else {
    let t = divideFloat($int.to_float(i), $int.to_float(steps));
    let u = 1.0 - t;
    let uu = u * u;
    let tt = t * t;
    return listPrepend(
      new Point(
        ((((uu * u) * start.x) + (((3.0 * uu) * t) * c1.x)) + (((3.0 * u) * tt) * c2.x)) + ((tt * t) * end.x),
        ((((uu * u) * start.y) + (((3.0 * uu) * t) * c1.y)) + (((3.0 * u) * tt) * c2.y)) + ((tt * t) * end.y),
      ),
      sample_cubic(start, c1, c2, end, steps, i + 1),
    );
  }
}

function cubic_points(start, c1, c2, end) {
  return sample_cubic(start, c1, c2, end, 20, 0);
}

function sample_quad(start, control, end, steps, i) {
  let $ = i > steps;
  if ($) {
    return $List$Empty$const;
  } else {
    let t = divideFloat($int.to_float(i), $int.to_float(steps));
    let u = 1.0 - t;
    return listPrepend(
      new Point(
        (((u * u) * start.x) + (((2.0 * u) * t) * control.x)) + ((t * t) * end.x),
        (((u * u) * start.y) + (((2.0 * u) * t) * control.y)) + ((t * t) * end.y),
      ),
      sample_quad(start, control, end, steps, i + 1),
    );
  }
}

function quad_points(start, control, end) {
  return sample_quad(start, control, end, 16, 0);
}

function sample_ellipse(center, rx, ry, start_deg, sweep, steps, i) {
  let $ = i > steps;
  if ($) {
    return $List$Empty$const;
  } else {
    let deg = start_deg + (divideFloat(
      (sweep * $int.to_float(i)),
      $int.to_float(steps)
    ));
    let rad = ((deg * 3.141592653589793)) / 180.0;
    let point = new Point(
      center.x + (rx * cosine(rad)),
      center.y + (ry * sine(rad)),
    );
    return listPrepend(
      point,
      sample_ellipse(center, rx, ry, start_deg, sweep, steps, i + 1),
    );
  }
}

function ellipse_points(center, rx, ry, start_deg, end_deg) {
  let sweep = end_deg - start_deg;
  let rx$1 = $float.absolute_value(rx);
  let ry$1 = $float.absolute_value(ry);
  let $ = ((rx$1 <= 0.0) || (ry$1 <= 0.0)) || (sweep === 0.0);
  if ($) {
    return $List$Empty$const;
  } else {
    let steps = $float.round($float.absolute_value(sweep) / 6.0);
    let _block;
    let $1 = steps < 8;
    if ($1) {
      _block = 8;
    } else {
      let $2 = steps > 96;
      if ($2) {
        _block = 96;
      } else {
        _block = steps;
      }
    }
    let steps$1 = _block;
    return sample_ellipse(center, rx$1, ry$1, start_deg, sweep, steps$1, 0);
  }
}

function render_shape(shape, fallback) {
  if (shape instanceof Line) {
    let a = shape.start;
    let b = shape.end;
    return [listPrepend(a, listPrepend(b, $List$Empty$const)), fallback];
  } else if (shape instanceof Circle) {
    let center = shape.center;
    let radius = shape.radius;
    return [ellipse_points(center, radius, radius, 0.0, 360.0), fallback];
  } else if (shape instanceof Arc) {
    let center = shape.center;
    let radius = shape.radius;
    let start_deg = shape.start_deg;
    let end_deg = shape.end_deg;
    return [
      ellipse_points(center, radius, radius, start_deg, end_deg),
      fallback,
    ];
  } else if (shape instanceof Ellipse) {
    let center = shape.center;
    let rx = shape.rx;
    let ry = shape.ry;
    return [ellipse_points(center, rx, ry, 0.0, 360.0), fallback];
  } else if (shape instanceof EllipseArc) {
    let center = shape.center;
    let rx = shape.rx;
    let ry = shape.ry;
    let start_deg = shape.start_deg;
    let end_deg = shape.end_deg;
    return [ellipse_points(center, rx, ry, start_deg, end_deg), fallback];
  } else if (shape instanceof Quad) {
    let start = shape.start;
    let control = shape.control;
    let end = shape.end;
    return [quad_points(start, control, end), fallback];
  } else if (shape instanceof Cubic) {
    let start = shape.start;
    let c1 = shape.c1;
    let c2 = shape.c2;
    let end = shape.end;
    return [cubic_points(start, c1, c2, end), fallback];
  } else if (shape instanceof Curve) {
    let points = shape.points;
    return [smooth_points(points), fallback];
  } else if (shape instanceof Ngon) {
    let center = shape.center;
    let radius = shape.radius;
    let sides = shape.sides;
    let turn = shape.turn;
    return [ngon_points(center, radius, sides, turn), fallback];
  } else if (shape instanceof Poly) {
    let points = shape.points;
    return [close_poly(points), fallback];
  } else {
    let inner = shape.shape;
    let color = shape.color;
    let $ = render_shape(inner, fallback);
    let points = $[0];
    return [points, rgb(color)];
  }
}

export function render_path(path, color) {
  let $ = render_shape(path.shape, color);
  let points = $[0];
  let stroke = $[1];
  return new RenderPath(points, path.thickness, stroke, path.start, path.end);
}
