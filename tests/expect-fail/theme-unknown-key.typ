// 期望编译失败：with-theme 应拒绝拼错的主题键。
#import "../../lib.typ": *
#let t = with-theme(theme, (fssm: 9pt))
