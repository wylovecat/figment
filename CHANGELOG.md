# Changelog

All notable changes to this package are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/), and the project
adheres to [Semantic Versioning](https://semver.org/).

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
