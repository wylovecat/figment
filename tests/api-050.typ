// 0.18.0 新增：按"列/行标签 + 三类注记"抽象出来的表 API。
// 每一项都来自技术书里实际画过的图，逐一摆开做视觉检查。
//
// 运行：typst compile --root . tests/api-050.typ "/tmp/api050-{p}.png"
#import "../lib.typ": *
#set page(width: 17cm, height: 30cm, margin: 0.7cm)
#set text(size: 9pt)
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))

#let cap(body) = block(above: 0.2em, below: 1.2em,
  text(size: 7.5pt, fill: theme.gray)[#body])

// ============ 1. mx-cells：纯函数，第 0 行在最上面 ============
// 注意 markup 里的裸 { } 是**字面花括号**，不会被当代码执行；要 #{ } 才是代码块。
#{
  let pos = mx-cells(3, 4, cw: 0.5, ch: 0.5)
  assert.eq(pos.cols, 4)
  assert.eq(pos.w, 0.5)
  assert.eq(pos.total-w, 2.0)
  assert.eq(pos.total-h, 1.5)
  // 第 0 行的左下角就在 y - h；第 2 行再低两格
  assert.eq(pos.corner.at("0,0"), (0.0, -0.5))
  assert.eq(pos.corner.at("2,0"), (0.0, -1.5))
  // 中心比左下角各多半个格
  assert.eq(pos.center.at("0,0"), (0.25, -0.25))
  // gap 只拉开行距，不影响列
  let g = mx-cells(3, 4, cw: 0.5, ch: 0.5, gap: 0.25)
  assert.eq(g.corner.at("1,0"), (0.0, -1.25))
  assert.eq(g.corner.at("0,1"), (0.5, -0.5))
}
#cap[1 · `mx-cells` 是纯函数：行列坐标可断言，`gap` 只拉开行距。]

// ============ 2. 背包 DP 表：列号 + 行号 + 行侧公式 + 格间箭头 ============
// 对应书里图 7.6 / 7.10 / 7.11。
#canvas({
  let pos = mx-cells(5, 10, cw: 0.42, ch: 0.40)
  let dp = (
    (0,0,0,0,0,0,0,0,0,0),
    (0,0,6,6,6,6,6,6,6,6),
    (0,0,6,6,6,9,9,9,9,9),
    (0,0,6,6,6,9,9,9,11,11),
    (0,0,6,6,6,9,9,10,11,11),
  )
  draw-matrix(pos, dp,
    col-labels: range(10).map(str),
    row-labels: range(5).map(str),
    row-header: ("", $w_1=2, v_1=6$, $w_2=3, v_2=3$,
                     $w_3=6, v_3=5$, $w_4=5, v_4=4$),
    highlight: ((3, 8), (4, 7)),
  )
  // 两种写法都要能用：四元组，或「点对」形式
  draw-cell-arrows(pos, ((1, 0, 2, 3), ((3, 2), (4, 5))), color: theme.accent)
}, length: 1cm)
#cap[2 · `draw-matrix` 一次画完列号/行号/行侧公式；`highlight` 加下划线，`draw-cell-arrows` 补"取自哪格"（这里 (1,0)→(2,3) 与 (3,2)→(4,5)，两种写法都试）。]

// ============ 3. LCS 表：两档轴标签 + 轴名 ============
// 对应书里图 7.12 / 7.15。
#canvas({
  let xs = ("a", "b", "c", "f", "b", "c")
  let ys = ("a", "b", "f", "c", "a", "b")
  let pos = mx-cells(7, 7, cw: 0.40, ch: 0.40)
  let lcs = (
    (0,0,0,0,0,0,0),
    (0,1,1,1,1,1,1),
    (0,1,2,2,2,2,2),
    (0,1,2,2,3,3,3),
    (0,1,2,3,3,3,3),
    (0,1,2,3,3,3,4),
    (0,1,2,3,4,4,4),
  )
  draw-matrix(pos, lcs,
    col-labels: range(7).map(str),
    col-header: ("", ..ys),
    col-title: $Y =$,
    row-labels: range(7).map(str),
    row-header: ("", ..xs),
    row-title: $X =$,
    highlight: ((6, 6),),
    // 两侧留白本就不同：行侧只有"下标+字符"，列侧字符行还要离表格更远
    row-gap: 0.14, row-tier-gap: 0.28,
    col-gap: 0.46, col-tier-gap: 0.56,
  )
}, length: 1cm)
#cap[3 · 两档轴标签 + 两侧独立留白（`row-gap`/`col-gap`）；轴名落在角落格，所以 `row-header` 第 0 项要留空。]

// ============ 4. 倍增表：行间斜线 ============
// 对应书里图 9.6。斜线必须落在行间空隙里，所以 mx-cells 要给 gap。
#canvas({
  let rows = (
    ("", ("v","a","m","a","m","a","d","n")),
    ("第1步", ("4","0","2","0","2","0","1","3")),
    ("第2步", ("40","02","20","02","20","01","13","30")),
    ("第3步", ("4020","0202","2020","0201","2013","0130","1300","3000")),
    ("rk[i]", ("7","2","5","1","4","0","3","6")),
    ("sa[i]", ("sa[7]","sa[2]","sa[5]","sa[1]","sa[4]","sa[0]","sa[3]","sa[6]")),
  )
  let pos = mx-cells(rows.len(), 8, cw: 0.60, ch: 0.40, gap: 0.22)
  draw-matrix(pos, rows.map(r => r.at(1)),
    row-labels: rows.map(r => r.at(0)))
  draw-row-slashes(pos, ((1, 2), (2, 3)))
}, length: 1cm)
#cap[4 · `mx-cells(gap:)` 留出行间空白，`draw-row-slashes` 把斜线画在空隙里，不压格子。]

// ============ 5. 游标：归并排序的 i / j ============
// 对应书里图 6.7。
#canvas({
  // row 0 下面还有 row 1，所以必须用 gap 拉开行距，
  // 否则游标箭头会画进下一行的格子里。
  let pos = mx-cells(2, 5, cw: 0.62, ch: 0.44, gap: 0.95)
  draw-matrix(pos, (
    ("[13", "94", "99]", "[34", "56]"),
    ("[13", "34", "]", "", ""),
  ), row-labels: ($a[]$, $b[]$), close-bottom: false)
  draw-cursors(pos, 0, ((0, $i = 0$), (3, $j = 3$)), side: "below", fs: 6pt)
}, length: 1cm)
#cap[5 · `draw-cursors(side: "below")`：箭头从下往上指，文字在箭头外侧。]

// ============ 6. 游标：字符对齐，两侧都有 ============
// 对应书里图 9.4(a)。
#canvas({
  let pos = mx-cells(2, 10, cw: 0.38, ch: 0.38)
  let S = ("a","b","c","x","y","z","1","2","3","")
  let P = ("", "", "", "", "", "", "1", "2", "3", "")
  draw-matrix(pos, (S, P), row-labels: ($S$, $P$), close-bottom: false)
  draw-cursors(pos, 0, ((8, $i$),), side: "above")
  draw-cursors(pos, 1, ((8, $j$),), side: "below")
}, length: 1cm)
#cap[6 · 同一函数两侧通用：`"above"` 向下指、`"below"` 向上指。]

// ============ 7. 结点注记：线段树的三层标注 ============
// 对应书里图 5.26：圆圈里写区间，右上挂和值，右下挂数组下标。
#canvas({
  let pos = binary-pos(15)
  let iv = ("[1,10]","[1,5]","[6,10]","[1,3]","[4,5]","[6,8]","[9,10]",
            "[1,2]","[3]","[4]","[5]","[6,7]","[8]","[9]","[10]")
  let sm = ("55","15","40","6","9","21","19","3","3","4","5","13","8","9","10")
  let labs = (:)
  for i in range(15) { labs.insert(str(i + 1), text(size: 5.5pt)[$#iv.at(i)$]) }
  draw-tree(pos, binary-edges(15), labels: labs, r: 0.40, t: print-theme)
  let notes = ()
  for i in range(15) {
    let k = str(i + 1)
    notes.push((key: k, text: sm.at(i), at: (0.30, 0.24), anchor: "south-west"))
    notes.push((key: k, text: str(i + 1), at: (0.24, -0.26), anchor: "north-west"))
  }
  draw-node-notes(pos, notes, fs: 5.2pt, t: print-theme)
}, length: 1cm)
#cap[7 · `draw-node-notes` 让一个结点同时挂"和值"与"下标"两样注记，用不同 `at` 分开放。]

// ============ 8. 定语法的 print-theme 也照样工作 ============
#canvas({
  // 游标指向中间行时必须 gap；这里指向**末行**，所以不需要
  let pos = mx-cells(3, 4, cw: 0.42, ch: 0.38, t: print-theme)
  draw-matrix(pos, ((1,2,3,4),(5,6,7,8),(9,10,11,12)),
    col-labels: ("a","b","c","d"),
    row-labels: ("0","1","2"),
    highlight: ((1, 2),),
    t: print-theme)
  draw-cursors(pos, 2, ((2, $j$),), side: "below", t: print-theme)
}, length: 1cm)
#cap[8 · 全部函数接 `t: theme`，`print-theme` 下尺寸/字重同样正确。]

// ============ 9. 右侧一列标签：背包回溯的 x1..x4 ============
// 对应书里图 7.11。
#canvas({
  let pos = mx-cells(5, 10, cw: 0.42, ch: 0.40)
  let dp = (
    (0,0,0,0,0,0,0,0,0,0),
    (0,0,6,6,6,6,6,6,6,6),
    (0,0,6,6,6,9,9,9,9,9),
    (0,0,6,6,6,9,9,9,11,11),
    (0,0,6,6,6,9,9,10,11,11),
  )
  draw-matrix(pos, dp,
    col-labels: range(10).map(str),
    highlight: ((1, 3), (2, 3), (3, 8), (4, 8)),
    right-labels: ("", $x_1 = 1$, $x_2 = 0$, $x_3 = 1$, $x_4 = 0$),
    right-gap: 0.14,
  )
  draw-cell-arrows(pos, ((3, 9, 2, 3), (2, 3, 1, 3), (1, 3, 0, 1)), color: theme.accent)
}, length: 1cm)
#cap[9 · `right-labels` 在表格右侧再加一列，正好放回溯出的 `x_i`；配 `draw-cell-arrows` 画出倒推路径。]

// ============ 10. 逐位标记：KMP 的 √ / × ============
// 对应书里图 9.2。P 行用空隙补齐偏移，所以两行能共用一套格坐标。
#canvas({
  let S = ("a","b","c","x","y","z","1","2","3")
  let P = ("", "", "", "", "", "", "1","2","3")
  let pos = mx-cells(2, 9, cw: 0.40, ch: 0.40, gap: 0.30)
  draw-matrix(pos, (S, P), row-labels: ($S$, $P$), close-bottom: false)
  draw-cell-marks(pos, 1, ((0, $checkmark$), (1, $checkmark$), (2, $checkmark$),
                           (3, $times$)), side: "below")
  draw-cursors(pos, 0, ((8, $i$),), side: "above")
  draw-cursors(pos, 1, ((8, $j$),), side: "below")
}, length: 1cm)
#cap[10 · `draw-cell-marks` 放逐位判定（不带箭头），`draw-cursors` 放位置箭头；两者一上一下互不干扰。]

// ============ 11. frame: false —— 无框字符行 ============
// 对照两行字符时，格框反而碍事；`none` 表示"这一格不存在"。
#canvas({
  let pos = mx-cells(2, 6, cw: 0.46, ch: 0.34)
  draw-matrix(pos, (
    ("a","b","c","d","e","f"),
    ("a","b","c",none,none,none),
  ), row-labels: ($S_1$, $S_2$), frame: false, fs: 9pt)
}, length: 1cm)
#cap[11 · `frame: false` 去掉格框；`none` 连格都不占（第二行只有 3 格）。]
