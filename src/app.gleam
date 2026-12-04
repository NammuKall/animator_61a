//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import examples
import gleam/dynamic/decode
import gleam/float
import gleam/int
import gleam/json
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

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

/// Stroke colour for every path until later problems add more control.
const path_color = "#e8d8b0"

/// Default and mid-range values for the sliders.
const default_shape = 10

const default_speed = 1.0

/// Single localStorage key for the whole library + which drawing is open.
const storage_key = "animator-library"

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // Empty when the latest draw succeeded; otherwise a human-readable error.
    error: String,
    // Shape slider value passed to draw (0–100).
    shape_slider: Int,
    // Playback rate: 1.0 is normal; negative plays backward.
    speed: Float,
    // Named drawings in the library (name, source).
    drawings: List(#(String, String)),
    // Name of the drawing currently open in the editor.
    current: String,
  )
}

pub type Msg {
  SetCode(String)
  SetShapeSlider(Int)
  SetSpeed(Float)
  // "" means the "new drawing" option was chosen.
  SelectDrawing(String)

  // Layout controls
  ToggleCode
}

// ── Library persistence ────────────────────────────────────────────────────────

fn encode_library(current: String, drawings: List(#(String, String))) -> String {
  json.object([
    #("current", json.string(current)),
    #(
      "drawings",
      json.array(drawings, fn(pair) {
        let #(name, source) = pair
        json.object([
          #("name", json.string(name)),
          #("source", json.string(source)),
        ])
      }),
    ),
  ])
  |> json.to_string
}

fn drawing_decoder() -> decode.Decoder(#(String, String)) {
  use name <- decode.field("name", decode.string)
  use source <- decode.field("source", decode.string)
  decode.success(#(name, source))
}

fn library_decoder() -> decode.Decoder(#(String, List(#(String, String)))) {
  use current <- decode.field("current", decode.string)
  use drawings <- decode.field("drawings", decode.list(drawing_decoder()))
  decode.success(#(current, drawings))
}

fn save_library(current: String, drawings: List(#(String, String))) -> Nil {
  data.storage_set(storage_key, encode_library(current, drawings))
}

fn save_effect(current: String, drawings: List(#(String, String))) -> Effect(Msg) {
  effect.from(fn(_dispatch) { save_library(current, drawings) })
}

fn upsert_drawing(
  drawings: List(#(String, String)),
  name: String,
  source: String,
) -> List(#(String, String)) {
  case list.any(drawings, fn(d) { d.0 == name }) {
    True ->
      list.map(drawings, fn(d) {
        case d.0 == name {
          True -> #(name, source)
          False -> d
        }
      })
    False -> list.append(drawings, [#(name, source)])
  }
}

fn source_of(
  drawings: List(#(String, String)),
  name: String,
) -> Result(String, Nil) {
  list.find_map(drawings, fn(d) {
    case d.0 == name {
      True -> Ok(d.1)
      False -> Error(Nil)
    }
  })
}

fn first_drawing(
  drawings: List(#(String, String)),
) -> #(String, String) {
  case drawings {
    [first, ..] -> first
    [] -> #("drawing", default_code)
  }
}

/// Load the library from localStorage, or fall back to the starter examples.
fn load_library() -> #(String, List(#(String, String))) {
  let fallback = {
    let drawings = examples.all
    let #(name, _) = first_drawing(drawings)
    #(name, drawings)
  }
  case data.storage_get(storage_key) {
    Error(_) -> fallback
    Ok(raw) ->
      case json.parse(from: raw, using: library_decoder()) {
        Error(_) -> fallback
        Ok(#(current, drawings)) ->
          case drawings {
            [] -> fallback
            _ ->
              case source_of(drawings, current) {
                Ok(_) -> #(current, drawings)
                Error(_) -> {
                  let #(name, _) = first_drawing(drawings)
                  #(name, drawings)
                }
              }
          }
      }
  }
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let #(current, drawings) = load_library()
  let source = case source_of(drawings, current) {
    Ok(s) -> s
    Error(_) -> default_code
  }
  #(
    Model(
      source: source,
      code_open: True,
      error: "",
      shape_slider: default_shape,
      speed: default_speed,
      drawings: drawings,
      current: current,
    ),
    // Mount the editor and evaluate the restored (or example) drawing.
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

/// Push paths to the canvas. Always call this when code or shape changes —
/// even for an empty list — so Gradescope's edit sequence is observed.
/// `restart` resets the clock (used on code edits so the new drawing plays
/// from the start; shape-slider drags leave the clock alone).
fn push_drawing(paths: List(Path), restart: Bool) -> Effect(Msg) {
  let rendered = list.map(paths, fn(path) { render.render_path(path, path_color) })
  effect.from(fn(_dispatch) {
    render.set_drawing(rendered)
    case restart {
      True -> render.reset_clock()
      False -> Nil
    }
  })
}

fn push_speed(rate: Float) -> Effect(Msg) {
  effect.from(fn(_dispatch) { render.set_speed(rate) })
}

fn refresh_drawing(
  model: Model,
  source: String,
  shape_slider: Int,
  restart: Bool,
) -> #(Model, Effect(Msg)) {
  // Keep the open drawing's text in the library (even when it doesn't parse).
  let drawings = upsert_drawing(model.drawings, model.current, source)
  let model =
    Model(..model, source: source, shape_slider: shape_slider, drawings: drawings)
  let save = save_effect(model.current, drawings)
  case run_source(shape_slider, source) {
    Ok(paths) -> #(
      Model(..model, error: ""),
      effect.batch([push_drawing(paths, restart), save]),
    )
    Error(msg) -> #(
      Model(..model, error: msg),
      effect.batch([push_drawing([], restart), save]),
    )
  }
}

/// Open a drawing by name: remount the editor, evaluate (or show the error),
/// and remember the selection in localStorage.
fn open_drawing(
  model: Model,
  name: String,
  source: String,
) -> #(Model, Effect(Msg)) {
  let drawings = upsert_drawing(model.drawings, name, source)
  let model =
    Model(..model, current: name, source: source, drawings: drawings)
  let save = save_effect(name, drawings)
  let mount = editor.mount(source, SetCode)
  case run_source(model.shape_slider, source) {
    Ok(paths) -> #(
      Model(..model, error: ""),
      effect.batch([mount, push_drawing(paths, True), save]),
    )
    Error(msg) -> #(
      Model(..model, error: msg),
      effect.batch([mount, push_drawing([], True), save]),
    )
  }
}

fn create_drawing(model: Model) -> #(Model, Effect(Msg)) {
  // prompt_drawing_name returns "" when the user cancels or leaves it blank.
  case string.trim(data.prompt_drawing_name()) {
    "" -> #(model, effect.none())
    name ->
      case source_of(model.drawings, name) {
        // Name already exists: just open that drawing.
        Ok(source) -> open_drawing(model, name, source)
        Error(_) -> open_drawing(model, name, default_code)
      }
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // After each keystroke in the editor, evaluate draw, refresh the canvas,
    // and autosave the typed source into the library.
    SetCode(text) -> refresh_drawing(model, text, model.shape_slider, True)

    // Shape slider: re-run draw with the new value; do not touch speed.
    SetShapeSlider(value) ->
      refresh_drawing(model, model.source, value, False)

    // Speed slider: change playback rate only; leave the drawing alone.
    SetSpeed(rate) -> #(Model(..model, speed: rate), push_speed(rate))

    // Drawing picker: "" is the "new drawing" option, not a real name.
    SelectDrawing("") -> create_drawing(model)
    SelectDrawing(name) ->
      case name == model.current {
        True -> #(model, effect.none())
        False ->
          case source_of(model.drawings, name) {
            Ok(source) -> open_drawing(model, name, source)
            Error(_) -> #(model, effect.none())
          }
      }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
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
    view_drawing_select(model),
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    view_controls(model),
    view_error(model),
  ])
}

fn view_drawing_select(model: Model) -> Element(Msg) {
  let drawing_options =
    list.map(model.drawings, fn(d) {
      let #(name, _) = d
      html.option(
        [attr.value(name), attr.selected(name == model.current)],
        name,
      )
    })
  let new_option =
    html.option([attr.value("")], "New drawing…")
  html.label([attr.class("drawing-picker")], [
    html.span([attr.class("control-label")], [html.text("Drawing")]),
    html.select(
      [
        attr.attribute("data-test-id", "drawing-select"),
        attr.value(model.current),
        event.on_change(SelectDrawing),
      ],
      list.append(drawing_options, [new_option]),
    ),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
    view_slider(
      "Shape",
      "shape-slider",
      "0",
      "100",
      "1",
      int.to_string(model.shape_slider),
      fn(raw) {
        case int.parse(raw) {
          Ok(n) -> SetShapeSlider(n)
          Error(_) -> SetShapeSlider(model.shape_slider)
        }
      },
    ),
    view_slider(
      "Speed",
      "speed-slider",
      // Left end negative; right end above 1 (normal speed is 1.0).
      "-2",
      "2",
      "0.1",
      float.to_string(model.speed),
      fn(raw) {
        case float.parse(raw) {
          Ok(rate) -> SetSpeed(rate)
          Error(_) -> SetSpeed(model.speed)
        }
      },
    ),
  ])
}

fn view_slider(
  label: String,
  test_id: String,
  min: String,
  max: String,
  step: String,
  value: String,
  on_input: fn(String) -> Msg,
) -> Element(Msg) {
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text(label)]),
    html.input([
      attr.type_("range"),
      attr.min(min),
      attr.max(max),
      attr.step(step),
      attr.value(value),
      attr.attribute("data-test-id", test_id),
      event.on_input(on_input),
    ]),
  ])
}

fn view_error(model: Model) -> Element(Msg) {
  case model.error {
    "" -> element.none()
    msg -> html.pre([attr.class("output error")], [html.text(msg)])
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
