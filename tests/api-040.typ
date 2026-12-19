// 0.4.0 新增能力的编译验证 + 视觉检查页。
// 重点不是"能编译"，而是"画出来对不对"，所以每一项都单独摆开。
//
// 运行：typst compile --root . tests/api-040.typ "/tmp/api040-{p}.png"
#import "../lib.typ": *
#set page(width: 17cm, height: 24cm, margin: 0.7cm)
#set text(size: 9pt)
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))

#let cap(body) = block(above: 0.2em, below: 1.2em,
  text(size: 7.5pt, fill: theme.gray)[#body])

// ---- 1. draw-graph 的两端缩进：箭头必须停在圆外 ----
// 修复前箭头圆心到圆心画，stealth 头会压在圆的描边上。
#canvas({
  let pos = ("a": (0.0, 1.5), "b": (1.6, 1.5), "c": (0.0, 0.0), "d": (1.6, 0.0))
  draw-graph(pos, (("a","b"),("a","d"),("b","d"),("c","d")),
    directed: true, r: 0.24)
})
#cap[1 · `draw-graph` 现在把两端各缩进 `r`，箭头不压圆环；显式 `r:` 也参与缩进。]

// ---- 2. draw-arc 的 dashed：过程图的虚线边 ----
#canvas({
  let pos = ("a": (0.0, 1.5), "b": (1.6, 1.5), "c": (0.0, 0.0), "d": (1.6, 0.0))
  for (u, v) in (("a","b"),("a","d")) { draw-arc(pos, u, v, dashed: true, color: theme.gray) }
  for (u, v) in (("b","d"),("c","d")) { draw-arc(pos, u, v) }
  draw-vertices(pos)
})
#cap[2 · `draw-arc(dashed: true)`：BFS/拓扑排序里"这条边已经走过"。缺这个参数时只能退回 `draw-graph`，而它拿不到两端缩进。]

// ---- 3. theme.arrow-scale：书版小字号下的箭头 ----
#canvas({
  let pos = ("a": (0.0, 1.0), "b": (0.0, 0.0))
  draw.content((1.6, 0.5), text(size: 7pt)[print-theme（0.85）])
  arrow((0.0, 0.8), (0.0, 0.2), t: print-theme)
  node(pos.at("a"), [a], t: print-theme)
  node(pos.at("b"), [b], t: print-theme)
}, length: 1cm)
#cap[3 · `print-theme.arrow-scale = 0.85`：6–7pt 正文里 1.45 的头是一个压住圆环的黑三角。]

// ---- 4. state-strip：过程图的"状态表"写法 ----
// 先声明各阶段状态，包负责排成表格；draw-fn 只画一格。
#let pos4 = ("a": (0.0, 1.1), "b": (1.3, 1.1), "c": (0.0, 0.0), "d": (1.3, 0.0))
#state-strip(
  (
    (done: (), live: (("a","b"),("a","d"),("b","d"),("c","d")), cap: [(a) 进 a]),
    (done: (("a","b"),), live: (("a","d"),("b","d"),("c","d")), cap: [(b) 弹出 a]),
    (done: (("a","b"),("a","d")), live: (("b","d"),("c","d")), cap: [(c) 弹出 b]),
    (done: (("a","b"),("a","d"),("b","d")), live: (("c","d"),), cap: [(d) 弹出 d]),
  ),
  (s, t) => canvas({
    for (u, v) in s.done {
      draw-arc(pos4, u, v, r-a: 0.18, r-b: 0.18, dashed: true, color: t.gray, t: t)
    }
    for (u, v) in s.live { draw-arc(pos4, u, v, r-a: 0.18, r-b: 0.18, t: t) }
    draw-vertices(pos4, t: t)
  }),
  cap-fn: (s, t) => s.cap,
)
#cap[4 · `state-strip(states, draw-fn)`：状态用表声明、图只写一次，且整条不跨页。]

// ---- 5. draw-path / draw-heap 在 arrow-scale 改变后仍一致 ----
#canvas({
  let pos = circle-pos(4, r: 0.95, cx: 1.4, cy: 1.2, base: 1)
  draw-graph(pos, (("1","2"),("2","3"),("3","4"),("4","1")))
  draw-path(pos, ("1", "3"), arrow-end: true, color: theme.accent)
  draw-heap((12, 20, 15, 29, 23), cx: 5.2, cy: 1.0, dx: 0.72, dy: 0.62)
})
#cap[5 · `draw-path(arrow-end:)` 与 `draw-heap` 的箭头跟随 `theme.arrow-scale`，不再各自写死 1.45/1.1。]

// ---- 6. state-strip(cols:) 换行后，标注必须跟着自己的格子 ----
// 曾经直接按列填 table，5 个状态按 3 列排时第二行的格子落到第三列下，
// 标注串行到 (0)(1)(2) 那一行，视觉上完全对不上。
#state-strip(
  range(5).map(i => (n: i, cap: [第 #i 格])),
  (s, t) => canvas({ cell((0.0, 0.0), 0.7, 0.5, label: [#s.n], t: t) }),
  cap-fn: (s, t) => s.cap,
  cols: 3,
)
#cap[6 · `state-strip(cols: 3)` 排成两行时，每个标注仍在自己的格子正下方。]

// ---- 7. draw-arc(bend:)：平行边 / 重边 ----
// 无向图里 c、d 之间两条边是同一个点对，只能靠 bend 一上一下拱开；
// CeTZ 没有"两点之间曲线"的图元，早期只能手写 bezier 控制点。
#canvas({
  let pos = ("c": (0.0, 0.0), "d": (1.7, 0.0))
  draw-arc(pos, "c", "d", r-a: 0.20, r-b: 0.20, directed: false, bend: 0.32)
  draw-arc(pos, "c", "d", r-a: 0.20, r-b: 0.20, directed: false, bend: -0.32)
  draw-arc(pos, "c", "d", r-a: 0.20, r-b: 0.20, directed: true, bend: 0.0)
  draw-vertices(pos, labels: ("c": $c$, "d": $d$))
}, length: 1cm)
#cap[7 · `draw-arc(bend:)` 把 c↔d 的两条重边拱成一上一下；`bend: 0` 仍是直线。]

// ---- 8. strike-edge()：边上打 ×（该边被否决）----
// 图 10.25(d) 的 1-5 边、10.26(5) 的 1-5 边都是这种符号。
// 位置与权重数字错开：× 在 32%，数字在 62%。
#canvas({
  let pos = ("1": (0.0, 1.5), "5": (1.2, 0.0), "2": (2.4, 1.5))
  for (a, b, w) in (("1","5",6), ("2","5",5), ("1","2",3)) {
    draw-arc(pos, a, b, r-a: 0.18, r-b: 0.18, directed: false)
    edge-label(pos.at(a), pos.at(b), [#w], at-t: 0.62, fs: 6pt)
  }
  strike-edge(pos.at("1"), pos.at("5"), at: 0.32)
  draw-vertices(pos, labels: ("1": [1], "2": [2], "5": [5]))
}, length: 1cm)
#cap[8 · `strike-edge(a, b, at:)` 在边上打 ×；配合 `edge-label(at-t:)` 与权重错开。]

// ---- 9. edge-label-pair()：边两侧各一个标注 ----
// 残留网络图每条边要挂"流量/容量"和"残余容量"，分居两侧。
// 手写两次 edge-label(k: ±d) 时两个 d 极易写成不等的数，两行字就不对称。
#canvas({
  let pos = ("s": (0.0, 1.2), "a": (0.0, 0.0))
  draw-arc(pos, "s", "a", r-a: 0.18, r-b: 0.18)
  edge-label-pair(pos.at("s"), pos.at("a"),
    text(underline("2/2")), text(style: "italic")[0], k: 0.22, fs: 6pt)
  draw-vertices(pos, labels: ("s": $s$, "a": $a$))
}, length: 1cm)
#cap[9 · `edge-label-pair` 只给一个 `k`，两侧自动对称。]

// ---- 10. panel-row()：并排小图整幅不跨页 ----
// 手写 grid 拼的并排图，Typst 会在页底把它拆成两半：
// 上半页只剩圆弧，下半页只剩圆弧，题注还留在上一页。
#figure(
  panel-row(2, gutter: 8mm,
    canvas({ node((0.0, 0.0), [1]); node((1.2, 0.0), [2]); edge((0.18, 0.0), (1.02, 0.0)) }, length: 1cm),
    canvas({ node((0.0, 0.0), [3]); node((1.2, 0.0), [4]); edge((0.18, 0.0), (1.02, 0.0)) }, length: 1cm),
    text(size: 6pt)[(a) 左], text(size: 6pt)[(b) 右],
  ),
  caption: [10 · `panel-row` 与 `grid` 参数一致，但整块 breakable: false。],
)

// ---- 11. clip-halfplane() / halfplane-intersect()：半平面交 ----
// 输入是逆时针多边形，每条边的**左侧**为保留侧。
// 校验：把五条边当半平面求交，应精确还原原顶点。
#{
  let V = ((0.55, -1.55), (2.85, -0.75), (3.55, 1.05), (1.75, 2.45), (-0.55, 1.55))
  let planes = ()
  for i in range(V.len()) {
    planes.push((V.at(i), V.at(calc.rem(i + 1, V.len()))))
  }
  let frame = ((-3.0, -3.5), (6.0, -3.5), (6.0, 4.0), (-3.0, 4.0))
  let got = halfplane-intersect(planes, start: frame)
  assert(got.len() == 5, message: "期望 5 个顶点，得到 " + str(got.len()))
  for g in got {
    assert(V.any(v => calc.abs(v.at(0) - g.at(0)) < 1e-6
                       and calc.abs(v.at(1) - g.at(1)) < 1e-6),
      message: "顶点不匹配：" + repr(g))
  }
  // 单条半平面：方向向上 (0,-1)→(0,1)，**左手**边是 x<0，应保留西半。
  let box = ((-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0))
  let west = clip-halfplane(box, (0.0, -1.0), (0.0, 1.0))
  assert(west.len() == 4)
  for p in west { assert(p.at(0) <= 1e-9, message: "被切到了错误的一侧") }
  // 反过来走 → 保留东半
  let east = clip-halfplane(box, (0.0, 1.0), (0.0, -1.0))
  for p in east { assert(p.at(0) >= -1e-9, message: "反向后应保留东半") }

  canvas({ draw-polygon(got, fill: theme.fill2) }, length: 1cm)
}
#cap[11 · `halfplane-intersect` 逐条裁切；断言校验它精确还原输入多边形（含法向方向）。]

// ---- 12. line-intersect() / side-of()：半平面交的判定量 ----
// 队列尾部的 k = L2∩L3、队首的 z = L1∩L2、无用的 r = L4∩L5，
// 都是"交点落在某条有向直线的哪一侧"这个判定。
#{
  // 两条线交于 (1,1)
  let k = line-intersect((0.0, 0.0), (2.0, 2.0), (0.0, 2.0), (2.0, 0.0))
  assert(k != none, message: "应相交")
  assert(calc.abs(k.at(0) - 1.0) < 1e-9 and calc.abs(k.at(1) - 1.0) < 1e-9,
    message: "交点算错：" + repr(k))
  // 平行 → none
  assert(line-intersect((0.0, 0.0), (1.0, 1.0), (0.0, 1.0), (1.0, 2.0)) == none,
    message: "平行应返回 none")
  // 侧判定：向上走的线上方点 (0,0)->(0,1)，左侧是 x<0
  assert(side-of((-1.0, 0.5), (0.0, 0.0), (0.0, 1.0)) > 0)
  assert(side-of((1.0, 0.5), (0.0, 0.0), (0.0, 1.0)) < 0)

  canvas({
    let P = ((0.0, 1.4), (1.4, 0.0), (1.4, 1.4))
    draw-polygon(P, fill: theme.fill2)
    marker(k, shape: "circle", size: 0.05)
  }, length: 1cm)
}
#cap[12 · `line-intersect` 求交点（平行给 none），`side-of` 判左右侧 —— 半平面交的两个判定量。]

// ---- 13. cell-map() / draw-cell-map()：字符串地图 ----
// 迷宫/棋盘/状态网格用「字符串行」表达，改一格只改一个字符。
#{
  let map = (
    ".....",
    "..#..",
    "..o..",
  )
  let spec = cell-map(map, ("#": rgb("#4b5159"), "o": rgb("#cdd0d6")))
  // 两个非空格：# 在 (1,2)，o 在 (2,2)
  assert(spec.len() == 2, message: "应只有 2 个着色格，得到 " + str(spec.len()))
  assert(spec.at(0).ch == "#" and spec.at(0).row == 1 and spec.at(0).col == 2)
  assert(spec.at(1).ch == "o" and spec.at(1).row == 2 and spec.at(1).col == 2)

  canvas({
    draw-cell-map(map, ("#": rgb("#4b5159"), "o": rgb("#cdd0d6")),
      cw: 0.26, t: theme)
  }, length: 1cm)
}
#cap[13 · `cell-map` 把字符串地图转成着色格列表；`draw-cell-map` 负责画。]

// ---- 14. draw-interval-bars()：活动安排 / 区间覆盖 ----
// (标签, 开始, 结束, 是否冲突)；冲突时右端画 ×
#canvas({
  draw-interval-bars(
    (
      (1, 1.0, 2.8, false),
      (2, 0.0, 3.4, true),
      (3, 3.0, 4.6, false),
      (4, 4.8, 6.6, true),
      (5, 6.8, 8.4, false),
    ),
    unit: 0.30, row-h: 0.44, bar-h: 0.14, fs: 6pt, t: theme,
  )
}, length: 1cm)
#cap[14 · `draw-interval-bars` 用数据画区间条；第 4 个字段为 true 时右端打 ×。]

// ---- 15. draw-bezier-arc()：格子间的推导弧 ----
// 递推式示意图：Min[i] 由 Min[i-1] 推出，弧从 i 格下方绕到 i+1 格。
#canvas({
  let x0 = 0.0
  let cw = 0.34
  let ch = 0.30
  let vals = ("0", "1", "2", "3", "4")
  for i in range(vals.len()) {
    draw.rect((x0 + i * cw, 0.0), (x0 + (i + 1) * cw, ch),
      fill: white, stroke: theme.line)
    draw.content((x0 + (i + 0.5) * cw, ch / 2), text(size: 6pt)[#vals.at(i)])
  }
  // 短弧（相邻格）与长弧（跨 4 格）应当都能正确拱起
  draw-bezier-arc(x0, cw, 0.0, 0, 1, drop: 0.22, t: theme)
  draw-bezier-arc(x0, cw, 0.0, 0, 4, drop: 0.40, t: theme)
}, length: 1cm)
#cap[15 · `draw-bezier-arc` 画相邻格与跨格两种推导弧；弧高由 `drop` 控制。]

// ---- 16. right-angle()：直角标记 ----
// 垂足、对称点的中垂足、投影落点都要用。手写要算两条单位向量再平移。
#canvas({
  let O = (0.0, 0.0)
  let A = (0.60, 1.05)
  let B = (1.60, 0.24)
  let denom = B.at(0) * B.at(0) + B.at(1) * B.at(1)
  let t = (A.at(0) * B.at(0) + A.at(1) * B.at(1)) / denom
  let F = (B.at(0) * t, B.at(1) * t)          // A 在 OB 上的垂足
  arrow(O, A, t: theme)
  arrow(O, B, t: theme)
  draw.line(A, F, stroke: (paint: theme.gray, dash: "dashed"))
  // 直角在 F 处，两条边分别指向 A 与 B 的方向
  right-angle(F, A, B, size: 0.09, t: theme)
}, length: 1cm)
#cap[16 · `right-angle(corner, one, two)` 在 corner 处画直角方框。]

// ---- 17. draw-halfplane-lines()：半平面边界线成组绘制 ----
// 自动裁到 frame 内（否则线头伸出会撑大 canvas），末端加箭头，编号沿法向偏出。
#{
  let frame = ((0.0, 0.0), (2.2, 0.0), (2.2, 1.6), (0.0, 1.6))
  let k = (0.8, 0.6)
  // 手算一下保留侧：这个断言确认 halfplane-intersect 与绘制用的是同一套约定
  let poly = halfplane-intersect(
    ((k, (k.at(0) + 1.0, k.at(1) + 0.3)),
     (k, (k.at(0) + 1.0, k.at(1) + 0.95))),
    start: frame,
  )
  assert(poly.len() >= 3, message: "两条线应切出非空区域")

  canvas({
    draw-halfplane-lines(
      ((k, (k.at(0) + 1.0, k.at(1) + 0.30), [1]),
       (k, (k.at(0) + 1.0, k.at(1) + 0.95), [2]),
       (k, (k.at(0) - 1.0, k.at(1) + 0.95), [3], true)),
      frame, t: theme)
    draw-polygon(poly, fill: theme.fill2)
  }, length: 1cm)
}
#cap[17 · `draw-halfplane-lines` 自动裁切、加箭头、编号；虚线项传第 4 个字段。]

// ---- 18. tree-pair()：旋转前后两棵树并排 ----
// 平衡树章节的旋转图基本都是这个模板；两棵树叶数不同时手写很容易左右错位。
#canvas({
  tree-pair(
    ("k": ("o", "b"), "o": ("a", "x")), "k",
    ("o": ("a", "k"), "k": ("x", "b")), "o",
    arrow-label: [左旋], gap: 0.95,
    fills: ("k": theme.fill, "o": theme.fill, "x": theme.fill),
    r: 0.13, fs: 6pt, t: theme,
  )
}, length: 1cm)
#cap[18 · `tree-pair` 并排两棵树、中间箭头与标注；两棵树按包围盒自动对齐。]

// ---- 19. tree-chain()：多棵树串联（Splay 的 zig-zig / zig-zag 要三棵）----
#canvas({
  tree-chain(
    (
      (("e": ("c", "f"), "c": ("x", "d"), "x": ("a", "b")), "e"),
      (("c": ("x", "e"), "x": ("a", "b"), "e": ("d", "f")), "c"),
      (("x": ("a", "c"), "c": ("b", "e"), "e": ("d", "f")), "x"),
    ),
    gap: 0.80, dx: 0.42, dy: 0.40,
    fills: ("e": theme.fill, "c": theme.fill, "x": theme.fill),
    r: 0.115, fs: 5.5pt, t: theme,
  )
}, length: 1cm)
#cap[19 · `tree-chain` 串三棵树，每两棵之间自动放箭头；`tree-pair` 是它取两个的特例。]
