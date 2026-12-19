#import "../lib.typ": *
#set page(width: 18cm, height: 24cm, margin: 0.8cm)
#set text(size: 9pt)
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))
#show raw: set text(hyphenate: false)

#canvas({
  cylinder((0.0, 1.6), 1.8, 0.8, [输入文件])
  process-box((2.2, 1.7), 1.4, 0.7, [排序])
  cylinder((4.0, 1.6), 1.8, 0.8, [输出文件])
  arrow((1.82, 2.0), (2.18, 2.0))
  arrow((3.62, 2.0), (3.98, 2.0))
  partition-bar((0.0, 0.2), ((2.4, [< t]), (2.1, [>= t]), (2.5, [?])),
    marks: ((0, [a]), (2.4 / 7, [m]), (4.5 / 7, [i]), (1, [b])))
  fraction-table((6.0, 1.0), (1.4, 1.4, 1.2),
    ([1000 英里], [1000 英里], [1 英里]),
    (none, none, [5000 年]))
  bead((7.0, 4.5), 0.5)
  bead((7.7, 4.8), 0.55)
})

#canvas({
  draw-heap((12, 20, 15, 29, 23, 17, 22), highlight: (3,), dx: 0.8, dy: 0.7)
}, length: 1cm)

#natural-figure(50mm, {
  cylinder((0.0, 0.0), 1.5, 0.7, [natural])
})

// ---- 0.3.0 新增：面板 / 纯文字 / 叉号 / 路径 / 填充椭圆 / 边样式 ----
#canvas({
  panel((0.0, 0.0), 5.6, 3.6, title: [带题头的面板])
  label-at((0.3, 0.5), [label-at 无底板文字], fs: 7pt, fill: theme.gray, anchor: "west")
  let pos = circle-pos(4, r: 1.0, cx: 2.0, cy: 2.1, base: 1)
  draw-graph(pos, (("1","2"),("2","3"),("3","4"),("4","1"),("2","4")),
    edge-styles: (pair-key("2","4"): (paint: theme.accent, thickness: 1.4pt)))
  draw-path(pos, ("1", "3"), color: theme.answer, width: 2pt)
  for (k, p) in pos { node(p, k, r: 0.22) }
  cross((4.6, 2.4), size: 0.12)
  tag(at-perp(pos.at("1"), pos.at("2"), 0.24), [w], fill: white)
})
#canvas({
  draw-ellipse((1.6, 1.4), 1.4, 0.9, fill: theme.fill2, dashed: true)
  draw-ellipse((4.2, 1.4), 1.4, 0.9, dashed: true)
  edge-label((0.2, 0.2), (3.4, 2.6), [k=0.3], k: 0.3, fs: 7pt)
})

// ---- draw-records 的框内终结符：窄域必须自动缩字，宽域必须保持原字号 ----
// 两行并排看：上面 next 域只有 0.30（缩字），下面 1.60（原样）。
#canvas({
  draw-records((0.0, 1.1), ((10, none), (20, none)), fields: ("data", "next"),
    widths: (0.8, 0.30), gap: 0.3, terminator-inside: true)
  draw-records((0.0, 0.0), ((10, none), (20, none)), fields: ("data", "next"),
    widths: (0.8, 1.60), gap: 0.3, terminator-inside: true)
})
