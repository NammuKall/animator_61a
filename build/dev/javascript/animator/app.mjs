//# sourceMappingURL=app.mjs.map
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import * as $lustre from "../lustre/lustre.mjs";
import * as $attr from "../lustre/lustre/attribute.mjs";
import * as $effect from "../lustre/lustre/effect.mjs";
import * as $element from "../lustre/lustre/element.mjs";
import * as $html from "../lustre/lustre/element/html.mjs";
import * as $event from "../lustre/lustre/event.mjs";
import * as $builtins from "./builtins.mjs";
import * as $data from "./data.mjs";
import * as $drawing from "./drawing.mjs";
import * as $editor from "./editor.mjs";
import * as $errors from "./errors.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  makeError,
} from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $render from "./render.mjs";
import * as $shape from "./shape.mjs";

const FILEPATH = "src/app.gleam";

export class Model extends $CustomType {
  constructor(source, code_open, output, shape, speed, current, drawings, generation, light) {
    super();
    this.source = source;
    this.code_open = code_open;
    this.output = output;
    this.shape = shape;
    this.speed = speed;
    this.current = current;
    this.drawings = drawings;
    this.generation = generation;
    this.light = light;
  }
}
export const Model$Model = (source, code_open, output, shape, speed, current, drawings, generation, light) =>
  new Model(source,
  code_open,
  output,
  shape,
  speed,
  current,
  drawings,
  generation,
  light);
export const Model$isModel = (value) => value instanceof Model;
export const Model$Model$source = (value) => value.source;
export const Model$Model$0 = (value) => value.source;
export const Model$Model$code_open = (value) => value.code_open;
export const Model$Model$1 = (value) => value.code_open;
export const Model$Model$output = (value) => value.output;
export const Model$Model$2 = (value) => value.output;
export const Model$Model$shape = (value) => value.shape;
export const Model$Model$3 = (value) => value.shape;
export const Model$Model$speed = (value) => value.speed;
export const Model$Model$4 = (value) => value.speed;
export const Model$Model$current = (value) => value.current;
export const Model$Model$5 = (value) => value.current;
export const Model$Model$drawings = (value) => value.drawings;
export const Model$Model$6 = (value) => value.drawings;
export const Model$Model$generation = (value) => value.generation;
export const Model$Model$7 = (value) => value.generation;
export const Model$Model$light = (value) => value.light;
export const Model$Model$8 = (value) => value.light;

export class SetCode extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetCode = ($0) => new SetCode($0);
export const Msg$isSetCode = (value) => value instanceof SetCode;
export const Msg$SetCode$0 = (value) => value[0];

export class ToggleCode extends $CustomType {}
export const Msg$ToggleCode$const = new ToggleCode();
export const Msg$ToggleCode = () => Msg$ToggleCode$const;
export const Msg$isToggleCode = (value) => value instanceof ToggleCode;

export class SetShape extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetShape = ($0) => new SetShape($0);
export const Msg$isSetShape = (value) => value instanceof SetShape;
export const Msg$SetShape$0 = (value) => value[0];

export class SetSpeed extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetSpeed = ($0) => new SetSpeed($0);
export const Msg$isSetSpeed = (value) => value instanceof SetSpeed;
export const Msg$SetSpeed$0 = (value) => value[0];

export class SelectDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SelectDrawing = ($0) => new SelectDrawing($0);
export const Msg$isSelectDrawing = (value) => value instanceof SelectDrawing;
export const Msg$SelectDrawing$0 = (value) => value[0];

export class CreateDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$CreateDrawing = ($0) => new CreateDrawing($0);
export const Msg$isCreateDrawing = (value) => value instanceof CreateDrawing;
export const Msg$CreateDrawing$0 = (value) => value[0];

export class Restart extends $CustomType {}
export const Msg$Restart$const = new Restart();
export const Msg$Restart = () => Msg$Restart$const;
export const Msg$isRestart = (value) => value instanceof Restart;

export class ToggleTheme extends $CustomType {}
export const Msg$ToggleTheme$const = new ToggleTheme();
export const Msg$ToggleTheme = () => Msg$ToggleTheme$const;
export const Msg$isToggleTheme = (value) => value instanceof ToggleTheme;

const new_drawing_source = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Paint(Circle(Point(0, 0), 30 + shape_slider), Color(232, 224, 208)), 0, 12, 4)]\n}\n";

/**
 * Your app's public address, once you've deployed it in Problem 13, such as
 * "https://your-username.github.io/animator/".
 */
export const public_url = "";

/**
 * Set to True if you would like your app's URL included in the course gallery.
 */
export const include_app_in_gallery = false;

/**
 * A link to your video from Problem 14, which anyone with the link can watch.
 */
export const video_url = "";

/**
 * Set to True if you would like your video included in the course gallery.
 */
export const include_video_in_gallery = false;

export function init(_) {
  let library = $data.load_library();
  let source = $data.current_source(library);
  let model = new Model(
    source,
    true,
    "",
    10,
    1.0,
    library.current,
    library.drawings,
    0,
    $data.load_light(),
  );
  return [
    model,
    $effect.batch(
      listPrepend(
        $editor.mount(source, (var0) => { return new SetCode(var0); }),
        listPrepend(
          $effect.from((dispatch) => { return dispatch(new SetCode(source)); }),
          $List$Empty$const,
        ),
      ),
    ),
  ];
}

function run_source(shape_slider, source) {
  let $ = $parser.parse_program(source, $builtins.global_frame());
  if ($ instanceof Ok) {
    let program = $[0];
    let _pipe = $drawing.try_draw(shape_slider, program);
    return $result.map_error(_pipe, $errors.error_message);
  } else {
    return $;
  }
}

function open_drawing(model, name) {
  let $ = $list.key_find(model.drawings, name);
  if ($ instanceof Ok) {
    let source = $[0];
    return [
      new Model(
        model.source,
        model.code_open,
        model.output,
        model.shape,
        model.speed,
        name,
        model.drawings,
        model.generation + 1,
        model.light,
      ),
      $effect.batch(
        listPrepend(
          $editor.mount(source, (var0) => { return new SetCode(var0); }),
          listPrepend(
            $effect.from(
              (dispatch) => { return dispatch(new SetCode(source)); },
            ),
            $List$Empty$const,
          ),
        ),
      ),
    ];
  } else {
    return [model, $effect.none()];
  }
}

function unique_name_from(loop$drawings, loop$name, loop$n) {
  while (true) {
    let drawings = loop$drawings;
    let name = loop$name;
    let n = loop$n;
    let candidate = (name + " ") + $int.to_string(n);
    let $ = $list.key_find(drawings, candidate);
    if ($ instanceof Ok) {
      loop$drawings = drawings;
      loop$name = name;
      loop$n = n + 1;
    } else {
      return candidate;
    }
  }
}

function unique_name(drawings, name) {
  let $ = $list.key_find(drawings, name);
  if ($ instanceof Ok) {
    return unique_name_from(drawings, name, 2);
  } else {
    return name;
  }
}

function parse_rate(raw) {
  let $ = $float.parse(raw);
  if ($ instanceof Ok) {
    return $;
  } else {
    let $1 = $int.parse(raw);
    if ($1 instanceof Ok) {
      let rate = $1[0];
      return new Ok($int.to_float(rate));
    } else {
      return new Error(undefined);
    }
  }
}

function color_at(index) {
  let colors = listPrepend(
    "#f0e6d2",
    listPrepend(
      "#e2b15a",
      listPrepend(
        "#9ec4c8",
        listPrepend(
          "#d7a08a",
          listPrepend(
            "#c4b49a",
            listPrepend(
              "#efe6c8",
              listPrepend("#8aa8b5", listPrepend("#e8d5b5", $List$Empty$const)),
            ),
          ),
        ),
      ),
    ),
  );
  let $ = $list.drop(colors, index % 8);
  if ($ instanceof $Empty) {
    return "#e8d8b0";
  } else {
    let color = $.head;
    return color;
  }
}

function render_paths_from(paths, index) {
  if (paths instanceof $Empty) {
    return paths;
  } else {
    let path = paths.head;
    let rest = paths.tail;
    return listPrepend(
      $render.render_path(path, color_at(index)),
      render_paths_from(rest, index + 1),
    );
  }
}

function render_paths(paths) {
  return render_paths_from(paths, 0);
}

function replace_source(drawings, name, source) {
  return $list.map(
    drawings,
    (drawing) => {
      let $ = drawing[0] === name;
      if ($) {
        return [name, source];
      } else {
        return drawing;
      }
    },
  );
}

function present(model, source, reset) {
  let drawings = replace_source(model.drawings, model.current, source);
  let _block;
  let $1 = run_source(model.shape, source);
  if ($1 instanceof Ok) {
    let paths = $1[0];
    _block = ["", paths];
  } else {
    let message = $1[0];
    _block = [message, $List$Empty$const];
  }
  let $ = _block;
  let output = $[0];
  let paths = $[1];
  let next = new Model(
    source,
    model.code_open,
    output,
    model.shape,
    model.speed,
    model.current,
    drawings,
    model.generation,
    model.light,
  );
  return [
    next,
    $effect.batch(
      listPrepend(
        $effect.from(
          (_) => {
            return $data.save_library(new $data.Library(next.current, drawings));
          },
        ),
        listPrepend(
          $effect.from(
            (_) => {
              $render.set_drawing(render_paths(paths));
              if (reset) {
                return $render.reset_clock();
              } else {
                return undefined;
              }
            },
          ),
          $List$Empty$const,
        ),
      ),
    ),
  ];
}

export function update(model, msg) {
  if (msg instanceof SetCode) {
    let text = msg[0];
    return present(model, text, true);
  } else if (msg instanceof ToggleCode) {
    return [
      new Model(
        model.source,
        !model.code_open,
        model.output,
        model.shape,
        model.speed,
        model.current,
        model.drawings,
        model.generation,
        model.light,
      ),
      $effect.none(),
    ];
  } else if (msg instanceof SetShape) {
    let raw = msg[0];
    let $ = $int.parse(raw);
    if ($ instanceof Ok) {
      let shape = $[0];
      return present(
        new Model(
          model.source,
          model.code_open,
          model.output,
          shape,
          model.speed,
          model.current,
          model.drawings,
          model.generation,
          model.light,
        ),
        model.source,
        false,
      );
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SetSpeed) {
    let raw = msg[0];
    let $ = parse_rate(raw);
    if ($ instanceof Ok) {
      let rate = $[0];
      return [
        new Model(
          model.source,
          model.code_open,
          model.output,
          model.shape,
          rate,
          model.current,
          model.drawings,
          model.generation,
          model.light,
        ),
        $effect.from((_) => { return $render.set_speed(rate); }),
      ];
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SelectDrawing) {
    let $ = msg[0];
    if ($ === "") {
      return [
        model,
        $effect.from(
          (dispatch) => {
            return dispatch(new CreateDrawing($data.prompt_drawing_name()));
          },
        ),
      ];
    } else {
      let name = $;
      return open_drawing(model, name);
    }
  } else if (msg instanceof CreateDrawing) {
    let raw = msg[0];
    let $ = $string.trim(raw);
    if ($ === "") {
      return [
        new Model(
          model.source,
          model.code_open,
          model.output,
          model.shape,
          model.speed,
          model.current,
          model.drawings,
          model.generation + 1,
          model.light,
        ),
        $effect.none(),
      ];
    } else {
      let name = $;
      let name$1 = unique_name(model.drawings, name);
      let drawings = $list.append(
        model.drawings,
        listPrepend([name$1, new_drawing_source], $List$Empty$const),
      );
      return open_drawing(
        new Model(
          model.source,
          model.code_open,
          model.output,
          model.shape,
          model.speed,
          model.current,
          drawings,
          model.generation,
          model.light,
        ),
        name$1,
      );
    }
  } else if (msg instanceof Restart) {
    return [model, $effect.from((_) => { return $render.reset_clock(); })];
  } else {
    let light = !model.light;
    return [
      new Model(
        model.source,
        model.code_open,
        model.output,
        model.shape,
        model.speed,
        model.current,
        model.drawings,
        model.generation,
        light,
      ),
      $effect.from((_) => { return $data.save_light(light); }),
    ];
  }
}

function view_error(model) {
  let $ = model.output;
  if ($ === "") {
    return $element.none();
  } else {
    let message = $;
    return $html.pre(
      listPrepend($attr.class$("error-banner"), $List$Empty$const),
      listPrepend($html.text(message), $List$Empty$const),
    );
  }
}

function theme_button(model) {
  let _block;
  let $1 = model.light;
  if ($1) {
    _block = ["Dark", "Switch to dark mode"];
  } else {
    _block = ["Light", "Switch to light mode"];
  }
  let $ = _block;
  let label = $[0];
  let title = $[1];
  return $html.button(
    listPrepend(
      $attr.class$("icon-btn theme-btn"),
      listPrepend(
        $attr.attribute("title", title),
        listPrepend($event.on_click(Msg$ToggleTheme$const), $List$Empty$const),
      ),
    ),
    listPrepend($html.text(label), $List$Empty$const),
  );
}

function view_controls(model) {
  return $html.div(
    listPrepend($attr.class$("controls"), $List$Empty$const),
    listPrepend(
      $html.label(
        listPrepend($attr.class$("control"), $List$Empty$const),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("control-label"), $List$Empty$const),
            listPrepend($html.text("Drawing"), $List$Empty$const),
          ),
          listPrepend(
            $html.select(
              listPrepend(
                $attr.class$("drawing-select"),
                listPrepend(
                  $attr.attribute("data-test-id", "drawing-select"),
                  listPrepend(
                    $attr.attribute(
                      "data-generation",
                      $int.to_string(model.generation),
                    ),
                    listPrepend(
                      $attr.value(model.current),
                      listPrepend(
                        $event.on_change(
                          (var0) => { return new SelectDrawing(var0); },
                        ),
                        $List$Empty$const,
                      ),
                    ),
                  ),
                ),
              ),
              $list.append(
                $list.map(
                  model.drawings,
                  (drawing) => {
                    return $html.option(
                      listPrepend(
                        $attr.value(drawing[0]),
                        listPrepend(
                          $attr.selected(drawing[0] === model.current),
                          $List$Empty$const,
                        ),
                      ),
                      drawing[0],
                    );
                  },
                ),
                listPrepend(
                  $html.option(
                    listPrepend($attr.value(""), $List$Empty$const),
                    "New drawing…",
                  ),
                  $List$Empty$const,
                ),
              ),
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend(
        $html.label(
          listPrepend($attr.class$("control"), $List$Empty$const),
          listPrepend(
            $html.span(
              listPrepend($attr.class$("control-label"), $List$Empty$const),
              listPrepend(
                $html.text("Shape " + $int.to_string(model.shape)),
                $List$Empty$const,
              ),
            ),
            listPrepend(
              $html.input(
                listPrepend(
                  $attr.type_("range"),
                  listPrepend(
                    $attr.class$("slider"),
                    listPrepend(
                      $attr.attribute("data-test-id", "shape-slider"),
                      listPrepend(
                        $attr.attribute("min", "0"),
                        listPrepend(
                          $attr.attribute("max", "100"),
                          listPrepend(
                            $attr.attribute("step", "1"),
                            listPrepend(
                              $attr.value($int.to_string(model.shape)),
                              listPrepend(
                                $event.on_input(
                                  (var0) => { return new SetShape(var0); },
                                ),
                                $List$Empty$const,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              $List$Empty$const,
            ),
          ),
        ),
        listPrepend(
          $html.label(
            listPrepend($attr.class$("control"), $List$Empty$const),
            listPrepend(
              $html.span(
                listPrepend($attr.class$("control-label"), $List$Empty$const),
                listPrepend(
                  $html.text("Speed " + $float.to_string(model.speed)),
                  $List$Empty$const,
                ),
              ),
              listPrepend(
                $html.input(
                  listPrepend(
                    $attr.type_("range"),
                    listPrepend(
                      $attr.class$("slider"),
                      listPrepend(
                        $attr.attribute("data-test-id", "speed-slider"),
                        listPrepend(
                          $attr.attribute("min", "-2"),
                          listPrepend(
                            $attr.attribute("max", "2"),
                            listPrepend(
                              $attr.attribute("step", "0.1"),
                              listPrepend(
                                $attr.value($float.to_string(model.speed)),
                                listPrepend(
                                  $event.on_input(
                                    (var0) => { return new SetSpeed(var0); },
                                  ),
                                  $List$Empty$const,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                $List$Empty$const,
              ),
            ),
          ),
          listPrepend(
            $html.button(
              listPrepend(
                $attr.class$("icon-btn"),
                listPrepend(
                  $attr.attribute("title", "Restart the animation"),
                  listPrepend(
                    $event.on_click(Msg$Restart$const),
                    $List$Empty$const,
                  ),
                ),
              ),
              listPrepend($html.text("Restart"), $List$Empty$const),
            ),
            listPrepend(theme_button(model), $List$Empty$const),
          ),
        ),
      ),
    ),
  );
}

function view_reveal_code(model) {
  let $ = model.code_open;
  if ($) {
    return $element.none();
  } else {
    return $html.button(
      listPrepend(
        $attr.class$("icon-btn reveal-code"),
        listPrepend(
          $attr.attribute("title", "Show code"),
          listPrepend($event.on_click(Msg$ToggleCode$const), $List$Empty$const),
        ),
      ),
      listPrepend($html.text("⟩"), $List$Empty$const),
    );
  }
}

function view_anim(model) {
  return $html.div(
    listPrepend($attr.class$("canvas-area"), $List$Empty$const),
    listPrepend(
      view_reveal_code(model),
      listPrepend(
        view_controls(model),
        listPrepend(
          $html.div(
            listPrepend($attr.class$("stage"), $List$Empty$const),
            listPrepend(
              $html.canvas(
                listPrepend(
                  $attr.id("animation-canvas"),
                  listPrepend($attr.class$("canvas"), $List$Empty$const),
                ),
              ),
              listPrepend(view_error(model), $List$Empty$const),
            ),
          ),
          $List$Empty$const,
        ),
      ),
    ),
  );
}

export function view(model) {
  let _block;
  let $ = model.code_open;
  let $1 = model.light;
  if ($) {
    if ($1) {
      _block = "app light";
    } else {
      _block = "app";
    }
  } else if ($1) {
    _block = "app code-hidden light";
  } else {
    _block = "app code-hidden";
  }
  let app_class = _block;
  return $html.div(
    listPrepend($attr.class$(app_class), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("code-col"), $List$Empty$const),
        listPrepend($editor.view_panel(Msg$ToggleCode$const), $List$Empty$const),
      ),
      listPrepend(view_anim(model), $List$Empty$const),
    ),
  );
}

export function main() {
  let app = $lustre.application(init, update, view);
  let $ = $lustre.start(app, "#app", undefined);
  if (!($ instanceof Ok)) {
    throw makeError(
      "let_assert",
      FILEPATH,
      "app",
      446,
      "main",
      "Pattern match failed, no pattern matched the value.",
      {
        value: $,
        start: 13225,
        end: 13274,
        pattern_start: 13236,
        pattern_end: 13241
      }
    )
  }
  return undefined;
}
