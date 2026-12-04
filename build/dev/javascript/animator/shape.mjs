//# sourceMappingURL=shape.mjs.map
import { CustomType as $CustomType } from "./gleam.mjs";

export class Point extends $CustomType {
  constructor(x, y) {
    super();
    this.x = x;
    this.y = y;
  }
}
export const Point$Point = (x, y) => new Point(x, y);
export const Point$isPoint = (value) => value instanceof Point;
export const Point$Point$x = (value) => value.x;
export const Point$Point$0 = (value) => value.x;
export const Point$Point$y = (value) => value.y;
export const Point$Point$1 = (value) => value.y;

export class Color extends $CustomType {
  constructor(r, g, b) {
    super();
    this.r = r;
    this.g = g;
    this.b = b;
  }
}
export const Color$Color = (r, g, b) => new Color(r, g, b);
export const Color$isColor = (value) => value instanceof Color;
export const Color$Color$r = (value) => value.r;
export const Color$Color$0 = (value) => value.r;
export const Color$Color$g = (value) => value.g;
export const Color$Color$1 = (value) => value.g;
export const Color$Color$b = (value) => value.b;
export const Color$Color$2 = (value) => value.b;

export class Line extends $CustomType {
  constructor(start, end) {
    super();
    this.start = start;
    this.end = end;
  }
}
export const Shape$Line = (start, end) => new Line(start, end);
export const Shape$isLine = (value) => value instanceof Line;
export const Shape$Line$start = (value) => value.start;
export const Shape$Line$0 = (value) => value.start;
export const Shape$Line$end = (value) => value.end;
export const Shape$Line$1 = (value) => value.end;

export class Circle extends $CustomType {
  constructor(center, radius) {
    super();
    this.center = center;
    this.radius = radius;
  }
}
export const Shape$Circle = (center, radius) => new Circle(center, radius);
export const Shape$isCircle = (value) => value instanceof Circle;
export const Shape$Circle$center = (value) => value.center;
export const Shape$Circle$0 = (value) => value.center;
export const Shape$Circle$radius = (value) => value.radius;
export const Shape$Circle$1 = (value) => value.radius;

export class Arc extends $CustomType {
  constructor(center, radius, start_deg, end_deg) {
    super();
    this.center = center;
    this.radius = radius;
    this.start_deg = start_deg;
    this.end_deg = end_deg;
  }
}
export const Shape$Arc = (center, radius, start_deg, end_deg) =>
  new Arc(center, radius, start_deg, end_deg);
export const Shape$isArc = (value) => value instanceof Arc;
export const Shape$Arc$center = (value) => value.center;
export const Shape$Arc$0 = (value) => value.center;
export const Shape$Arc$radius = (value) => value.radius;
export const Shape$Arc$1 = (value) => value.radius;
export const Shape$Arc$start_deg = (value) => value.start_deg;
export const Shape$Arc$2 = (value) => value.start_deg;
export const Shape$Arc$end_deg = (value) => value.end_deg;
export const Shape$Arc$3 = (value) => value.end_deg;

export class Ellipse extends $CustomType {
  constructor(center, rx, ry) {
    super();
    this.center = center;
    this.rx = rx;
    this.ry = ry;
  }
}
export const Shape$Ellipse = (center, rx, ry) => new Ellipse(center, rx, ry);
export const Shape$isEllipse = (value) => value instanceof Ellipse;
export const Shape$Ellipse$center = (value) => value.center;
export const Shape$Ellipse$0 = (value) => value.center;
export const Shape$Ellipse$rx = (value) => value.rx;
export const Shape$Ellipse$1 = (value) => value.rx;
export const Shape$Ellipse$ry = (value) => value.ry;
export const Shape$Ellipse$2 = (value) => value.ry;

export class EllipseArc extends $CustomType {
  constructor(center, rx, ry, start_deg, end_deg) {
    super();
    this.center = center;
    this.rx = rx;
    this.ry = ry;
    this.start_deg = start_deg;
    this.end_deg = end_deg;
  }
}
export const Shape$EllipseArc = (center, rx, ry, start_deg, end_deg) =>
  new EllipseArc(center, rx, ry, start_deg, end_deg);
export const Shape$isEllipseArc = (value) => value instanceof EllipseArc;
export const Shape$EllipseArc$center = (value) => value.center;
export const Shape$EllipseArc$0 = (value) => value.center;
export const Shape$EllipseArc$rx = (value) => value.rx;
export const Shape$EllipseArc$1 = (value) => value.rx;
export const Shape$EllipseArc$ry = (value) => value.ry;
export const Shape$EllipseArc$2 = (value) => value.ry;
export const Shape$EllipseArc$start_deg = (value) => value.start_deg;
export const Shape$EllipseArc$3 = (value) => value.start_deg;
export const Shape$EllipseArc$end_deg = (value) => value.end_deg;
export const Shape$EllipseArc$4 = (value) => value.end_deg;

export class Quad extends $CustomType {
  constructor(start, control, end) {
    super();
    this.start = start;
    this.control = control;
    this.end = end;
  }
}
export const Shape$Quad = (start, control, end) =>
  new Quad(start, control, end);
export const Shape$isQuad = (value) => value instanceof Quad;
export const Shape$Quad$start = (value) => value.start;
export const Shape$Quad$0 = (value) => value.start;
export const Shape$Quad$control = (value) => value.control;
export const Shape$Quad$1 = (value) => value.control;
export const Shape$Quad$end = (value) => value.end;
export const Shape$Quad$2 = (value) => value.end;

export class Cubic extends $CustomType {
  constructor(start, c1, c2, end) {
    super();
    this.start = start;
    this.c1 = c1;
    this.c2 = c2;
    this.end = end;
  }
}
export const Shape$Cubic = (start, c1, c2, end) =>
  new Cubic(start, c1, c2, end);
export const Shape$isCubic = (value) => value instanceof Cubic;
export const Shape$Cubic$start = (value) => value.start;
export const Shape$Cubic$0 = (value) => value.start;
export const Shape$Cubic$c1 = (value) => value.c1;
export const Shape$Cubic$1 = (value) => value.c1;
export const Shape$Cubic$c2 = (value) => value.c2;
export const Shape$Cubic$2 = (value) => value.c2;
export const Shape$Cubic$end = (value) => value.end;
export const Shape$Cubic$3 = (value) => value.end;

export class Curve extends $CustomType {
  constructor(points) {
    super();
    this.points = points;
  }
}
export const Shape$Curve = (points) => new Curve(points);
export const Shape$isCurve = (value) => value instanceof Curve;
export const Shape$Curve$points = (value) => value.points;
export const Shape$Curve$0 = (value) => value.points;

export class Ngon extends $CustomType {
  constructor(center, radius, sides, turn) {
    super();
    this.center = center;
    this.radius = radius;
    this.sides = sides;
    this.turn = turn;
  }
}
export const Shape$Ngon = (center, radius, sides, turn) =>
  new Ngon(center, radius, sides, turn);
export const Shape$isNgon = (value) => value instanceof Ngon;
export const Shape$Ngon$center = (value) => value.center;
export const Shape$Ngon$0 = (value) => value.center;
export const Shape$Ngon$radius = (value) => value.radius;
export const Shape$Ngon$1 = (value) => value.radius;
export const Shape$Ngon$sides = (value) => value.sides;
export const Shape$Ngon$2 = (value) => value.sides;
export const Shape$Ngon$turn = (value) => value.turn;
export const Shape$Ngon$3 = (value) => value.turn;

export class Poly extends $CustomType {
  constructor(points) {
    super();
    this.points = points;
  }
}
export const Shape$Poly = (points) => new Poly(points);
export const Shape$isPoly = (value) => value instanceof Poly;
export const Shape$Poly$points = (value) => value.points;
export const Shape$Poly$0 = (value) => value.points;

export class Paint extends $CustomType {
  constructor(shape, color) {
    super();
    this.shape = shape;
    this.color = color;
  }
}
export const Shape$Paint = (shape, color) => new Paint(shape, color);
export const Shape$isPaint = (value) => value instanceof Paint;
export const Shape$Paint$shape = (value) => value.shape;
export const Shape$Paint$0 = (value) => value.shape;
export const Shape$Paint$color = (value) => value.color;
export const Shape$Paint$1 = (value) => value.color;

export class Path extends $CustomType {
  constructor(shape, start, end, thickness) {
    super();
    this.shape = shape;
    this.start = start;
    this.end = end;
    this.thickness = thickness;
  }
}
export const Path$Path = (shape, start, end, thickness) =>
  new Path(shape, start, end, thickness);
export const Path$isPath = (value) => value instanceof Path;
export const Path$Path$shape = (value) => value.shape;
export const Path$Path$0 = (value) => value.shape;
export const Path$Path$start = (value) => value.start;
export const Path$Path$1 = (value) => value.start;
export const Path$Path$end = (value) => value.end;
export const Path$Path$2 = (value) => value.end;
export const Path$Path$thickness = (value) => value.thickness;
export const Path$Path$3 = (value) => value.thickness;
