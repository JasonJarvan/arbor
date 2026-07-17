#!/usr/bin/env bash
# arbor-sync 机械助手（copy + sed + audit）。判断（冲突调解 / 隐私裁定）由 arbor-sync Skill 的 Agent 做。
# 用法：
#   sync.sh generalize <rel-path...>   # 实例 → staging，去具体值（push 用）
#   sync.sh specialize <rel-path...>   # Arbor → staging，填占位（pull 用）
#   sync.sh audit <dir>                # 扫隐私/内部信息，报可疑项（push 前必跑）
# env：ARBOR_ROOT INSTANCE_ROOT INSTANCE_ABS PROJECT  [STAGING=/tmp/arbor-sync]
#      INTERNAL_NAMES="name1 name2"（可选：额外内部项目/组织名，审计时标红）
set -euo pipefail
STAGING="${STAGING:-/tmp/arbor-sync}"
cmd="${1:-}"; shift || true

_need() { for v in "$@"; do [ -n "${!v:-}" ] || { echo "需要 env $v" >&2; exit 2; }; done; }

case "$cmd" in
  generalize)
    _need ARBOR_ROOT INSTANCE_ROOT INSTANCE_ABS PROJECT
    rm -rf "$STAGING"; mkdir -p "$STAGING"
    for rel in "$@"; do
      mkdir -p "$STAGING/$(dirname "$rel")"; cp "$INSTANCE_ROOT/$rel" "$STAGING/$rel"
      sed -i -e "s#$INSTANCE_ABS#<REPO_ROOT>#g" -e "s/\\b$PROJECT\\b/<project>/g" -e "s#$HOME#<HOME>#g" "$STAGING/$rel"
    done
    echo "generalized -> $STAGING（下一步：Agent 跑 audit + diff vs $ARBOR_ROOT/overlay）" ;;
  specialize)
    _need ARBOR_ROOT INSTANCE_ROOT INSTANCE_ABS PROJECT
    rm -rf "$STAGING"; mkdir -p "$STAGING"
    for rel in "$@"; do
      mkdir -p "$STAGING/$(dirname "$rel")"; cp "$ARBOR_ROOT/overlay/$rel" "$STAGING/$rel"
      sed -i -e "s#<REPO_ROOT>#$INSTANCE_ABS#g" -e "s/<project>/$PROJECT/g" -e "s#<HOME>#$HOME#g" "$STAGING/$rel"
    done
    echo "specialized -> $STAGING（下一步：Agent diff vs $INSTANCE_ROOT/.trellis/spec + 冲突调解）" ;;
  audit)
    dir="${1:?给目录}"; hits=0
    echo "== 绝对 home 路径 =="; grep -rnE "/home/|/Users/" "$dir" && hits=1 || echo "  clean"
    echo "== 邮箱 =="; grep -rnE "[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}" "$dir" && hits=1 || echo "  clean"
    echo "== UUID/疑似密钥 =="; grep -rnE "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}|[A-Za-z0-9_-]{32,}" "$dir" && hits=1 || echo "  clean"
    for n in ${INTERNAL_NAMES:-}; do echo "== 内部名 $n =="; grep -rn "$n" "$dir" && hits=1 || echo "  clean"; done
    [ "$hits" = 0 ] && echo "AUDIT: ✓ 无可疑" || echo "AUDIT: ⚠️ 有命中——Agent 逐条人判，泄漏则修后重扫，未过不 push"
    exit 0 ;;
  *) echo "usage: sync.sh {generalize|specialize|audit} ..." >&2; exit 2 ;;
esac
