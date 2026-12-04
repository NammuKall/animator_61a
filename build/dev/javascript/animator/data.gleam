//// The library of saved drawings. A drawing is a name and the source of its draw
//// function. The whole library lives in one localStorage entry so a reload can
//// restore every drawing and which one was open.

import examples
import gleam/int
import gleam/list
import gleam/result
import gleam/string

// A new key starts a fresh library, so the Little Prince opens instead of an
// older saved copy of the examples.
const storage_key = "animator-library-v9"

const theme_key = "animator-theme"

/// One saved library: the open drawing's name, then every drawing's name and source.
pub type Library {
  Library(current: String, drawings: List(#(String, String)))
}

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── Load and save ─────────────────────────────────────────────────────────────

/// True when this browser last chose the light page.
pub fn load_light() -> Bool {
  case storage_get(theme_key) {
    Ok("light") -> True
    _ -> False
  }
}

/// Remember the light or dark page across reloads.
pub fn save_light(light: Bool) -> Nil {
  case light {
    True -> storage_set(theme_key, "light")
    False -> storage_set(theme_key, "dark")
  }
}

/// The examples, used when this browser has no saved library.
pub fn examples_library() -> Library {
  case examples.all {
    [#(name, _), ..] -> Library(current: name, drawings: examples.all)
    [] -> Library(current: "", drawings: [])
  }
}

/// The saved library, or the examples if nothing usable is stored.
pub fn load_library() -> Library {
  case storage_get(storage_key) {
    Error(_) -> examples_library()
    Ok(raw) ->
      case decode(raw) {
        Ok(library) -> library
        Error(_) -> examples_library()
      }
  }
}

/// Write the library immediately. Each drawing's source is stored unchanged, so
/// the text the user typed is present in localStorage even when it does not parse.
pub fn save_library(library: Library) -> Nil {
  storage_set(storage_key, encode(library))
}

/// The source of the open drawing.
pub fn current_source(library: Library) -> String {
  case list.key_find(library.drawings, library.current) {
    Ok(source) -> source
    Error(_) ->
      case library.drawings {
        [#(_, source), ..] -> source
        [] -> ""
      }
  }
}

// The on-disk form is a version byte, the open drawing's index, how many
// drawings there are, then each name and source prefixed by its grapheme
// length. Lengths, not separators, bound each chunk, so quotes, backslashes,
// newlines, and non-English letters round-trip exactly and still appear
// verbatim in the stored string.
fn encode(library: Library) -> String {
  let index = index_of(library.drawings, library.current, 0)
  let header =
    "1\n"
    <> int.to_string(index)
    <> "\n"
    <> int.to_string(list.length(library.drawings))
    <> "\n"
  list.fold(library.drawings, header, fn(acc, drawing) {
    put_chunk(put_chunk(acc, drawing.0), drawing.1)
  })
}

fn put_chunk(acc: String, text: String) -> String {
  acc <> int.to_string(string.length(text)) <> "\n" <> text
}

fn decode(raw: String) -> Result(Library, Nil) {
  use #(version, rest) <- result.try(read_line(raw))
  use _ <- result.try(check(version == "1"))
  use #(index, rest) <- result.try(read_int(rest))
  use #(count, rest) <- result.try(read_int(rest))
  use _ <- result.try(check(count > 0 && index >= 0))
  use #(drawings, rest) <- result.try(read_drawings(rest, count, []))
  use _ <- result.try(check(rest == ""))
  use #(name, _) <- result.try(nth(drawings, index))
  Ok(Library(current: name, drawings: drawings))
}

fn read_drawings(
  rest: String,
  count: Int,
  acc: List(#(String, String)),
) -> Result(#(List(#(String, String)), String), Nil) {
  case count {
    0 -> Ok(#(list.reverse(acc), rest))
    _ -> {
      use #(name, rest) <- result.try(read_chunk(rest))
      use #(source, rest) <- result.try(read_chunk(rest))
      read_drawings(rest, count - 1, [#(name, source), ..acc])
    }
  }
}

fn read_chunk(rest: String) -> Result(#(String, String), Nil) {
  use #(n, rest) <- result.try(read_int(rest))
  let total = string.length(rest)
  use _ <- result.try(check(n >= 0 && n <= total))
  let chunk = string.slice(rest, 0, n)
  // Slice the remainder by graphemes. Dropping a prefix by its byte size shifts
  // the cursor on characters such as "é" and "你", so the following drawing
  // would be read from the wrong place.
  let remaining = string.slice(rest, n, total - n)
  use _ <- result.try(check(string.length(chunk) == n))
  Ok(#(chunk, remaining))
}

fn read_int(rest: String) -> Result(#(Int, String), Nil) {
  use #(line, rest) <- result.try(read_line(rest))
  use n <- result.try(int.parse(line))
  Ok(#(n, rest))
}

fn read_line(rest: String) -> Result(#(String, String), Nil) {
  string.split_once(rest, "\n")
}

fn check(condition: Bool) -> Result(Nil, Nil) {
  case condition {
    True -> Ok(Nil)
    False -> Error(Nil)
  }
}

fn index_of(drawings: List(#(String, String)), name: String, i: Int) -> Int {
  case drawings {
    [] -> 0
    [#(n, _), ..rest] ->
      case n == name {
        True -> i
        False -> index_of(rest, name, i + 1)
      }
  }
}

fn nth(
  items: List(#(String, String)),
  index: Int,
) -> Result(#(String, String), Nil) {
  case items {
    [] -> Error(Nil)
    [item, ..rest] ->
      case index {
        0 -> Ok(item)
        _ -> nth(rest, index - 1)
      }
  }
}
