// ============================================================
// figment · book
// 技术书常见但不是“算法结构”的图元：文件柱、流程框、弧形箭头、
// 划分条、量纲分式表、珍珠点，以及按自然厘米尺寸排版图的包装器。
//
// 这些函数全部调用 draw.*，因此不返回值；坐标请先用纯函数算好。
// ============================================================
#import "@preview/cetz:0.5.3": canvas, draw
#import draw: *
#import "theme.typ": theme
#import "prim.typ": cell, arrow, tag, draw-ellipse

/// 文件 / 数据库柱：左下角 + 宽高，顶部椭圆，底部下弧。
#let cylinder(pos, w, h, label, size: 8pt, ry: 0.10, fill: white, t: theme) = {
  let (x, y) = (pos.at(0), pos.at(1))
  rect((x, y), (rel: (w, h)), fill: fill, stroke: none)
  line((x, y), (x, y + h), stroke: t.lw + t.line)
  line((x + w, y), (x + w, y + h), stroke: t.lw + t.line)
  let pts = range(13).map(i => {
    let a = calc.pi * i / 12
    (x + w / 2 - w / 2 * calc.cos(a), y - ry * calc.sin(a))
  })
  line(..pts, stroke: t.lw + t.line)
  draw-ellipse((x + w / 2, y + h), w / 2, ry, t: t)
  if label != none {
    content((x + w / 2, y + h * 0.55), text(size: size, fill: t.text)[#label])
  }
}

/// 流程框：与 cell 同尺寸，居中放一段文字。
#let process-box(pos, w, h, label, size: 8pt, fill: white, t: theme) = {
  cell(pos, w, h, fill: fill, t: t)
  if label != none {
    content((pos.at(0) + w / 2, pos.at(1) + h / 2),
      text(size: size, fill: t.text)[#label])
  }
}

/// 数组格之间的二次弧线箭头；rise 是相对端点抬高量。
#let arc-arrow(a, b, rise: 0.45, weight: 0.7pt, color: none, t: theme) = {
  let c = if color == none { t.line } else { color }
  let steps = 18
  let (ax, ay) = (a.at(0), a.at(1))
  let (bx, by) = (b.at(0), b.at(1))
  let cx = (ax + bx) / 2
  let cy = calc.max(ay, by) + rise
  let pts = range(steps + 1).map(i => {
    let u = 1 - i / steps
    let v = i / steps
    (u * u * ax + 2 * u * v * cx + v * v * bx,
     u * u * ay + 2 * u * v * cy + v * v * by)
  })
  line(..pts, stroke: weight + c,
    mark: (end: "stealth", fill: c, scale: 1.14))
}

/// 划分条：segments = ((宽度, 标签), …)，marks = ((比例, 标签), …)。
/// 比例 0..1 相对整条长度；指针从条下方引出。
#let partition-bar(pos, segments, marks: (), h: 0.58, fs: 8pt, t: theme) = {
  let (x0, y0) = (pos.at(0), pos.at(1))
  let total = segments.fold(0.0, (a, s) => a + s.at(0))
  let x = x0
  for (w, label) in segments {
    rect((x, y0), (rel: (w, h)), fill: white, stroke: 0.7pt + t.line)
    if label != none {
      content((x + w / 2, y0 + h / 2), text(size: fs, fill: t.text)[#label])
    }
    x += w
  }
  for (fx, label) in marks {
    let mx = x0 + fx * total
    arrow((mx, y0 - 0.03), (mx, y0 - 0.42), t: t)
    if label != none {
      content((mx, y0 - 0.60), text(size: fs * 0.95, fill: t.text)[#label])
    }
  }
}

/// 上下两行的分式表（量纲分析、单位换算）。
/// widths 为各列宽度；top/bottom 中的 none 表示空格。
#let fraction-table(pos, widths, top, bottom, h: 0.66, fs: 7.4pt, t: theme) = {
  let (x, y) = (pos.at(0), pos.at(1))
  let total = widths.fold(0.0, (a, b) => a + b)
  line((x, y), (x + total, y), stroke: 0.6pt + t.line)
  line((x, y + h / 2), (x + total, y + h / 2), stroke: 0.6pt + t.line)
  line((x, y + h), (x + total, y + h), stroke: 0.6pt + t.line)
  let acc = x
  for (i, w) in widths.enumerate() {
    if i > 0 {
      line((acc, y), (acc, y + h), stroke: 0.6pt + t.line)
    }
    let a = if i < top.len() { top.at(i) } else { none }
    let b = if i < bottom.len() { bottom.at(i) } else { none }
    if a != none { content((acc + w / 2, y + h * 0.72), text(size: fs, fill: t.text)[#a]) }
    if b != none { content((acc + w / 2, y + h * 0.27), text(size: fs, fill: t.text)[#b]) }
    acc += w
  }
  line((acc, y), (acc, y + h), stroke: 0.6pt + t.line)
}

/// 珍珠：深色底圆 + 珠体 + 左上高光 + 右下暗点。
#let bead(center, r, base: rgb("#F2EEE4"), shade: rgb("#C9C2B4"),
          edge: rgb("#CFC7B8"), t: theme) = {
  let (x, y) = (center.at(0), center.at(1))
  circle((x + 0.05, y - 0.08), radius: r, fill: shade, stroke: none)
  circle((x, y), radius: r, fill: base, stroke: 0.5pt + edge)
  circle((x - r * 0.28, y + r * 0.32), radius: r * 0.42, fill: white, stroke: none)
  circle((x + r * 0.30, y - r * 0.25), radius: r * 0.18, fill: shade, stroke: none)
}

/// 按“自然厘米”排版：body 里的 1 单位 = 1cm，不做坐标缩放。
/// 这是给技术书插图的推荐入口，避免“坐标缩小、字号不变”的挤压。
#let natural-figure(width, body) = align(center,
  block(width: width, canvas(length: 1cm, body)))
