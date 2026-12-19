// 期望编译失败：cell-map 应指出短行的行号与期望长度。
#import "../../lib.typ": *
#let spec = cell-map(("oxx", "o"), ("o": red))
