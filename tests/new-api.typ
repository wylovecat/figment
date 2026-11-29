#import "../lib.typ": *
#set page(width: 18cm, height: 24cm, margin: 0.8cm)
#set text(size: 9pt)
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
