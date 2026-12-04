# Changelog

All notable changes to this package are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/), and the project
adheres to [Semantic Versioning](https://semver.org/).

## 0.3.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
Driven by re-typesetting the 28 figures of a second textbook: every addition
below is a pattern that had to be re-invented by hand at least four times.

- Added `label()` — plain text, no plate. `tag()` is for annotations that must
  hide the line under them; titles, captions and axis labels do not want a
  white box, and every book figure ended up writing
  `content(p, text(size: ..., fill: ...)[...])` by hand instead.
  `label()` also takes `font:`, which in a Chinese book is a different family
  from the default.
- Added `panel()` (in `book`) — rounded frame with a centred title. A textbook
  figure is 2–4 of these side by side; before, each one was a raw `rect` plus a
  `content` carefully placed `h - 0.46` below the top edge.
- Added `draw-path()` — highlight a node sequence (`("1", "3", "4")`) with one
  call, trimming every segment so lines never run into the circles and putting
  the arrow head on the last segment only.
- Added `cross()` — the × that marks a deleted edge or an impossible branch.
- Added `draw-ellipse(fill:)` — filled ellipse for cluster/cut regions.
- Added `edge-label(k:)` — place an edge label by perpendicular distance
  instead of a raw `(dx, dy)`. `at-perp` already solved the trigonometry; the
  label helper still required hand-computed offsets.
- Added `draw-graph(edge-styles:)` and `label-off:` — override paint/thickness/
  dash per edge keyed by `pair-key`, and move all edge labels in one place.
  Previously emphasising two edges meant drawing them a second time.
- Added `circle-pos(base:)` — 1-based node keys for graphs numbered 1..n.
- Added `theme.rule` and `theme.faint` — frame colour and pale background for
  panels; `gray` was too dark for a frame and too light for a fill.
- Added `box-node()` (in `book`) — a box specified by centre + size, the mirror
  of `node()`. `cell()` takes a bottom-left corner, which is the wrong anchor for
  nine boxes out of ten.
- Added `marker()` — filled/hollow circle, square or diamond. Lattices need
  squares to tell "visible" from "blocked"; `dot()` only had circles.
- Added `arrow(scale:)` / `poly(scale:)`: the arrow head scale was hardcoded to
  1.45, which prints as a solid black triangle at book size.
- `stage-arrow`, `rotate-arc` and `brace` now use the same `stealth` head as
  `arrow` / `poly` (they had kept the thin `straight` V that 0.1.0 removed
  everywhere else).
- Added `grid-pos(origin: "sw")` — algorithm figures put (i, j) at the bottom
  left; the default top-down rows forced every caller to write `str(rows - 1 - r)`.
- Added `cy:` to `binary-pos` / `tree-pos` / `layered-pos`, matching `cx:`.
  `layered-pos` also gained the missing `cy` it never had.
- `draw-grid()` now accepts the dictionary returned by `grid-cells()`. The two
  names looked symmetric but were not, and the failure was an opaque
  `expected string, found integer`.
- `dashed-edges:` accepts a dictionary of `pair-key` as well as an array of
  tuples — it was the only edge option keyed one way while its neighbours were
  keyed another.
- `tag(plate:)` is an alias for `fill:`. `fill` reads like a text colour and has
  been misused at least once per author; `plate` says what it is.
- `tag(font:)` and `label(font:)`: figures in a Chinese book set a different
  family than the body default.
- Documented `theme.with-theme` swallowing typos (a misspelled key is silently
  ignored — check the rendered figure, not the source).
- Documented that the package imports `@preview/cetz`, so a machine needs that
  namespace reachable even when figment itself is installed as `@local`.

- **Renamed `dot()` to `point()`.** `dot` is a Typst math symbol: importing the
  package with `*` silently turned `$a dot b$` into the letters d-o-t, and one
  figure in the textbook printed `y = x1 − (6/4) dot y1` because of it. A
  package must not shadow a symbol that appears in the text of a figure.
- Added `node(stroke-color:)` and `node(font:)`. The stroke colour was pinned to
  `theme.node`, so "this root is the answer, draw it in red" had no expression.
- Added `halo()` — the second ring around a node (centre of gravity, diameter
  endpoints, answer start), which every tree figure was hand-rolling.
- Added `edge-get()` and made `draw-graph` / `draw-tree` use it: `pair-key` is
  directional, so an edge written `(2, 1)` silently lost its weight, class and
  dashed flag. Tables are now looked up in both orientations.
- `draw-graph` / `draw-tree` edge labels now sit on a white plate; short edges
  used to run their label through the line.
- Fixed `brace()` drawing arrow-like end marks (`mark: "straight"` renders as a
  small arrow at 0.9 pt) and always putting the label above the line.
  Added `dir: "down"`. Added `bracket(x1, x2, y, dir:)` for the scalar case —
  `brace` takes two *points*, and passing node centres put the end marks inside
  the circles.
- Added `chain-pos()` / `along()` — place a point series by edge weight
  (`(("A", 0), ("B", 20), ("C", 15))` → distances proportional to the weights).
  Tree networks whose semantics *is* length had no way to say so.
- Added `translate()` for point dictionaries and point arrays; `tree-pos` output
  had to be shifted member by member to fit a panel.
- Added `panel-inner()`: the drawable area below a panel title, as a pure
  function. `panel()` draws and cannot return, so callers reverse-engineered
  the padding from `title-dy` and occasionally put a sub-panel under the title.
- Documented: a canvas grows to fit overflowing content (one centre-anchored
  label outside the frame shifts the whole figure), `dict.map` passes values
  only, and `with-theme` silently ignores misspelled keys.

- Fixed `lowbit(0)` overflowing the stack: `calc.rem(0, 2) == 0` never ends.
  Returns 0 now. A 0-based array appears in real problem statements.
- Fixed `as-indices()` nesting sub-arrays: since Typst 0.13 `range()` returns
  an array, so `type(x) == range` never matches and `(1, range(3, 5))` produced
  `(1, (3, 4))`. Integer arrays are now flattened; `(row, col)` pairs are not.
- Tests: the assertion sheet now sets a CJK font (it rendered every Chinese
  label as tofu), and covers `lowbit(0)` and the `as-indices` shapes.

## 0.2.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).

- Added `draw-heap()`: complete binary heap from a value array, with 1-based
  `highlight:` indices and `labels: auto`.
- Added `print-theme`: black/grey book theme with 6.2 pt figure type and compact
  tree/array spacing.
- Added `book` module for textbook figures:
  - `cylinder()` — file/database cylinder;
  - `process-box()` — boxed process step;
  - `arc-arrow()` — curved arrow between array cells;
  - `partition-bar()` — quicksort-style partition bar with pointer marks;
  - `fraction-table()` — two-row dimensional-analysis table;
  - `bead()` — layered pearl for decorative covers;
  - `natural-figure()` — render a canvas at 1 unit = 1 cm, centred in a fixed width.
- `natural-figure()` encodes the rule learned from book work: scale coordinates
  by design, never scale a canvas after the fact — text does not scale with it.

## 0.1.0

First release. Requires Typst 0.13.1 and CeTZ 0.5.3.

- `tag()`: `fill` now means a background plate, `color` means text colour. Previously
  `fill` was the text colour, so every `tag(fill: white)` meant for a plate silently
  rendered white-on-white with the line still crossing the label.
- `poly()`: arrow head unified with `arrow()` (`stealth`, same scale). It used to be
  `straight` at 0.9×, visibly smaller than `arrow()` on the same figure.
- `cell-mid()`: accepts `"u"/"d"/"l"/"r"` as well as `"n"/"s"/"e"/"w"`. Passing the
  former previously fell through to a centre-point return, producing a zero-length
  line and CeTZ's opaque `cannot divide by zero`.
- `ellipse` renamed to `draw-ellipse`: `ellipse` is a Typst builtin since 0.13, and the
  export shadowed it — same class of bug as `content`.
- Removed the `line` / `rect` / `circle` / `bezier` / `content` forwards; they shadow
  builtins. Use the exported `draw` namespace instead.
- Added `util` edge geometry: `lerp`, `seg-len`, `seg-dir`, `at-perp`, `trim`.
- Added `draw-ellipse` and `cell-mid`.
- Fixed `stages-h()` drawing an arrow from the end of one row into the start of the next
  when `cols:` produced multiple rows.
- Fixed `convex-hull()` (three stacked defects, see Tests) and `cross2()` (a multi-line
  expression that Typst parsed as two statements).
- `draw-curve()`: `color` is now optional (was required).
- Removed the twelve migration-era constant aliases (`C-LINE`, `LW`, `FS`, `R`, …).
