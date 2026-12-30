#!/bin/sh
# 简洁功能分层依赖方向检查：
#   api -> application -> core；infra -> application/core；跨模块 -> provider/contract
# 供 make verify 调用。
set -e

MODULE=$(go list -m)
fail=0

check() {
  desc=$1
  pattern=$2
  shift 2
  bad=""
  for dir in "$@"; do
    [ -d "$dir" ] || continue
    found=$(go list -deps "./$dir/..." 2>/dev/null | grep -E "^${MODULE}/internal/module/[^/]+/${pattern}(/|$)" || true)
    [ -n "$found" ] && bad="$bad$found
"
  done
  if [ -n "$bad" ]; then
    echo "违规：$desc"
    echo "$bad" | sed '/^$/d' | sort -u | sed 's/^/  /'
    fail=1
  fi
}

check "core 层不得依赖 api/application/infra/contract/mock" \
  "(api|application|infra|contract|mock)" internal/module/*/core
check "application 层不得依赖 api/infra/mock" \
  "(api|infra|mock)" internal/module/*/application
check "api 层不得依赖 infra" \
  "infra" internal/module/*/api

if [ "$fail" -ne 0 ]; then
  echo "分层检查未通过。详见 AGENTS.md 的「架构边界」。"
  exit 1
fi

echo "分层检查通过。"
