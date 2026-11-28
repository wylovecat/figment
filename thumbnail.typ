// Repository thumbnail (square). Not part of the package entrypoint.
//   typst compile --root . thumbnail.typ --ppi 240 thumbnail.png
#import "lib.typ": *

#set page(width: 12cm, height: 12cm, margin: 0.5cm, fill: white)
#set text(size: 8pt)

// 平移一组坐标（用于把布局函数的结果摆到指定区域）
#let shift(pos, dx, dy) = {
  let o = (:)
  for (k, v) in pos { o.insert(k, (v.at(0) + dx, v.at(1) + dy)) }
  o
}

#canvas({
  // ---------- 左上：线段树 ----------
  let p = shift(binary-pos(7, dx: 0.78, dy: 0.78, cx: 0.0), 2.55, 7.90)
  for (u, v) in binary-edges(7) { edge(p.at(u), p.at(v)) }
  for (i, pos) in p {
    node(pos, i, r: 0.19, fs: 6.5pt,
      fill: if i in ("1", "2", "3") { theme.fill } else { white })
  }

  // ---------- 右上：有向图 ----------
  let V = circle-pos(5, r: 1.35, start: 90deg, cx: 8.30, cy: 8.55)
  draw-graph(V,
    (("0","1"), ("1","2"), ("2","3"), ("3","4"), ("4","0"), ("0","2")),
    directed: true, r: 0.22)

  // ---------- 左下：DP 表与数组 ----------
  draw-grid((0.25, 3.60),
    (("", "0", "1", "2"), ("0", 0, 1, 2), ("1", 1, 2, 3), ("2", 2, 3, 4)),
    cw: 0.52, ch: 0.34, header: true, highlight: ((2, 2),), value-fs: 6.5pt)
  draw-array((0.25, 2.60), (3, 1, 4, 1), cw: 0.52, ch: 0.36, highlight: 2, fs: 6.5pt)

  // ---------- 右下：凸包 ----------
  let pts = (
    (6.60, 3.15), (8.85, 3.30), (9.15, 4.55), (7.55, 5.05), (6.45, 4.30), (7.70, 4.05),
  )
  draw-polygon(pts, fill: theme.fill2)
  draw-polygon(convex-hull(pts), weight: 1.1pt, color: theme.accent)
  draw-points(pts)

  // ---------- 右下：复杂度曲线 ----------
  draw-axes((6.75, 0.55), 2.35, 1.45, x-max: 4, y-max: 8,
    x-ticks: 2, y-ticks: 2, tick-fs: 5.5pt)
  draw-curve(sample-fn(x => x * x / 2, (0.0, 4.0), (0.0, 8.0), (6.75, 9.10), (0.55, 2.00)))
  draw-curve(
    sample-fn(x => 2 * x, (0.0, 4.0), (0.0, 8.0), (6.75, 9.10), (0.55, 2.00)),
    dashed: true,
  )
})
