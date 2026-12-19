// 0.3.0 新增 API 的冒烟测试：能编译 + 位置对（靠肉眼看图）。
#import "../lib.typ": *
#set page(width: 16cm, height: 12cm, margin: 0.6cm)
#set text(size: 8pt, font: ("Libertinus Serif", "Noto Serif CJK SC"))
#show raw: set text(hyphenate: false)

// ---- 纯函数断言 ----
#let g-nw = grid-pos(3, 2, dx: 1.0, dy: 1.0)
#let g-sw = grid-pos(3, 2, dx: 1.0, dy: 1.0, origin: "sw")
#let checks = (
  ("grid-pos 默认第 0 行在上", g-nw.at("0,0").at(1) > g-nw.at("1,0").at(1), true),
  ("grid-pos origin: sw 第 0 行在下", g-sw.at("0,0").at(1) < g-sw.at("1,0").at(1), true),
  ("grid-pos 左右居中", g-nw.at("0,0").at(0) + g-nw.at("0,2").at(0), 0.0),
  ("binary-pos cy 整体平移", binary-pos(3, cy: 5.0).at("1").at(1) - binary-pos(3).at("1").at(1), 5.0),
  ("layered-pos cy 整体平移", layered-pos((("a",), ("b",)), cy: 2.0).at("b").at(1) - layered-pos((("a",), ("b",))).at("b").at(1), 2.0),
  ("lowbit(0) 不爆栈", lowbit(0), 0),
  ("as-indices 混合", as-indices((1, range(3, 5))), (1, 3, 4)),
  // chain-pos：长度 = 权，按前缀和摆点
  ("chain-pos 逐段累加", chain-pos((0.0, 0.0), (("a", 0), ("b", 3), ("c", 2))).at("c").at(0), 5.0),
  ("along 90deg 走 2", along((1.0, 1.0), 90deg, 2.0).at(1), 3.0),
  ("translate 平移字典", translate((("a": (1.0, 1.0))), dx: 2.0, dy: -1.0).at("a"), (3.0, 0.0)),
  ("translate 平移点数组", translate(((1.0, 2.0),), dx: 0.0, dy: 1.0).at(0), (1.0, 3.0)),
  // edge-get：无向查表
  ("edge-get 反向回退", edge-get((pair-key("1", "2"): 7), "2", "1"), 7),
  ("edge-get 缺省", edge-get((:), "1", "2", default: 0), 0),
  ("panel-inner 扣掉题头", panel-inner((0.0, 0.0), 4.0, 3.0, title-h: 0.5).at(2), 3.5),
)
#let fails = checks.filter(c => c.at(1) != c.at(2))

#block(
  inset: 6pt,
  stroke: if fails.len() > 0 { 1pt + red } else { 0.6pt + rgb("#2f7d32") },
)[
  #text(size: 10pt, weight: "bold")[0.3.0 API 自测：#(checks.len() - fails.len()) / #(checks.len()) 通过]
  #for f in fails [\ #text(fill: red)[FAIL #f.at(0)：期望 #repr(f.at(2)) 实得 #repr(f.at(1))]]
]

#canvas({
  // box-node：盒心 + 宽高
  box-node((1.5, 1.0), 2.0, 0.7, label: [盒心])
  box-node((1.5, 2.0), 2.0, 0.7, label: [圆角], r: 0.12, fill: theme.fill2)
  // marker：三形状
  marker((4.2, 1.0), shape: "circle", size: 0.09)
  marker((4.6, 1.0), shape: "square", size: 0.09)
  marker((5.0, 1.0), shape: "diamond", size: 0.10)
  marker((5.4, 1.0), shape: "square", size: 0.09, fill: white, stroke: 0.7pt + green)
  // draw-grid 吃 grid-cells 的返回值
  let cells = grid-cells(2, 3, x: 6.2, y: 0.3, cw: 0.7, ch: 0.5)
  draw-grid(cells, (("a", "b", "c"), ("d", "e", "f")), header: true)
  // arrow scale
  arrow((8.6, 0.9), (9.6, 0.9), scale: 1.0)
  arrow((8.6, 1.6), (9.6, 1.6), scale: 1.45)
  // tag(plate:) 别名
  tag((10.6, 0.9), [plate: white], plate: white, fs: 7pt)
  tag((10.6, 1.6), [fill: white], fill: white, fs: 7pt)
  edge-label((12.2, 0.4), (13.4, 1.6), [k], k: 0.3, fs: 7pt)
})

#canvas({
  // halo：第二道圈
  node((1.0, 1.0), [1], r: 0.26, fill: theme.fill, stroke-color: theme.accent)
  halo((1.0, 1.0), r: 0.26, gap: 0.07, color: theme.accent)
  node((2.2, 1.0), [2], r: 0.26)
  // bracket：标量版括号
  bracket(3.0, 4.6, 1.0, above: 0.3, label: [区间])
  // chain-pos：长度成比例
  let ch = chain-pos((5.6, 1.0), (("A", 0), ("B", 0.8), ("C", 1.6), ("D", 0.8)), ang: 0deg)
  for (k, p) in ch { point(p, r: 0.06); label-at((p.at(0), p.at(1) - 0.3), k, fs: 7pt) }
})
