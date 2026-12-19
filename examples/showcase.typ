// figment 总览示例：两页看完全部主要能力。
//
// 在包目录内编译（示例文案是中文，需要机器上装有中文字体）：
//   typst compile --root . examples/showcase.typ "docs/preview-{p}.png"
// 在引用本包的项目里：
//   #import "@preview/figment:0.20.0": *
#import "../lib.typ": *

#set page(width: 17cm, height: 26cm, margin: 0.7cm)
#set text(size: 9pt)

#let cap(body) = block(
  above: 0.2em, below: 1.0em,
  text(size: 7.5pt, fill: theme.gray)[#body],
)

// ---------- 1. 二叉堆层序布局 ----------
#canvas({
  let p = binary-pos(7, dx: 1.15, dy: 0.9)
  for (u, v) in binary-edges(7) {
    edge(p.at(u), p.at(v))
  }
  for (i, pos) in p {
    node(pos, i, r: 0.24)
    badge(pos, [#depth-of(int(i))], dir: "ne", gap: 0.28)
  }
})
#cap[1 · `binary-pos(n)` 只算坐标、`binary-edges(n)` 只给父子边；层序徽标在布局完成后补画。]

// ---------- 2. 通用树布局 ----------
#canvas({
  let ch = (
    "A": ("B", "C"),
    "B": ("D", "E"),
    "C": ("F",),
    "E": ("G",),
  )
  let t = tree-pos(ch, root: "A", dx: 1.05, dy: 0.8)
  for (u, v) in tree-edges(ch) {
    edge(t.pos.at(u), t.pos.at(v))
  }
  for (k, pos) in t.pos {
    node(pos, k, r: 0.25)
  }
})
#cap[2 · `tree-pos(children, root:)` 返回 `(pos:, depth:)`，深度可用于分层配色。]

// ---------- 3. 图 ----------
#canvas({
  let V = circle-pos(6, r: 1.45, start: 90deg, cx: 0.0, cy: 1.45)
  let E = (
    ("0", "1"), ("1", "2"), ("2", "3"), ("3", "4"), ("4", "5"),
    ("1", "4"), ("0", "5"),
  )
  draw-graph(V, E, directed: true)
})
#cap[3 · `circle-pos(n)` 圆周均布，`draw-graph` 只声明边；需要 DFS 边分类时给 `edge-class:`。]

// ---------- 4. 数组与多域链表 ----------
#canvas({
  draw-array((0.0, 1.35), (3, 1, 4, 1, 5, 9), cw: 0.6, ch: 0.55,
    highlight: range(2, 4))
  // draw-array / draw-records 的首参是**左下角坐标**（不是 array-pos 的返回值）
  // next 域要够宽：框内的 NULL 在 8pt 下约 0.59cm，0.45 的域会被压到放不下
  draw-records((0.0, 0.0), ((10, none), (20, none), (30, none)),
    fields: ("data", "next"), widths: (0.8, 0.68), gap: 0.4,
    terminator-inside: true)
})
#cap[4 · `highlight:` 接区间 / 列表 / 下标；`draw-records` 的多域结点自动切分。]

// ---------- 5. 栈与队列 ----------
#canvas({
  draw-stack((0.0, 0.0), (3, 1, 4, 1), label-top: [栈顶], w: 1.9)
  // 队列左缘要给「出队」箭头和它的标注留位，否则会和栈的「栈底」叠字
  draw-queue((4.75, 0.0), (1, 4, 1, 5), cw: 1.4, ch: 0.8)
})
#cap[5 · `draw-stack` / `draw-queue` 自带进出箭头与端点标注。]

// ---------- 6. DP 表 ----------
#canvas({
  draw-grid(
    (0.0, 0.0),
    (
      ("", "j=0", "j=1", "j=2"),
      ("i=0", 0, 1, 2),
      ("i=1", 1, 2, 3),
      ("i=2", 2, 3, 4),
    ),
    cw: 0.72, ch: 0.4, header: true, highlight: ((2, 2),),
  )
})
#cap[6 · `draw-grid` 的表头行自动加粗浅底，`highlight:` 标出当前格。]

// ---------- 7. 多阶段过程 ----------
#canvas({
  stages-h(3, (i, off) => {
    let (x, y) = off
    for k in range(3) {
      cell((x + 0.3 + k * 0.8, y + 0.7), 0.8, 0.5,
        label: [#(i * 3 + k + 1)],
        fill: if k == i { theme.fill } else { white })
    }
  }, pw: 3.0, ph: 1.9, gap: 0.7, y: 0.0)
})
#cap[7 · `render(i, offset)` 里写局部坐标，包负责平移与 a/b/c 编号。]

// ---------- 8. 坐标轴与曲线 ----------
#canvas({
  draw-axes((0.0, 0.0), 5.4, 2.6, x-max: 8, y-max: 16,
    x-ticks: 4, y-ticks: 4, x-label: $n$, y-label: $f(n)$)
  draw-curve(sample-fn(x => x * x / 4, (0.0, 8.0), (0.0, 16.0), (0.0, 5.4), (0.0, 2.6)))
  draw-curve(
    sample-fn(x => 2 * x, (0.0, 8.0), (0.0, 16.0), (0.0, 5.4), (0.0, 2.6)),
    dashed: true,
  )
  draw-legend((5.9, 2.3), (([$n^2 \/ 4$], theme.line), ([$2n$], theme.line)))
})
#cap[8 · `sample-fn` 负责采样与越界截断，不必手写缩放系数；`draw-legend` 白底遮线。]

// ---------- 9. 计算几何 ----------
#canvas({
  let pts = ((1.0, 1.0), (3.6, 0.85), (4.0, 2.6), (2.2, 3.1), (1.1, 2.4), (2.1, 1.8))
  draw-polygon(pts, fill: theme.fill2)
  draw-points(pts)
  draw-polygon(convex-hull(pts), weight: 1.3pt, color: theme.accent)
})
#cap[9 · `convex-hull` 返回逆时针顶点序，可直接喂给 `draw-polygon`。]

// ---------- 10. 底层图元 ----------
#canvas({
  let a = (0.3, 0.5)
  let b = (4.6, 1.5)
  let (p, q) = trim(a, b, r: 0.28)
  edge(p, q)
  node(a, [A], r: 0.28)
  node(b, [B], r: 0.28)
  // tag 的 fill 是**底板**（压住下面的线），color 才是字色
  tag(at-perp(p, q, 0.30), [w=2], fs: 7pt, fill: white)
  tag(at-perp(p, q, -0.30), [c=7], fs: 7pt, fill: white)

  draw-ellipse((2.45, 2.35), 1.0, 0.40)
  tag((2.45, 2.35), [省略的子树], fs: 7.5pt)
})
#cap[10 · `trim` 让连边不压结点，`at-perp` 把标注放在边的法向一侧，`tag(fill:)` 是底板。]

// ---------- 11. 技术书图元：文件柱 / 流程框 / 弧形箭头 ----------
#canvas({
  cylinder((0.0, 1.2), 1.7, 0.75, [输入文件])
  process-box((2.1, 1.25), 1.4, 0.68, [排序])
  cylinder((3.9, 1.2), 1.7, 0.75, [输出文件])
  arrow((1.72, 1.58), (2.08, 1.58))
  arrow((3.52, 1.58), (3.88, 1.58))
  arc-arrow((0.25, 0.55), (0.75, 0.55), rise: 0.5)
})
#cap[11 · `cylinder` / `process-box` / `arc-arrow` 覆盖“文件—程序—文件”和格间搬移。]

// ---------- 12. 划分条 + 量纲表 + 珍珠 ----------
#canvas({
  partition-bar((0.0, 1.45), ((0.45, [$t$]), (2.2, [$?$]), (1.8, [$< t$]), (1.6, [$>= t$])),
    marks: ((0, [$l$]), (0.45 / 6.05, [$i$]), (2.65 / 6.05, [$m$]), (1, [$u$])))
  // 上标（英里³）会抬高行盒，行高给小了会顶穿上边框
  fraction-table((0.0, -0.45), (1.35, 1.35, 1.15, 1.5), h: 0.82,
    ([1000 英里], [1000 英里], [1 英里], [20 英里³]),
    (none, none, [5000 年], none))
  bead((7.4, 1.7), 0.42)
  bead((8.0, 1.55), 0.48)
  bead((8.5, 1.25), 0.40)
})
#cap[12 · `partition-bar` / `fraction-table` / `bead`，后者用于封面或题花。]

// ---------- 13. 堆 + 自然尺寸排版 ----------
#natural-figure(60mm, {
  draw-heap((12, 20, 15, 29, 23, 17, 22), highlight: (3,))
})
#cap[13 · `draw-heap` 直接吃层序值数组；`natural-figure` 固定 1 单位 = 1cm，不缩放字号。]

// ---------- 14. 面板 + 纯文字 + 叉号 + 路径高亮 ----------
#canvas({
  panel((0.0, 0.0), 5.8, 3.7, title: [带题头的面板])
  label-at((0.3, 0.45), [label-at：不压线的纯文字], fs: 7pt, fill: theme.gray, anchor: "west")
  let pos = circle-pos(4, r: 0.92, cx: 3.3, cy: 1.75, base: 1)
  draw-graph(pos, (("1","2"),("2","3"),("3","4"),("4","1"),("2","4")),
    edge-styles: (pair-key("2","4"): (paint: theme.gray, dash: "dashed")))
  draw-path(pos, ("1", "3"), color: theme.accent, width: 1.6pt)
  for (k, p) in pos { node(p, k, r: 0.22) }
  cross((5.05, 2.05), size: 0.11)
})
#canvas({
  draw-ellipse((1.5, 1.1), 1.25, 0.75, fill: theme.fill2, dashed: true)
  draw-ellipse((3.9, 1.1), 1.25, 0.75)
  edge-label((0.3, 0.25), (2.6, 2.0), [k=0.28], k: 0.28, fs: 7pt)
})
#cap[14 · `panel` 一张图 2–4 块是技术书常态；`draw-path` 一次高亮整条结点序列，`cross` 标被删的边。]
