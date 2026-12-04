//# sourceMappingURL=data.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  storageGet as storage_get,
  storageSet as storage_set,
  promptDrawingName as prompt_drawing_name,
} from "./data_ffi.mjs";
import * as $examples from "./examples.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
} from "./gleam.mjs";

export { prompt_drawing_name, storage_get, storage_set };

export class Library extends $CustomType {
  constructor(current, drawings) {
    super();
    this.current = current;
    this.drawings = drawings;
  }
}
export const Library$Library = (current, drawings) =>
  new Library(current, drawings);
export const Library$isLibrary = (value) => value instanceof Library;
export const Library$Library$current = (value) => value.current;
export const Library$Library$0 = (value) => value.current;
export const Library$Library$drawings = (value) => value.drawings;
export const Library$Library$1 = (value) => value.drawings;

const theme_key = "animator-theme";

const storage_key = "animator-library-v9";

/**
 * True when this browser last chose the light page.
 */
export function load_light() {
  let $ = storage_get(theme_key);
  if ($ instanceof Ok && $[0] === "light") {
    return true;
  } else {
    return false;
  }
}

/**
 * Remember the light or dark page across reloads.
 */
export function save_light(light) {
  if (light) {
    return storage_set(theme_key, "light");
  } else {
    return storage_set(theme_key, "dark");
  }
}

/**
 * The examples, used when this browser has no saved library.
 */
export function examples_library() {
  let $ = $examples.all;
  if ($ instanceof $Empty) {
    return new Library("", $List$Empty$const);
  } else {
    let name = $.head[0];
    return new Library(name, $examples.all);
  }
}

function nth(loop$items, loop$index) {
  while (true) {
    let items = loop$items;
    let index = loop$index;
    if (items instanceof $Empty) {
      return new Error(undefined);
    } else {
      let item = items.head;
      let rest = items.tail;
      if (index === 0) {
        return new Ok(item);
      } else {
        loop$items = rest;
        loop$index = index - 1;
      }
    }
  }
}

function check(condition) {
  if (condition) {
    return new Ok(undefined);
  } else {
    return new Error(undefined);
  }
}

function read_line(rest) {
  return $string.split_once(rest, "\n");
}

function read_int(rest) {
  return $result.try$(
    read_line(rest),
    (_use0) => {
      let line = _use0[0];
      let rest$1 = _use0[1];
      return $result.try$(
        $int.parse(line),
        (n) => { return new Ok([n, rest$1]); },
      );
    },
  );
}

function read_chunk(rest) {
  return $result.try$(
    read_int(rest),
    (_use0) => {
      let n = _use0[0];
      let rest$1 = _use0[1];
      let total = $string.length(rest$1);
      return $result.try$(
        check((n >= 0) && (n <= total)),
        (_) => {
          let chunk = $string.slice(rest$1, 0, n);
          let remaining = $string.slice(rest$1, n, total - n);
          return $result.try$(
            check($string.length(chunk) === n),
            (_) => { return new Ok([chunk, remaining]); },
          );
        },
      );
    },
  );
}

function read_drawings(rest, count, acc) {
  if (count === 0) {
    return new Ok([$list.reverse(acc), rest]);
  } else {
    return $result.try$(
      read_chunk(rest),
      (_use0) => {
        let name = _use0[0];
        let rest$1 = _use0[1];
        return $result.try$(
          read_chunk(rest$1),
          (_use0) => {
            let source = _use0[0];
            let rest$2 = _use0[1];
            return read_drawings(
              rest$2,
              count - 1,
              listPrepend([name, source], acc),
            );
          },
        );
      },
    );
  }
}

function decode(raw) {
  return $result.try$(
    read_line(raw),
    (_use0) => {
      let version = _use0[0];
      let rest = _use0[1];
      return $result.try$(
        check(version === "1"),
        (_) => {
          return $result.try$(
            read_int(rest),
            (_use0) => {
              let index = _use0[0];
              let rest$1 = _use0[1];
              return $result.try$(
                read_int(rest$1),
                (_use0) => {
                  let count = _use0[0];
                  let rest$2 = _use0[1];
                  return $result.try$(
                    check((count > 0) && (index >= 0)),
                    (_) => {
                      return $result.try$(
                        read_drawings(rest$2, count, $List$Empty$const),
                        (_use0) => {
                          let drawings = _use0[0];
                          let rest$3 = _use0[1];
                          return $result.try$(
                            check(rest$3 === ""),
                            (_) => {
                              return $result.try$(
                                nth(drawings, index),
                                (_use0) => {
                                  let name = _use0[0];
                                  return new Ok(new Library(name, drawings));
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      );
    },
  );
}

/**
 * The saved library, or the examples if nothing usable is stored.
 */
export function load_library() {
  let $ = storage_get(storage_key);
  if ($ instanceof Ok) {
    let raw = $[0];
    let $1 = decode(raw);
    if ($1 instanceof Ok) {
      let library = $1[0];
      return library;
    } else {
      return examples_library();
    }
  } else {
    return examples_library();
  }
}

function put_chunk(acc, text) {
  return ((acc + $int.to_string($string.length(text))) + "\n") + text;
}

function index_of(loop$drawings, loop$name, loop$i) {
  while (true) {
    let drawings = loop$drawings;
    let name = loop$name;
    let i = loop$i;
    if (drawings instanceof $Empty) {
      return 0;
    } else {
      let rest = drawings.tail;
      let n = drawings.head[0];
      let $ = n === name;
      if ($) {
        return i;
      } else {
        loop$drawings = rest;
        loop$name = name;
        loop$i = i + 1;
      }
    }
  }
}

function encode(library) {
  let index = index_of(library.drawings, library.current, 0);
  let header = ((("1\n" + $int.to_string(index)) + "\n") + $int.to_string(
    $list.length(library.drawings),
  )) + "\n";
  return $list.fold(
    library.drawings,
    header,
    (acc, drawing) => {
      return put_chunk(put_chunk(acc, drawing[0]), drawing[1]);
    },
  );
}

/**
 * Write the library immediately. Each drawing's source is stored unchanged, so
 * the text the user typed is present in localStorage even when it does not parse.
 */
export function save_library(library) {
  return storage_set(storage_key, encode(library));
}

/**
 * The source of the open drawing.
 */
export function current_source(library) {
  let $ = $list.key_find(library.drawings, library.current);
  if ($ instanceof Ok) {
    let source = $[0];
    return source;
  } else {
    let $1 = library.drawings;
    if ($1 instanceof $Empty) {
      return "";
    } else {
      let source = $1.head[1];
      return source;
    }
  }
}
