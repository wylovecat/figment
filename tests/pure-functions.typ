// 断言式自测：纯算术函数的返回值必须与手算一致。
//
// 这些函数在书里「零调用」，长期没有运行时证据：
// convex-hull 曾串联三个 bug（多行表达式被拆句、let 递归、pop 返回值外溢），
// 直到写本测试才暴露。新增纯函数请在此补一条。
//
// 写法说明：Typst 闭包不能修改外部数组（variables from outside are read-only），
// 所以断言用「返回元组 + 最后统一 fold」而不是 push。
#import "../lib.typ": *

#set page(width: 16cm, height: 24cm, margin: 0.8cm)
#set text(size: 8.5pt)
// 默认字体没有汉字，断言表的说明会全变方块；显式给出中西文字族
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))

// 浮点用容差比较：seg-dir 的长度实为 0.99999…，直接 == 1.0 会误判
#let near(a, b, eps: 1e-9) = calc.abs(a - b) < eps

#let cases = (
  ("cross2 左转 > 0",   cross2((0.0,0.0), (1.0,0.0), (0.0,1.0)) > 0.0, true),
  ("cross2 共线 == 0",  cross2((0.0,0.0), (1.0,1.0), (2.0,2.0)), 0.0),
  ("cross2 右转 < 0",   cross2((0.0,0.0), (0.0,1.0), (1.0,0.0)) < 0.0, true),

  ("signed-area2 逆时针", signed-area2(((0.0,0.0),(2.0,0.0),(2.0,2.0),(0.0,2.0))), 8.0),
  ("signed-area2 顺时针", signed-area2(((0.0,0.0),(0.0,2.0),(2.0,2.0),(2.0,0.0))), -8.0),

  ("convex-hull 剔除内部点",
    convex-hull(((0.0,0.0),(2.0,0.0),(2.0,2.0),(0.0,2.0),(1.0,1.0))).len(), 4),
  ("convex-hull 六边形取 5 点",
    convex-hull(((1.0,1.0),(3.6,0.85),(4.0,2.6),(2.2,3.1),(1.1,2.4),(2.1,1.8))).len(), 5),
  ("convex-hull 结果为逆时针",
    signed-area2(convex-hull(((1.0,1.0),(3.6,0.85),(4.0,2.6),(2.2,3.1),(1.1,2.4),(2.1,1.8)))) > 0.0, true),
  ("convex-hull 退化原样返回",
    convex-hull(((0.0,0.0),(1.0,1.0))), ((0.0,0.0),(1.0,1.0))),

  ("seg-len 3-4-5（容差）", near(seg-len((0.0,0.0), (3.0,4.0)), 5.0), true),
  ("seg-dir 单位向量长 1（容差）",
    near(seg-len((0.0,0.0), seg-dir((2.0,2.0), (4.0,4.0))), 1.0), true),
  ("lerp t=0.5", lerp((0.0,0.0), (4.0,8.0), 0.5), (2.0,4.0)),
  ("at-perp 左法线指向 +y",
    at-perp((0.0,0.0), (4.0,0.0), 1.0), (2.0,1.0)),
  ("trim 起点缩进", trim((0.0,0.0), (4.0,0.0), r: 1.0).at(0), (1.0,0.0)),
  ("trim 终点缩进", trim((0.0,0.0), (4.0,0.0), r: 1.0).at(1), (3.0,0.0)),

  ("lowbit(12)", lowbit(12), 4),
  ("lowbit(1)", lowbit(1), 1),
  // 0 号下标：早期版本会走进 calc.rem(0,2)==0 的死循环并爆栈
  ("lowbit(0) 不爆栈", lowbit(0), 0),
  ("as-indices 单值", as-indices(3), (3,)),
  ("as-indices 区间", as-indices(range(2, 5)), (2, 3, 4)),
  ("as-indices 混合", as-indices((1, range(3, 5))), (1, 3, 4)),
  ("as-indices none", as-indices(none), ()),
  ("lowbit-level(8)", lowbit-level(8), 4),
  ("depth-of(7)", depth-of(7), 2),
  ("pair-key 生成字符串键", pair-key("a","b"), "a→b"),
)

// 逐条判定；结果收进一元组，最后 fold 汇总
#let results = cases.map(c => (name: c.at(0), got: c.at(1), want: c.at(2), ok: c.at(1) == c.at(2)))
#let n-fail = results.fold(0, (acc, r) => acc + if r.ok { 0 } else { 1 })

#block(
  inset: 8pt,
  stroke: if n-fail > 0 { 1pt + red } else { 0.6pt + rgb("#2f7d32") },
  [
    #text(size: 11pt, weight: "bold")[
      纯函数自测：#(results.len() - n-fail) / #(results.len()) 通过
    ]
    #v(0.5em)
    #for r in results [
      #if r.ok { text(fill: rgb("#2f7d32"))[ok　] } else { text(fill: red, weight: "bold")[FAIL] }
      #r.name
      #if not r.ok [　期望 #repr(r.want)　实得 #repr(r.got)]
      \
    ]
  ],
)
