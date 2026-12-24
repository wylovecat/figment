# Changelog

All notable changes to this package are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/), and the project
adheres to [Semantic Versioning](https://semver.org/).

## Unreleased

### Fixed

- `theme.font` now reaches every built-in text label, not only `node` / `cell` /
  `tag` / `label-at`. `box-node`, `process-box`, `panel`, `cylinder`,
  `partition-bar`, `fraction-table`, `brace`, `draw-array`, `draw-records`,
  `draw-stack`, `draw-queue`, `draw-points`, `draw-halfplane-lines`, `draw-graph`,
  `draw-arc` labels, `draw-matrix` labels/headers/notes/marks, plot labels,
  `state-strip` captions, `draw-cell-map` marks, `draw-heap`, `tree-chain` and
  others now add `text-opts(none, t)` to their `text(...)`
  calls, matching the existing `tag` / `label-at` behaviour. A `theme.font` of
  `none` still falls back to the document font as before.

## 0.20.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged). Fixes from two real lecture-note
figures: a weighted 3-cycle drawn with `draw-graph` and a 6×6 visibility matrix
drawn with `draw-cell-map`.

### Breaking

- **`label` is now `label-at` and `strike` is now `strike-edge`.** Both old
  names shadowed Typst builtins under `import *`: `#label("my-fig")` resolved to
  figment's `label(pos, body, …)` and failed with `missing argument: body`, and
  `#strike[lala]` resolved to figment's `strike(a, b, …)` and failed with
  `missing argument: b`. The README's "nothing shadows a Typst builtin" rule is
  now true for these two as well. All in-repo call sites, tests and examples were
  renamed.

### Fixed

- `with-theme(base, patch)` now asserts that every patch key exists in `base`.
  A typo such as `(fssm: 9pt)` used to compile and change nothing; it now fails
  with `figment: unknown theme key fssm`.
- `draw-cell-map` now falls back to `theme.cw` when `cw:` is omitted, matching
  `draw-grid` (the two defaults were 0.34 and 0.66). `ch` still defaults to `cw`.
- `cell-map` and `draw-cell-map` validate that every row is a string of the same
  length. The error names the offending 0-based row and expected width, e.g.
  `figment: cell map row 1 has 1 chars, expected 3`, instead of silently
  dropping the missing cells.
- `draw-grid(grid-cells(…))` used the top row's corner as if it were the grid's
  bottom-left, placing the table `(rows-1)·ch` too high and disagreeing with
  `grid-cells().centers`. It now normalizes both forms to the same origin;
  `draw-grid((x, y), …)` is unchanged.
- `draw-graph` labels on the wrong side can now be flipped without dropping
  `weights:`: `edge-styles` entries accept `side: +1 / -1`. The default is `+1`
  (left-normal side); `-1` flips both the edge label and the edge-class letter.

### Added

- `draw-grid` and `draw-cell-map` accept `row-labels:` / `col-labels:` plus
  `row-label-side:` (`"left"` / `"right"`), `col-label-side:` (`"bottom"` /
  `"top"`), `label-fs:`, `label-color:`, `label-gap:` and `font:`. Row/column
  indexes sit just outside the cells and participate in the canvas bbox, so the
  "numbers around a grid" no longer need hand-computed coordinates.
- `cell-map` values can be dictionaries: `("o": (fill: theme.fill, mark: "dot"))`.
  `mark` accepts `"dot"` / `"circle"`, `"square"`, `"diamond"`, `"cross"` / `"x"`,
  or arbitrary content, with optional `mark-color`, `mark-size`, `mark-shape`.
  `cell-map` returns `fill` / `mark` / `mark-color` / `mark-size` / `mark-shape` fields and
  `draw-cell-map` renders the marks at cell centres, so one character map can
  express both background and marker.
- Added a general `legend(pos, items)` for mixed legends whose items are
  `(swatch: …, label: …)`, plus pure swatch constructors `cell-swatch` /
  `box-swatch`, `line-swatch` and `dot-swatch` for filled boxes, line segments
  and solid markers. `legend(frame: true)` draws a white plate (optional
  `frame-w:`); the existing curve-only `draw-legend` still accepts its old
  `((label, color), …)` rows and now delegates new-style swatch rows to
  `legend`.
- README: the "canvas grows to hold whatever you draw" section now documents
  CeTZ's `canvas(padding: (top: …, bottom: …))` for outer-edge labels, and the
  theme section explains the new `with-theme` key check.
- `tests/api-060.typ` covers the feedback items, and `tests/expect-fail/` plus
  `tests/run.sh` verify that the unknown-theme-key and short-map-row cases fail
  with the intended messages.

## 0.19.1

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged). Fixes the published previews and
one figure helper; the first version of this package published to Typst Universe.

- `draw-records(terminator-inside: true)` wrote the null pointer at a fixed size,
  so a `next` field narrower than the word (`NULL` is ≈0.59 cm at 8 pt) spilled
  over the cell border. It now measures the label against the field width and
  shrinks it to fit; the new `terminator-pad` (default 0.04) is the side margin.

### Fixed (repo, not package API)

- `docs/preview-*.png` were last rendered at 0.4.0 and had **missing-glyph
  boxes** for most Chinese characters. The source is fine: Typst draws a missing
  glyph as `.notdef` and still exits 0, so a machine without a CJK font silently
  produces "corrupted"-looking images. Both previews are re-rendered from the
  current tree, and `tests/run.sh` now renders a CJK probe twice (normal vs.
  `--ignore-system-fonts`) and fails if the two match — that can only happen
  when the machine cannot draw those characters.
- The showcase put `draw-queue` close enough to `draw-stack` that the "出队"
  label overlapped the stack's "栈底" label; the queue now starts at 4.75.
- `fraction-table`'s last cell (`20 英里³`) had its superscript clipped by the
  top rule. The showcase passes a taller `h` and a wider last column.
- The showcase rendered 3 pages while the README promised two; the page is now
  26 cm so it fits on two again, and stale `0.3.0` import comments in it are
  updated.
- README: the import version was still 0.17.0, and nine exported helpers
  (`tree-chain`, `tree-pair`, `draw-interval-bars`, `draw-cell-marks`,
  `bracket`, `right-angle`, `draw-bezier-arc`, `panel-letters`, `center-pos`)
  had no entry at all. All 124 exports are now listed; the `draw-matrix`
  parameters added in 0.19.0 are documented, and the preview section says why a
  missing CJK font silently ships boxes.

## 0.19.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
The rest of the book's table-shaped helpers, migrated onto `draw-matrix`:
21 more figures (knapsack 7.6–7.11, KMP 9.2–9.4). Each migration was diffed
against the previous render, and the gaps found while diffing became API.

- `draw-matrix` takes `right-labels` / `right-gap` — a label column to the
  right of the grid (the knapsack traceback's `x_1 = 1 … x_4 = 0`).
- `draw-matrix` takes `header-fs` / `right-fs`. The second label tier is
  annotative and is usually set smaller than the first; one `label-fs` for
  everything was wrong in both directions (7.11 wants 6.5pt formulas beside
  7pt indices).
- `draw-matrix` takes `frame: false`, and `none` now means **no cell at all**
  while `""` still means framed-and-blank. Needed wherever two rows have
  different lengths: the KMP pattern row is padded to `S`'s width, and the
  padding must not render as empty boxes.
- Added `draw-cell-marks(pos, row, items, side:)` — per-cell verdict symbols
  (`√` / `×`) with no arrow. `draw-cursors` points at a cell and labels an
  index; this just places a glyph under it.

Notes from the migrations, kept because they will bite again:

- Where a source figure used a **colour-only** stroke, pass colour-only.
  `t.lw-thin + color` renders a visibly thinner grid than CeTZ's default width,
  and that was the entire visible difference in two of the four migrations.
- `draw-matrix`'s `row-gap` is label clearance, not the spacing between grid
  rows — that is `mx-cells(gap:)`. Confusing the two put a gap between the KMP
  rows that the original did not have.
- One helper was **deliberately left unmigrated**: the merge-sort comparison
  rows (6.7) have no cell frames, a colon after each label, and hand-tuned
  cursor clearance. Forcing them through `draw-matrix` pushed the cursors into
  the row below. Not every one-off is a duplicate.

## 0.18.1

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
Caught while migrating the book's LCS table onto 0.18.0's `draw-matrix`: the book
gave the two axes **different** clearances (row side 0.14 / 0.28, column side
0.46 / 0.56). One shared `label-gap` could not express that, and the table came
out 2 mm too tight above the grid.

- `draw-matrix` takes `row-gap` / `col-gap` and `row-tier-gap` / `col-tier-gap`.
  All four fall back to the existing `label-gap` / `tier-gap`, so 0.18.0 call
  sites are unaffected.
- `row-title` now sits in the corner: same column as `row-header`, on row 0's
  baseline. That is where an axis name belongs (`X =` beside the `X` character
  column), and it means `row-header`'s first entry should be empty -- the corner
  cell is empty anyway.
- tests/api-050.typ case 3 uses the per-axis gaps.

Also verified during the migration, and left as-is rather than "fixed":

- `cell-stroke` must stay colour-only where the source figure used colour-only.
  Passing `t.lw-thin + color` renders a visibly thinner grid; the book's LCS
  table had used the default width.
- The suffix-array table (`mx-cells(gap:)` + `draw-row-slashes`) migrated to a
  **pixel-identical** page. The LCS table shifts by about 1 px because the new
  label extents change the figure's natural bounding box under `align(center)`;
  content is identical, so it was left alone.

## 0.18.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the DP chapter's tables (7.6–7.15) plus the suffix-array doubling table (9.6,
9.7) and the merge-sort cursor rows (6.7). Twelve figures, all of the same shape:
a grid whose *value* is the least interesting part -- what carries the meaning is
the **axis around it** (row indices, the characters of `X` and `Y`, `w_i = 2, v_i = 6`)
and the **annotations over it** (which cell a value came from, which cursor is where,
which two rows get concatenated).

Reused as one-offs, none of that was worth an API. Written twelve times, the row
geometry was recomputed twelve times, and `y - r * h - h / 2` got the sign wrong
more than once.

- Added `mx-cells(rows, cols, cw:, ch:, gap:)` — pure layout for a row-major grid
  whose row 0 is at the top. Returns `corner` / `center` keyed `"r,c"`, plus
  `w`/`h`/`gap`/`total-w`/`total-h`. `gap` is the empty band *between* rows, for
  figures that draw something in it.
- Added `draw-matrix(pos, values, ...)` — the grid plus two tiers of axis labels
  on each side (`row-labels`/`row-header`, `col-labels`/`col-header`), axis names
  (`row-title`/`col-title`), per-cell overrides (`cell-text`), and underline
  `highlight`. Empty string and `none` both mean "framed but blank".
- Added `draw-cell-arrows(pos, arrows)` — "this cell's value came from that one".
- Added `draw-row-slashes(pos, pairs)` — concatenation marks between adjacent rows,
  drawn in the `gap` band so they cannot cross the cells.
- Added `draw-cursors(pos, row, items, side:)` — the `i = 0` / `j = 3` arrows,
  `"above"` pointing down and `"below"` pointing up.
- Added `draw-node-notes(pos, notes)` — extra labels hung beside each node
  (`key`/`text`/`at`/`anchor`). The segment-tree figure needs three things per node
  (interval inside, subtree sum, array index) and there was no way to say that.
- tests/api-050.typ: eight cases, each reproducing a real figure from the book.

Two constraints this API makes explicit rather than silently getting wrong:

- `draw-cursors` occupies roughly `h * 0.75` plus the label height. On a row that
  has rows beneath it, the row pitch must be widened with `mx-cells(gap:)` first,
  or the arrow lands inside the next row's cells. Rows at the top (`side: "above"`)
  or bottom (`side: "below"`) need no gap.
- `draw-row-slashes` needs that same `gap`: with `gap: 0` the rows are flush and the
  diagonal has nowhere to go but through one of them.

Numbers reaching `underline()` raise "expected content, found integer", so
`draw-matrix` normalises `int`/`float` to strings before underlining and leaves
anything already content (math, rich text) alone.

## 0.17.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the Splay rotation cases (5.16–5.18). The single-rotation figure needed two
trees, but zig-zig and zig-zag each need **three**: before, after the first
rotation, after the second. 0.16.0's `tree-pair` could not express that.

- Added `tree-chain(items, labels:)`. `items` are `(children, root)` pairs;
  each tree is laid out independently with `tree-pos` and the chains are joined
  by their own bounding boxes, so a rotation that changes the leaf count cannot
  misalign the next tree.
- `tree-pair` is now a thin wrapper over `tree-chain`, so the two-tree call sites
  (5.13 and every future single rotation) keep working unchanged.
- tests/api-040.typ: the three-tree zig-zig case.
## 0.16.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the Treap rotation figure (5.13), the first of five-or-so "before / after a
rotation" figures in the balanced-tree chapter (5.13, 5.16, 5.17, 5.18, 5.20).

- Added `tree-pair(before, before-root, after, after-root, arrow-label:)`.
  Lays out each tree with `tree-pos`, aligns them by their actual bounding box,
  draws both, and puts an arrow with a label in the gap. Written by hand, the two
  trees drift apart as soon as their leaf counts differ, which is exactly what a
  rotation does.
- `x` / `y` offset parameters, because a render function cannot be wrapped in
  `translate(...)` -- that needs content, and returning content would violate the
  package's rule that drawing functions return nothing.
- Two Typst traps worth recording, both hit while writing this:
  * `calc.min` / `calc.max` are awkward to pass to `fold`; a plain loop over the
    points is clearer and does not break.
  * `dict.map` passes values only, so shifting every point needs
    `.pairs().map(((k, p)) => ...).to-dict()`; and dictionary membership is
    `k in dict`, not `dict.contains(k)`.
- tests/api-040.typ: the left-rotation case with three highlighted nodes.
## 0.15.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the half-plane-intersection process figure (11.15), which needed the same
"clip a boundary line into the panel, arrow its end, put the number beside it"
code that 11.14, 11.16 and 11.17 had each written by hand.

- Added `draw-halfplane-lines(lines, frame, num-fs:)`. Lines are `(a, b, label)`
  or `(a, b, label, dashed)`; each is clipped to `frame`, arrowed at its forward
  end, and numbered perpendicular to itself.
- Both pitfalls were recurring: an unclipped line reaches past the panel and
  inflates the canvas's natural size, so side-by-side panels come out different
  heights; and a number placed along the line's own direction lands on the line.
  Clipping to the frame and offsetting along the normal fixes both, once.
- tests/api-040.typ gains the case, including a dashed line and an assertion
  that the same `(a, b)` pair yields a non-empty region through
  `halfplane-intersect` (i.e. drawing and geometry agree on which side is kept).
## 0.14.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the vector/line basics in 11.1: projection onto a line, the mirror point,
and the intersection of two lines. The same tiny square had now been hand-drawn
three times.

- Added `right-angle(corner, one, two, size:)`. Every perpendicular in a geometry
  figure needs it: the foot of a perpendicular, the midpoint foot of a mirror
  point, the landing point of a projection. Hand-drawn it means computing two
  unit vectors and offsetting along each -- and the direction was got wrong at
  least once per figure.
- `draw.line` had to be prefixed here too. This is the fourth module where
  `import draw: *` shadows a Typst builtin used inside it (`grid`, `align`,
  `rect`, `line`). Any new figment module should be assumed to need `draw.*`
  until proven otherwise.
- tests/api-040.typ gains the projected-foot case.
## 0.13.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From four consecutive states of the same coin-change DP table (7.1–7.3).

- Added `draw-bezier-arc(left, cw, base, from-i, to-i, drop:)`. Recurrence
  diagrams are mostly this: an arrow arching under the table from cell i to cell
  j, saying "this entry was derived from that one". Adjacent cells and
  four-cells-apart cells both occur in the same figure. Hand-drawn, the two
  bezier control points and the arrow position had to be recomputed per figure
  and per gap width.
- The parameters carry no defaults and must be passed **positionally**: Typst
  rejects `left:`, `cw:` etc. for parameters declared without default values,
  and the error message suggests removing the name, which reads like a typo
  rather than a language rule.
- Also recorded: CeTZ has no `draw.path`. A single curve is `bezier(p0, p1, c1,
  c2)`; there is no polyline-with-arrow shortcut.
- tests/api-040.typ gains the short-arc / long-arc case.
## 0.12.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From three figures in one round: a line/plane intersection, a Fenwick tree
diagram, and an activity-selection chart. The first two used existing pieces; the
third exposed a loop that keeps getting rewritten.

- Added `draw-interval-bars(items, unit:, row-h:, bar-h:, fs:)`. Activity
  selection, interval covering, timelines and Fenwick layers are all "one
  horizontal bar per row, positioned by (start, end), labelled on the left,
  sometimes ×-ed on the right". Items are `(label, start, end, clash)`. The one
  real decision -- whether a bar starts at `start*w` or `(start-1)*w`, i.e.
  whether the data is 0- or 1-based -- is now made in one place instead of per
  figure.
- The Fenwick diagram (5.28) needed no new API: `lb(x)` plus `draw.rect` and
  draw-order taken care of (lines first, otherwise the bars cover them).
- tests/api-040.typ gains the interval-bars case.

## 0.11.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From an A*-search grid (4.6) and the confidence curve (1.1). The grid exposed a
mapping that was being rewritten by hand each time; the curve only needed
existing plot functions.

- Added `cell-map(map, colors)` and `draw-cell-map(...)`. Maze / board / state
  grids are best described as an array of strings, one character per cell: you
  edit one character to move a wall, and rows and columns line up by
  construction. What was still manual was turning characters into fills --
  an `enumerate` over `enumerate` over a color lookup, repeated per figure.
  `cell-map` produces the list (row, col, ch, fill); `draw-cell-map` renders it
  on top of `grid-cells`.
- `draw-cell-map` is render-only, per the package's core rule. The first draft
  returned the grid geometry and immediately failed with
  `cannot join array with dictionary` inside `canvas({..})` -- a drawing
  function cannot also be a pure function.
- Both `rect` and `line` had to be written `draw.rect` / `draw.line` here: this
  file does `import draw: *`, and CeTZ exports its own. Same trap as the
  `grid`/`align` case documented in 0.8.0; it is easy to reintroduce in any new
  module.
- tests/api-040.typ asserts the produced cell list (count, order, coordinates).

## 0.10.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the half-plane-intersection deque figures (11.16–11.18), where every panel
hinges on one computed intersection and one side test.

- Added `line-intersect(a1, b1, a2, b2)` -- intersection of two lines given by
  point pairs, `none` when parallel. The deque figures annotate k = L2∩L3,
  z = L1∩L2 and r = L4∩L5; each is what decides whether a half-plane is deleted.
  These were the last coordinates being computed by hand.
- Added `side-of(p, a, b)` -- which side of the directed line a→b a point falls
  on (>0 left, <0 right, ≈0 on it). This is the predicate the algorithm actually
  evaluates ("is k outside L4?"), so the figure and the code now agree.
- Notes from drawing the same kind of panel three times: the initial polygon
  handed to `halfplane-intersect` must be *tight* around the region. A generous
  frame is not clipped away — it becomes part of the shaded area, so the figure
  shows a big trapezoid where the book shows a small cell.
- tests/api-040.typ gains exact-value assertions for both (including the
  parallel case and both sides).

## 0.9.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the half-plane intersection figures: the package could clip a *line* to a
convex polygon, but not clip a polygon by a half-plane -- which is the operation
the algorithm actually performs on screen.

- Added `clip-halfplane(poly, a, b, side:)` and `halfplane-intersect(planes)`.
  Sutherland-Hodgman: keep the left side of the directed line a→b (or `side:
  "right"`), returning the new vertex array (possibly empty). Feeding a CCW
  polygon's own edges back through the clipper reproduces it exactly, which is
  what the new assertion in `tests/api-040.typ` checks.
  `clip-line-convex` remains for the opposite direction (line → inside polygon,
  used by `hatch-segments`).
- Documented a sign trap worth spelling out, because it cost a full debugging
  round: for a CCW polygon the inward normal on edge a→b is **(-dy, dx)**, not
  (dy, -dx). The wrong sign does not error -- it silently clips the region *out*
  until the first non-degenerate intersection collapses to nothing, and the
  visible symptom is vertices flying off to the canvas border.
- Tests: `tests/api-040.typ` gains both an exact-reproduction assertion and a
  single-half-plane direction assertion (left vs right).
## 0.8.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the geometry chapter: three figures in a row got sliced by the page break,
and one of them exposed a shadowing trap worth documenting.

- Added `panel-row(cols, gutter:, row-gutter:, ..cells)`. `state-strip` locks
  itself with `breakable: false`, but a hand-written `grid` of side-by-side
  panels does not -- and two 55mm circles at the bottom of a 141mm page get cut
  in half, leaving an arc on each page and the caption stranded above. Panels
  are now a first-class thing you declare rather than a grid you assemble.
- **Documented a shadowing trap**: `src/process.typ` imports `draw: *`, and CeTZ
  exports its own `grid` and `align` with *different* signatures. Writing plain
  `grid(...)` inside that module fails with `missing argument: to`, reported at
  the grid call, which reads as if Typst's own `grid` were broken. Use
  `std.grid` / `std.align` inside modules that do `import draw: *`. The README
  previously warned about `line` / `rect` / `circle` / `content` / `range` only.
- Tests: `tests/api-040.typ` gains a `panel-row` case.

## 0.7.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the max-flow figures (Ford-Fulkerson residual network, Dinic degree
counting), where every edge carries two labels on opposite sides.

- Added `edge-label-pair(a, b, left, right, k:, at-t:)`. A residual-network edge
  shows "flow/capacity" on one side and "residual capacity" on the other. Written
  by hand as two `edge-label` calls, the two offsets were typed independently and
  ended up unequal (0.20 vs 0.22), so the two numbers sat at different distances
  from the line and the pair looked sloppy. One `k` now sets both, symmetric by
  construction.

## 0.6.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From redrawing the MST figures (prim / kruskal), where every panel marks one
candidate edge as rejected and every panel has a weight on every edge.

- Added `strike(a, b, at:)` -- the small × drawn *on* an edge to mean "this
  candidate was rejected". Every MST / Dijkstra / max-flow diagram has it, and
  hand-placing it goes wrong the same way every time: the edge midpoint is both
  the natural place for the × and the default place for the weight label, so
  they land on top of each other. `strike` takes an edge-parameter position and
  pairs with `edge-label(at-t:)` so the two never collide.
- Fixed `edge-label(at-t:)` being ignored when `k:` was absent. It fell back to
  the midpoint plus `off`, so moving the label along the edge silently did
  nothing unless you also passed a perpendicular offset. `at-t` now always
  positions along the edge, `k` always offsets perpendicular to it, and the two
  compose the way the parameter names promise.

## 0.5.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
From the same re-drawing pass: the Euler-tour figure needed two *parallel* edges
between one pair of nodes, which the package could not express at all.

- Added `draw-arc(bend:)`. A positive/negative bend bows the edge to one side, so
  two edges over the same pair of nodes become two arcs instead of one line.
  CeTZ has no "curve between two points" primitive, so callers were writing
  `bezier` with hand-computed control points; `draw-arc` already owned the
  edge trimming that a curved edge also needs, so the parameter belongs there.
  A bent edge still honours `r-a`/`r-b` (both ends leave the ring at the right
  angle), `dashed:`, `directed:` and `label:`, and its label sits on the curve's
  apex rather than on the chord.
- Added `label-off` to `draw-arc`, mirroring `draw-graph`: shift the label
  horizontally without touching the curve geometry.

## 0.4.0

Requires Typst 0.15 and CeTZ 0.5.3 (unchanged).
Driven by re-drawing the graph chapter of a Chinese competitive-programming
textbook whose scanned bitmaps were showing at 110–180 DPI in a vector body.
Every fix below is a defect that made those figures visibly wrong, not a
convenience.

- **`draw-graph` now trims both ends of every edge by the node radius.** It used
  to draw centre-to-centre, so the `stealth` arrow head of an incoming edge landed
  *on* the circle's stroke and printed as a small black wedge straddling the ring.
  This was the single most visible defect in the re-drawn figures. Pass `trim-r: 0`
  to restore the old centre-to-centre behaviour; `trim-r` otherwise defaults to
  `r` (the actual node radius you passed, not the theme default).
- Added `draw-arc(dashed:)` (and `weight:`). BFS/topological-sort process figures
  mark "this edge has already been consumed" with dashes. Without this parameter
  the only way to dash an arc was `draw-graph(dashed-edges:)`, which cannot trim
  its ends — the two features were mutually exclusive.
- Added `theme.arrow-scale`, and made `arrow` / `poly` / `stage-arrow` /
  `rotate-arc` / `draw-path` / `draw-heap` all read it instead of hardcoding
  1.45 / 1.1 / 1.2 / 0.76×. At 6–7 pt figure type the 1.45 head prints as a solid
  triangle wider than the line gap; `print-theme` now sets `arrow-scale: 0.85`.
  An explicit `scale:` still wins.
- Added `state-strip()` (in `process`). Declare the per-stage states as data and
  write the drawing once; the package lays the stages out in a row. `stages-h/v`
  ask for a `render(i, offset)` closure *and* a separate state array, so each
  caller re-derived the same `at(i)` indexing and then converted local
  coordinates for every annotation by hand. In practice authors were not using
  `stages-h` at all — they wrote a three-row `table` themselves. `state-strip` is
  that table, with the indexing done once.
  The strip is `breakable: false` on purpose: a three-row table that splits
  leaves the figure on one page and its `Q={…}` captions on the next.
- Fixed `state-strip(cols:)` scrambling the layout when the stages wrap. Typst
  fills a `table` **column by column**, so handing it N cells for `columns: c`
  walks down each column instead of across each row: with 5 stages and
  `cols: 3`, stages 3 and 4 landed under column 3 and the captions ran
  `(0)(1)(2) / (3)(4)` in two separate rows, visually disconnected from their
  cells. The strip now slices the stages row by row and pads the short last row.
- Added `draw-heap(cx:, cy:)`. `binary-pos` has taken `cx`/`cy` since 0.3.0 but the
  wrapper did not forward them, so a second heap in the same canvas could not be
  placed without drawing it from a raw `binary-pos` + `draw-tree` pair.
- Tests: `tests/api-040.typ` renders one example per fix above, including the
  arrow-trim and the dashed arc at book type size.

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
