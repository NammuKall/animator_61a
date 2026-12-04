//# sourceMappingURL=drawing.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $errors from "./errors.mjs";
import { BadDrawing, EvalError$PathLimit$const } from "./errors.mjs";
import * as $evaluator from "./evaluator.mjs";
import { VData, VInt, VList } from "./evaluator.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
} from "./gleam.mjs";
import * as $limits from "./limits.mjs";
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
  Path,
  Point,
  Poly,
  Quad,
} from "./shape.mjs";

function to_color(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(new BadDrawing("expected a Color"));
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return new Error(new BadDrawing("expected a Color"));
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          return new Error(new BadDrawing("expected a Color"));
        } else if ($2.tail instanceof $Empty) {
          let $3 = $.head;
          if ($3 instanceof VInt) {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let $5 = $2.head;
              if ($5 instanceof VInt && v.tag === "Color") {
                let r = $3[0];
                let g = $4[0];
                let b = $5[0];
                return new Ok(
                  new Color(
                    $int.to_float(r),
                    $int.to_float(g),
                    $int.to_float(b),
                  ),
                );
              } else {
                return new Error(new BadDrawing("expected a Color"));
              }
            } else {
              return new Error(new BadDrawing("expected a Color"));
            }
          } else {
            return new Error(new BadDrawing("expected a Color"));
          }
        } else {
          return new Error(new BadDrawing("expected a Color"));
        }
      }
    }
  } else {
    return new Error(new BadDrawing("expected a Color"));
  }
}

function to_point(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(new BadDrawing("expected a Point"));
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return new Error(new BadDrawing("expected a Point"));
      } else if ($1.tail instanceof $Empty) {
        let $2 = $.head;
        if ($2 instanceof VInt) {
          let $3 = $1.head;
          if ($3 instanceof VInt && v.tag === "Point") {
            let x = $2[0];
            let y = $3[0];
            return new Ok(new Point($int.to_float(x), $int.to_float(y)));
          } else {
            return new Error(new BadDrawing("expected a Point"));
          }
        } else {
          return new Error(new BadDrawing("expected a Point"));
        }
      } else {
        return new Error(new BadDrawing("expected a Point"));
      }
    }
  } else {
    return new Error(new BadDrawing("expected a Point"));
  }
}

function to_shape(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(
        new BadDrawing("a Path's shape must be a recognized shape"),
      );
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        let $2 = $.head;
        if ($2 instanceof VList) {
          let $3 = v.tag;
          if ($3 === "Curve") {
            let items = $2[0];
            return $result.try$(
              $list.try_map(items, to_point),
              (pts) => { return new Ok(new Curve(pts)); },
            );
          } else if ($3 === "Poly") {
            let items = $2[0];
            return $result.try$(
              $list.try_map(items, to_point),
              (pts) => { return new Ok(new Poly(pts)); },
            );
          } else {
            return new Error(
              new BadDrawing("a Path's shape must be a recognized shape"),
            );
          }
        } else {
          return new Error(
            new BadDrawing("a Path's shape must be a recognized shape"),
          );
        }
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          let $3 = v.tag;
          if ($3 === "Line") {
            let start = $.head;
            let end = $1.head;
            return $result.try$(
              to_point(start),
              (a) => {
                return $result.try$(
                  to_point(end),
                  (b) => { return new Ok(new Line(a, b)); },
                );
              },
            );
          } else if ($3 === "Circle") {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let center = $.head;
              let radius = $4[0];
              return $result.try$(
                to_point(center),
                (c) => { return new Ok(new Circle(c, $int.to_float(radius))); },
              );
            } else {
              return new Error(
                new BadDrawing("a Path's shape must be a recognized shape"),
              );
            }
          } else if ($3 === "Paint") {
            let shape = $.head;
            let color = $1.head;
            return $result.try$(
              to_shape(shape),
              (s) => {
                return $result.try$(
                  to_color(color),
                  (c) => { return new Ok(new Paint(s, c)); },
                );
              },
            );
          } else {
            return new Error(
              new BadDrawing("a Path's shape must be a recognized shape"),
            );
          }
        } else {
          let $3 = $2.tail;
          if ($3 instanceof $Empty) {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let $5 = $2.head;
              if ($5 instanceof VInt) {
                let $6 = v.tag;
                if ($6 === "Ellipse") {
                  let center = $.head;
                  let rx = $4[0];
                  let ry = $5[0];
                  return $result.try$(
                    to_point(center),
                    (c) => {
                      return new Ok(
                        new Ellipse(c, $int.to_float(rx), $int.to_float(ry)),
                      );
                    },
                  );
                } else if ($6 === "Quad") {
                  let start = $.head;
                  let control = $4;
                  let end = $5;
                  return $result.try$(
                    to_point(start),
                    (a) => {
                      return $result.try$(
                        to_point(control),
                        (c) => {
                          return $result.try$(
                            to_point(end),
                            (b) => { return new Ok(new Quad(a, c, b)); },
                          );
                        },
                      );
                    },
                  );
                } else {
                  return new Error(
                    new BadDrawing("a Path's shape must be a recognized shape"),
                  );
                }
              } else if (v.tag === "Quad") {
                let start = $.head;
                let control = $4;
                let end = $5;
                return $result.try$(
                  to_point(start),
                  (a) => {
                    return $result.try$(
                      to_point(control),
                      (c) => {
                        return $result.try$(
                          to_point(end),
                          (b) => { return new Ok(new Quad(a, c, b)); },
                        );
                      },
                    );
                  },
                );
              } else {
                return new Error(
                  new BadDrawing("a Path's shape must be a recognized shape"),
                );
              }
            } else if (v.tag === "Quad") {
              let start = $.head;
              let control = $4;
              let end = $2.head;
              return $result.try$(
                to_point(start),
                (a) => {
                  return $result.try$(
                    to_point(control),
                    (c) => {
                      return $result.try$(
                        to_point(end),
                        (b) => { return new Ok(new Quad(a, c, b)); },
                      );
                    },
                  );
                },
              );
            } else {
              return new Error(
                new BadDrawing("a Path's shape must be a recognized shape"),
              );
            }
          } else {
            let $4 = $3.tail;
            if ($4 instanceof $Empty) {
              let $5 = $1.head;
              if ($5 instanceof VInt) {
                let $6 = $2.head;
                if ($6 instanceof VInt) {
                  let $7 = $3.head;
                  if ($7 instanceof VInt) {
                    let $8 = v.tag;
                    if ($8 === "Arc") {
                      let center = $.head;
                      let radius = $5[0];
                      let start_deg = $6[0];
                      let end_deg = $7[0];
                      return $result.try$(
                        to_point(center),
                        (c) => {
                          return new Ok(
                            new Arc(
                              c,
                              $int.to_float(radius),
                              $int.to_float(start_deg),
                              $int.to_float(end_deg),
                            ),
                          );
                        },
                      );
                    } else if ($8 === "Cubic") {
                      let start = $.head;
                      let c1 = $5;
                      let c2 = $6;
                      let end = $7;
                      return $result.try$(
                        to_point(start),
                        (a) => {
                          return $result.try$(
                            to_point(c1),
                            (u) => {
                              return $result.try$(
                                to_point(c2),
                                (v) => {
                                  return $result.try$(
                                    to_point(end),
                                    (b) => {
                                      return new Ok(new Cubic(a, u, v, b));
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    } else if ($8 === "Ngon") {
                      let center = $.head;
                      let radius = $5[0];
                      let sides = $6[0];
                      let turn = $7[0];
                      return $result.try$(
                        to_point(center),
                        (c) => {
                          return new Ok(
                            new Ngon(
                              c,
                              $int.to_float(radius),
                              sides,
                              $int.to_float(turn),
                            ),
                          );
                        },
                      );
                    } else {
                      return new Error(
                        new BadDrawing(
                          "a Path's shape must be a recognized shape",
                        ),
                      );
                    }
                  } else if (v.tag === "Cubic") {
                    let start = $.head;
                    let c1 = $5;
                    let c2 = $6;
                    let end = $7;
                    return $result.try$(
                      to_point(start),
                      (a) => {
                        return $result.try$(
                          to_point(c1),
                          (u) => {
                            return $result.try$(
                              to_point(c2),
                              (v) => {
                                return $result.try$(
                                  to_point(end),
                                  (b) => {
                                    return new Ok(new Cubic(a, u, v, b));
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  } else {
                    return new Error(
                      new BadDrawing(
                        "a Path's shape must be a recognized shape",
                      ),
                    );
                  }
                } else if (v.tag === "Cubic") {
                  let start = $.head;
                  let c1 = $5;
                  let c2 = $6;
                  let end = $3.head;
                  return $result.try$(
                    to_point(start),
                    (a) => {
                      return $result.try$(
                        to_point(c1),
                        (u) => {
                          return $result.try$(
                            to_point(c2),
                            (v) => {
                              return $result.try$(
                                to_point(end),
                                (b) => { return new Ok(new Cubic(a, u, v, b)); },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                } else {
                  return new Error(
                    new BadDrawing("a Path's shape must be a recognized shape"),
                  );
                }
              } else if (v.tag === "Cubic") {
                let start = $.head;
                let c1 = $5;
                let c2 = $2.head;
                let end = $3.head;
                return $result.try$(
                  to_point(start),
                  (a) => {
                    return $result.try$(
                      to_point(c1),
                      (u) => {
                        return $result.try$(
                          to_point(c2),
                          (v) => {
                            return $result.try$(
                              to_point(end),
                              (b) => { return new Ok(new Cubic(a, u, v, b)); },
                            );
                          },
                        );
                      },
                    );
                  },
                );
              } else {
                return new Error(
                  new BadDrawing("a Path's shape must be a recognized shape"),
                );
              }
            } else if ($4.tail instanceof $Empty) {
              let $5 = $1.head;
              if ($5 instanceof VInt) {
                let $6 = $2.head;
                if ($6 instanceof VInt) {
                  let $7 = $3.head;
                  if ($7 instanceof VInt) {
                    let $8 = $4.head;
                    if ($8 instanceof VInt && v.tag === "EllipseArc") {
                      let center = $.head;
                      let rx = $5[0];
                      let ry = $6[0];
                      let start_deg = $7[0];
                      let end_deg = $8[0];
                      return $result.try$(
                        to_point(center),
                        (c) => {
                          return new Ok(
                            new EllipseArc(
                              c,
                              $int.to_float(rx),
                              $int.to_float(ry),
                              $int.to_float(start_deg),
                              $int.to_float(end_deg),
                            ),
                          );
                        },
                      );
                    } else {
                      return new Error(
                        new BadDrawing(
                          "a Path's shape must be a recognized shape",
                        ),
                      );
                    }
                  } else {
                    return new Error(
                      new BadDrawing(
                        "a Path's shape must be a recognized shape",
                      ),
                    );
                  }
                } else {
                  return new Error(
                    new BadDrawing("a Path's shape must be a recognized shape"),
                  );
                }
              } else {
                return new Error(
                  new BadDrawing("a Path's shape must be a recognized shape"),
                );
              }
            } else {
              return new Error(
                new BadDrawing("a Path's shape must be a recognized shape"),
              );
            }
          }
        }
      }
    }
  } else {
    return new Error(
      new BadDrawing("a Path's shape must be a recognized shape"),
    );
  }
}

function to_path(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(new BadDrawing("some element is not a well-formed path"));
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return new Error(
          new BadDrawing("some element is not a well-formed path"),
        );
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          return new Error(
            new BadDrawing("some element is not a well-formed path"),
          );
        } else {
          let $3 = $2.tail;
          if ($3 instanceof $Empty) {
            return new Error(
              new BadDrawing("some element is not a well-formed path"),
            );
          } else if ($3.tail instanceof $Empty) {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let $5 = $2.head;
              if ($5 instanceof VInt) {
                let $6 = $3.head;
                if ($6 instanceof VInt && v.tag === "Path") {
                  let shape = $.head;
                  let start = $4[0];
                  let end = $5[0];
                  let thickness = $6[0];
                  return $result.try$(
                    to_shape(shape),
                    (s) => {
                      return new Ok(
                        new Path(
                          s,
                          $int.to_float(start),
                          $int.to_float(end),
                          $int.to_float(thickness),
                        ),
                      );
                    },
                  );
                } else {
                  return new Error(
                    new BadDrawing("some element is not a well-formed path"),
                  );
                }
              } else {
                return new Error(
                  new BadDrawing("some element is not a well-formed path"),
                );
              }
            } else {
              return new Error(
                new BadDrawing("some element is not a well-formed path"),
              );
            }
          } else {
            return new Error(
              new BadDrawing("some element is not a well-formed path"),
            );
          }
        }
      }
    }
  } else {
    return new Error(new BadDrawing("some element is not a well-formed path"));
  }
}

/**
 * Call the program's draw function on shape_slider, returning its list of
 * paths or the evaluation error, so the app can show failures.
 */
export function try_draw(shape_slider, global) {
  let $ = $evaluator.run(
    "draw",
    listPrepend(new VInt(shape_slider), $List$Empty$const),
    global,
  );
  if ($ instanceof Ok) {
    let $1 = $[0];
    if ($1 instanceof VList) {
      let items = $1[0];
      let $2 = $list.length(items) > $limits.path_limit;
      if ($2) {
        return new Error(EvalError$PathLimit$const);
      } else {
        return $list.try_map(items, to_path);
      }
    } else {
      return new Error(new BadDrawing("return value of draw is not a list"));
    }
  } else {
    return $;
  }
}
