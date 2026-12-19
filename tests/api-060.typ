// 0.20.0：根据两份真实讲义反馈的修复与新增能力。
// 覆盖：命名遮蔽、输入校验、轴编号、边标注换侧、通用图例、
// cell-map 的字典值（底色 + 标记）、默认格宽一致、canvas padding 说明。
//
// 运行：typst compile --root . tests/api-060.typ "/tmp/api060-{p}.png"
#import "../lib.typ": *
#set page(width: 17cm, height: 28cm, margin: 0.7cm)
#set text(size: 9pt)
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))

#let cap(body) = block(above: 0.2em, below: 1.2em,
  text(size: 7.5pt, fill: theme.gray)[#body])

// ============ 1. import * 不再遮住内建 label / strike ============
// figment 的纯文字函数叫 label-at，边上 × 叫 strike-edge。
#figure(rect(width: 20pt, height: 10pt), caption: [内建 label 可用])
#label("figment-test-fig")

内建删除线：#strike[lala]；figment 的 `label-at` 仍在：
#canvas({
  label-at((0.0, 0.0), [label-at], fs: 7pt)
}, length: 1cm)

#figure(
  canvas({
    label-at((0.0, 0.0), [纯文字], fs: 7pt)
  }, length: 1cm),
  caption: [figment label-at],
) <figment-label-at>

#cap[1 · `import *` 之后内建 `#label("…")` 与 `#strike[…]` 仍可用；本包的纯文字标注改名为 `label-at`，边上打 × 改名为 `strike-edge`。]

// ============ 2. with-theme 校验未知键 ============
#{
  let t = with-theme(theme, (fs: 7pt, cw: 0.5))
  assert.eq(t.fs, 7pt)
  assert.eq(t.cw, 0.5)
  // 合法键通过；拼错键的编译失败用例放在 tests/expect-fail/ 由 run.sh 检查。
}
#cap[2 · `with-theme` 接受合法覆盖并保留其余键；拼错的键（如 `fssm`）现在会直接断言失败，不再静默忽略。]

// ============ 3. draw-cell-map 默认格宽与 draw-grid 一致 ============
// 两张图都只传 theme 默认的 cw/ch；格子应当上下对齐。
#canvas({
  draw-cell-map(("o.", ".."), ("o": theme.fill))
  draw-grid((2.2, 0.0), (("a", "b"), ("c", "d")))
})
#cap[3 · `draw-cell-map` 的 `cw` 也走 `none → theme.cw`，与 `draw-grid` 的默认格宽一致，不再出现 0.34/0.66 的暗中错位。]

// ============ 4. cell-map 校验各行等长 ============
#{
  let spec = cell-map(("o.", ".."), ("o": (fill: theme.fill, mark: "dot")))
  assert.eq(spec.len(), 1)
  assert.eq(spec.at(0).row, 0)
  assert.eq(spec.at(0).col, 0)
  assert.eq(spec.at(0).fill, theme.fill)
  assert.eq(spec.at(0).mark, "dot")
  // 短行失败的编译用例放在 tests/expect-fail/ 由 run.sh 检查。
}
#cap[4 · `cell-map` 现在校验每行等长；`colors` 的值可写成 `(fill: …, mark: "dot")` 字典，底色和格心标记一次表达。]

// ============ 5. grid / cell-map 的行列轴编号 ============
// 6×6 可见性方阵：gcd(i,j)=1 的格子填底色，可见格中心一个点，
// 行列编号 1..6，列编号在上方（也可放下方）。
#canvas({
  let n = 6
  let map = range(n).map(i => range(n).map(j =>
    if calc.gcd(i + 1, j + 1) == 1 { "o" } else { "." }).join(""))
  let colors = ("o": (fill: theme.fill2, mark: "dot", mark-size: 0.055))
  draw-cell-map(map, colors, row-labels: range(1, n + 1).map(str),
    col-labels: range(1, n + 1).map(str))
})
#cap[5 · `draw-cell-map(row-labels:, col-labels:)` 把 1..6 的编号放在格子外；`draw-grid` 也接受同样的参数。]

#canvas({
  draw-grid((0.0, 0.0), (("a", "b", "c"), ("d", "e", "f")),
    row-labels: ("r1", "r2"), col-labels: ("c1", "c2", "c3"),
    col-label-side: "bottom", header: true)
})
#cap[5b · `draw-grid(row-labels:, col-labels:, col-label-side: "bottom")`；`draw-grid` 同样可吃 `grid-cells()` 的返回值。]

// ============ 6. canvas(padding:) 留白（文档示例） ============
#canvas(padding: (top: 5pt, bottom: 6pt), {
  let pos = circle-pos(3, r: 0.8, base: 1)
  draw-graph(pos, (("1", "2"), ("2", "3"), ("3", "1")),
    weights: (pair-key("1", "2"): [1], pair-key("2", "3"): [1],
              pair-key("3", "1"): [1]))
})
#cap[6 · 外沿标注用 `canvas(padding:)` 留白，而不是再包一层 `pad`。]

// ============ 7. 边标注换侧 ============
#canvas({
  let pos = ("a": (0.0, 1.2), "b": (1.7, 1.2), "c": (0.85, 0.2))
  draw-graph(pos, (("a", "b"), ("b", "c"), ("c", "a")),
    weights: (pair-key("a", "b"): [1], pair-key("b", "c"): [2],
              pair-key("c", "a"): [3]),
    edge-styles: (
      pair-key("a", "b"): (side: -1),
      pair-key("b", "c"): (side: 1),
      pair-key("c", "a"): (side: -1),
    ))
})
#cap[7 · `draw-graph(edge-styles: (…: (side: -1)))` 把边标注放到另一侧，默认 `+1` 为左法线侧；边分类字母会自动落在标注的反侧。]

// ============ 8a. 通用 legend 与三类 swatch ============
#{
  let sw1 = cell-swatch(fill: theme.fill, stroke: theme.lw-thin + theme.node)
  let sw2 = line-swatch(color: theme.accent, dashed: true)
  let sw3 = dot-swatch(color: theme.line)
  assert.eq(sw1.kind, "cell")
  assert.eq(sw2.kind, "line")
  assert.eq(sw3.kind, "dot")
}
#canvas({
  legend((0.2, 2.0), (
    (swatch: cell-swatch(fill: theme.fill,
      stroke: theme.lw-thin + theme.node), label: [看得见]),
    (swatch: line-swatch(color: theme.accent, dashed: true), label: [对角线]),
    (swatch: dot-swatch(color: theme.line), label: [可见格]),
  ), frame: true)
})
#cap[8a · 通用 `legend(pos, ((swatch: …, label: …), …))`；`cell-swatch` / `line-swatch` / `dot-swatch` 分别画色块、线段、实心点。]

// ============ 8b. cell-map 同时表达底色与标记 ============
#canvas({
  let map = ("o.o", ".o.", "o.o")
  draw-cell-map(map, (
    "o": (fill: theme.fill, mark: "dot"),
    ".": (fill: theme.faint),
  ), cw: 0.42, row-labels: ("1", "2", "3"), col-labels: ("1", "2", "3"))
})
#cap[8b · 一张字符地图同时给出底色与格心标记，不必再 `for c in cell-map(...)` 手点 `point(cells.centers…)`。]
