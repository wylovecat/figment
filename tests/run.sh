#!/bin/sh
# 包自带测试：编译 examples/ 与 tests/ 下全部 .typ，任一失败即非零退出。
# 用法（在包目录内）：sh tests/run.sh
set -e
cd "$(dirname "$0")/.."
fail=0

# 字体探针放在 tests/ 里，但它是渲染对比用的，不当作普通用例编译
for f in tests/*.typ examples/*.typ; do
  [ "$f" = "tests/cjk-probe.typ" ] && continue
  name=$(basename "$f" .typ)
  printf '%-26s ' "$f"
  if typst compile --root . "$f" "/tmp/cfk-$name-{p}.png" 2>/tmp/cfk-err.txt; then
    echo ok
  else
    echo FAIL
    head -6 /tmp/cfk-err.txt
    fail=1
  fi
done

# 期望失败用例：msg 必须出现在编译错误里；否则说明校验被删掉或错误信息改坏了。
check_fail() {
  file=$1
  expected=$2
  printf '%-26s ' "$file"
  if typst compile --root . "$file" /tmp/cfk-should-fail.png 2>/tmp/cfk-err.txt; then
    echo FAIL
    echo "  期望编译失败，但编译通过。"
    fail=1
  else
    # shellcheck disable=SC2039
    if grep -qF "$expected" /tmp/cfk-err.txt; then
      echo ok
    else
      echo FAIL
      echo "  错误信息里缺少：$expected"
      head -6 /tmp/cfk-err.txt
      fail=1
    fi
  fi
}

check_fail tests/expect-fail/theme-unknown-key.typ "unknown theme key fssm"
check_fail tests/expect-fail/cell-map-short-row.typ "row 1 has 1 chars, expected 3"

# 缺字守卫：示例图注是中文，缺 CJK 字体时 Typst 静默画方框、退出码仍是 0。
# 用「有字体」和「忽略系统字体」各渲染一次探针，结果必须不同 ——
# 相同说明这台机器根本渲染不出这些汉字，出图会带方框。
printf '%-26s ' "tests/cjk-probe.typ"
typst compile --root . tests/cjk-probe.typ /tmp/cfk-probe-a.png 2>/dev/null
typst compile --root . --ignore-system-fonts tests/cjk-probe.typ /tmp/cfk-probe-b.png 2>/dev/null
if cmp -s /tmp/cfk-probe-a.png /tmp/cfk-probe-b.png; then
  echo FAIL
  echo "  缺 CJK 字体：探针在两种模式下渲染一致，示例图注会变成方框。"
  echo "  装一款中文字体（如 Noto Sans CJK SC）后重试。"
  fail=1
else
  echo ok
fi

exit $fail
