# strx-crush

UTF-8-safe string primitives for Crush, in one capsule. Zero capabilities.

## Why this capsule exists

Up to crush 0.14, `len(s)` counts **bytes** while `s[i]` / `str.char_at` count
**chars**, and `str.substring` is **byte-indexed** -- it panics when the index
lands inside a multi-byte character. From crush-ast#632 on, `len` and every
`str` capability count **chars**. Code that has to run on both needs one tested
bridge, and the workspace already re-writes it in several places:

| helper | re-implemented in |
|---|---|
| `chars_of` / `text_of` | args, path |
| `split_top_level` (quote/bracket-aware) | toml |
| `split_lines` | diff |
| `byte_offset` (char index -> `str.substring` index) | yaml |

And the copies drift: the `split_top_level` in toml-crush loops a char index up
to `str.len(s)` (bytes) and then calls `str.substring` with it -- on `"é,ü"` that
panics: *end byte index 1 is not a char boundary; it is inside 'é'*. One shared,
tested implementation removes that whole bug class.

## API

```crush
import strx { chars_of, text_of, char_len, byte_offset, substring_chars, split_top_level, lines, is_digit }

let cs = chars_of("héllo")         // ["h", "é", "l", "l", "o"]
let s  = text_of(cs)              // back to "héllo"
let n  = char_len("héllo")        // 5 on every crush (len() said 6 before #632)
let b  = byte_offset("héllo", 2)  // the str.substring index of char 2: 3 before #632, 2 after
let t  = substring_chars("héllo", 1, 3)   // "él", never panics
let p  = split_top_level("a, b(c, d), [e, f]", ",")   // ["a", " b(c, d)", " [e, f]"]
let ls = lines("a\r\nb\n")        // ["a", "b"]
```

- `chars_of` / `text_of` -- chars as an array and back.
- `char_len(s)` -- characters, not bytes.
- `byte_offset(s, k)` -- the index `len` and `str.substring` use for char index
  `k`, clamped to `len(s)`: a byte offset before crush-ast#632, `k` itself after.
- `substring_chars(s, a, b)` -- char-indexed substring, clamped, never panics.
- `split_top_level(s, sep)` -- split on a one-char `sep` at nesting depth 0
  outside quotes; quotes/brackets stay in the parts.
- `lines(s)` -- split on `\n`, strip `\r`, drop the empty part after a final
  newline (`"" -> []`).
- `is_digit(c)` -- ASCII `0`-`9`.

## Tests

```sh
./run-tests.sh
```

Unit cases include multi-byte round trips (`héllo`, a 4-byte emoji),
`byte_offset` slicing that holds on crush before and after #632, a UTF-8 split that the byte-indexed version cannot do, line endings;
plus the zero-capability check and `crush-pkg check`.

## License

MIT OR Apache-2.0, at your option. See LICENSE-MIT and LICENSE-APACHE.
