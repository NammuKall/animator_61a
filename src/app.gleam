//// Animator -- an application for program-generated drawings.

import builtins
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/result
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
  )
}

pub type Msg {
  SetCode(String)
  SetShapeSlider(Int)
  SetSpeed(Float)

  // Layout controls
  ToggleCode
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  #(
    Model(
      source: "",
      code_open: True,
      error: "",
      shape_slider: default_shape,
      speed: default_speed,
    ),
    // Effects that happen automatically at the start go here.
    effect.batch([
      editor.mount(default_code, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(default_code)) }),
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
  case run_source(shape_slider, source) {
    Ok(paths) -> #(
      Model(..model, source: source, shape_slider: shape_slider, error: ""),
      push_drawing(paths, restart),
    )
    Error(msg) -> #(
      Model(..model, source: source, shape_slider: shape_slider, error: msg),
      push_drawing([], restart),
    )
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // After each keystroke in the editor, evaluate draw and refresh the canvas.
    SetCode(text) -> refresh_drawing(model, text, model.shape_slider, True)

    // Shape slider: re-run draw with the new value; do not touch speed.
    SetShapeSlider(value) ->
      refresh_drawing(model, model.source, value, False)

    // Speed slider: change playback rate only; leave the drawing alone.
    SetSpeed(rate) -> #(Model(..model, speed: rate), push_speed(rate))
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
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    view_controls(model),
    view_error(model),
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
