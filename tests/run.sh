#!/bin/sh
# 包自带测试：编译 examples/ 与 tests/ 下全部 .typ，任一失败即非零退出。
# 用法（在包目录内）：sh tests/run.sh
set -e
cd "$(dirname "$0")/.."
fail=0
for f in tests/*.typ examples/*.typ; do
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
exit $fail
