//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = ""

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = ""

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const new_drawing_source = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Paint(Circle(Point(0, 0), 30 + shape_slider), Color(232, 224, 208)), 0, 12, 4)]\n}\n"

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // Empty when the current code drew something; otherwise the error to show.
    output: String,
    // The value passed to draw. The shape slider edits this.
    shape: Int,
    // Playback rate. The speed slider edits this and does not redraw.
    speed: Float,
    // Name of the drawing open in the editor.
    current: String,
    drawings: List(#(String, String)),
    // Bumped so the drawing menu redraws after a cancelled "new drawing".
    generation: Int,
    // Light page when True. Drawings stay readable in either mode.
    light: Bool,
  )
}

pub type Msg {
  SetCode(String)

  // Layout controls
  ToggleCode
  SetShape(String)
  SetSpeed(String)
  SelectDrawing(String)
  CreateDrawing(String)
  Restart
  ToggleTheme
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let library = data.load_library()
  let source = data.current_source(library)
  let model =
    Model(
      source: source,
      code_open: True,
      output: "",
      shape: 10,
      speed: 1.0,
      current: library.current,
      drawings: library.drawings,
      generation: 0,
      light: data.load_light(),
    )
  #(
    model,
    // Mounting does not evaluate. SetCode draws the restored source.
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
    ]),
  )
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // Every edit is saved and redrawn, including empty drawings and code that
    // only changed by a comment. The clock starts over so the new drawing plays
    // from the beginning. The speed is left alone.
    SetCode(text) -> present(model, text, True)

    SetShape(raw) ->
      case int.parse(raw) {
        Ok(shape) -> present(Model(..model, shape: shape), model.source, False)
        Error(_) -> #(model, effect.none())
      }

    // Speed never replaces the drawing.
    SetSpeed(raw) ->
      case parse_rate(raw) {
        Ok(rate) -> #(
          Model(..model, speed: rate),
          effect.from(fn(_) { render.set_speed(rate) }),
        )
        Error(_) -> #(model, effect.none())
      }

    SelectDrawing("") -> #(
      model,
      effect.from(fn(dispatch) {
        dispatch(CreateDrawing(data.prompt_drawing_name()))
      }),
    )

    SelectDrawing(name) -> open_drawing(model, name)

    CreateDrawing(raw) ->
      case string.trim(raw) {
        "" -> #(
          Model(..model, generation: model.generation + 1),
          effect.none(),
        )
        name -> {
          let name = unique_name(model.drawings, name)
          let drawings =
            list.append(model.drawings, [#(name, new_drawing_source)])
          open_drawing(Model(..model, drawings: drawings), name)
        }
      }

    Restart -> #(model, effect.from(fn(_) { render.reset_clock() }))

    ToggleTheme -> {
      let light = !model.light
      #(
        Model(..model, light: light),
        effect.from(fn(_) { data.save_light(light) }),
      )
    }
  }
}

// Evaluate source at the current shape, remember it on the open drawing, and
// push the paths to the canvas. reset starts the animation over; the shape
// slider passes False so a finished drawing stays finished while it changes.
fn present(
  model: Model,
  source: String,
  reset: Bool,
) -> #(Model, Effect(Msg)) {
  let drawings = replace_source(model.drawings, model.current, source)
  let #(output, paths) = case run_source(model.shape, source) {
    Ok(paths) -> #("", paths)
    Error(message) -> #(message, [])
  }
  let next =
    Model(..model, source: source, drawings: drawings, output: output)
  #(
    next,
    effect.batch([
      effect.from(fn(_) {
        data.save_library(data.Library(
          current: next.current,
          drawings: drawings,
        ))
      }),
      effect.from(fn(_) {
        render.set_drawing(render_paths(paths))
        case reset {
          True -> render.reset_clock()
          False -> Nil
        }
      }),
    ]),
  )
}

fn open_drawing(model: Model, name: String) -> #(Model, Effect(Msg)) {
  case list.key_find(model.drawings, name) {
    Error(_) -> #(model, effect.none())
    Ok(source) -> #(
      Model(..model, current: name, generation: model.generation + 1),
      effect.batch([
        editor.mount(source, SetCode),
        effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
      ]),
    )
  }
}

fn replace_source(
  drawings: List(#(String, String)),
  name: String,
  source: String,
) -> List(#(String, String)) {
  list.map(drawings, fn(drawing) {
    case drawing.0 == name {
      True -> #(name, source)
      False -> drawing
    }
  })
}

fn unique_name(drawings: List(#(String, String)), name: String) -> String {
  case list.key_find(drawings, name) {
    Error(_) -> name
    Ok(_) -> unique_name_from(drawings, name, 2)
  }
}

fn unique_name_from(
  drawings: List(#(String, String)),
  name: String,
  n: Int,
) -> String {
  let candidate = name <> " " <> int.to_string(n)
  case list.key_find(drawings, candidate) {
    Error(_) -> candidate
    Ok(_) -> unique_name_from(drawings, name, n + 1)
  }
}

fn parse_rate(raw: String) -> Result(Float, Nil) {
  case float.parse(raw) {
    Ok(rate) -> Ok(rate)
    Error(_) ->
      case int.parse(raw) {
        Ok(rate) -> Ok(int.to_float(rate))
        Error(_) -> Error(Nil)
      }
  }
}

fn render_paths(paths: List(Path)) -> List(render.RenderPath) {
  render_paths_from(paths, 0)
}

fn render_paths_from(
  paths: List(Path),
  index: Int,
) -> List(render.RenderPath) {
  case paths {
    [] -> []
    [path, ..rest] -> [
      render.render_path(path, color_at(index)),
      ..render_paths_from(rest, index + 1)
    ]
  }
}

fn color_at(index: Int) -> String {
  let colors = [
    "#f0e6d2", "#e2b15a", "#9ec4c8", "#d7a08a", "#c4b49a", "#efe6c8", "#8aa8b5",
    "#e8d5b5",
  ]
  case list.drop(colors, index % 8) {
    [color, ..] -> color
    [] -> "#e8d8b0"
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open, model.light {
    True, False -> "app"
    False, False -> "app code-hidden"
    True, True -> "app light"
    False, True -> "app code-hidden light"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    view_controls(model),
    html.div([attr.class("stage")], [
      html.canvas([
        attr.id("animation-canvas"),
        attr.class("canvas"),
      ]),
      view_error(model),
    ]),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
    html.label([attr.class("control")], [
      html.span([attr.class("control-label")], [html.text("Drawing")]),
      html.select(
        [
          attr.class("drawing-select"),
          attr.attribute("data-test-id", "drawing-select"),
          attr.attribute("data-generation", int.to_string(model.generation)),
          attr.value(model.current),
          event.on_change(SelectDrawing),
        ],
        list.append(
          list.map(model.drawings, fn(drawing) {
            html.option(
              [
                attr.value(drawing.0),
                attr.selected(drawing.0 == model.current),
              ],
              drawing.0,
            )
          }),
          [
            html.option([attr.value("")], "New drawing…"),
          ],
        ),
      ),
    ]),
    html.label([attr.class("control")], [
      html.span([attr.class("control-label")], [
        html.text("Shape " <> int.to_string(model.shape)),
      ]),
      html.input([
        attr.type_("range"),
        attr.class("slider"),
        attr.attribute("data-test-id", "shape-slider"),
        attr.attribute("min", "0"),
        attr.attribute("max", "100"),
        attr.attribute("step", "1"),
        attr.value(int.to_string(model.shape)),
        event.on_input(SetShape),
      ]),
    ]),
    html.label([attr.class("control")], [
      html.span([attr.class("control-label")], [
        html.text("Speed " <> float.to_string(model.speed)),
      ]),
      html.input([
        attr.type_("range"),
        attr.class("slider"),
        attr.attribute("data-test-id", "speed-slider"),
        attr.attribute("min", "-2"),
        attr.attribute("max", "2"),
        attr.attribute("step", "0.1"),
        attr.value(float.to_string(model.speed)),
        event.on_input(SetSpeed),
      ]),
    ]),
    html.button(
      [
        attr.class("icon-btn"),
        attr.attribute("title", "Restart the animation"),
        event.on_click(Restart),
      ],
      [html.text("Restart")],
    ),
    theme_button(model),
  ])
}

fn theme_button(model: Model) -> Element(Msg) {
  let #(label, title) = case model.light {
    True -> #("Dark", "Switch to dark mode")
    False -> #("Light", "Switch to light mode")
  }
  html.button(
    [
      attr.class("icon-btn theme-btn"),
      attr.attribute("title", title),
      event.on_click(ToggleTheme),
    ],
    [html.text(label)],
  )
}

fn view_error(model: Model) -> Element(Msg) {
  case model.output {
    "" -> element.none()
    message ->
      html.pre([attr.class("error-banner")], [html.text(message)])
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
