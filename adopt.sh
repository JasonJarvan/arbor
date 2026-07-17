#!/usr/bin/env bash
# StrongerTrellis adopt：把 overlay 叠进【当前目录=你的项目仓】。
# 前置：已 `trellis init`；在项目仓根运行 `bash /path/to/StrongerTrellis/adopt.sh`。
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/overlay"
ROOT="$(pwd)"
[ -d "$ROOT/.trellis" ] || { echo "✗ 未见 .trellis/ —— 先 trellis init"; exit 1; }
[ -d "$ROOT/.git" ] || { echo "✗ 不是 git 仓根"; exit 1; }

echo "→ 铺 guides"
mkdir -p "$ROOT/.trellis/spec/guides"
[ -f "$ROOT/.trellis/spec/guides/index.md" ] && cp "$ROOT/.trellis/spec/guides/index.md" "$ROOT/.trellis/spec/guides/index.md.pre-st.bak" || true
cp -r "$SRC/spec/guides/." "$ROOT/.trellis/spec/guides/"

echo "→ 铺 scripts + hgit"
mkdir -p "$ROOT/scripts"; cp "$SRC/scripts/trellis_multica_sync.py" "$ROOT/scripts/"
cp "$SRC/scripts/hgit" "$ROOT/hgit"; chmod +x "$ROOT/hgit"

echo "→ 铺 .work_context 模板（不覆盖已存在）"
mkdir -p "$ROOT/.work_context"
[ -e "$ROOT/.work_context/sendbox" ]   || cp -r "$SRC/work_context-templates/sendbox"   "$ROOT/.work_context/"
[ -e "$ROOT/.work_context/Dashboard" ] || cp -r "$SRC/work_context-templates/Dashboard" "$ROOT/.work_context/"

echo "→ 铺 CCB 配置示例（可选，不覆盖已存在；用多 agent 才需 ccb）"
[ -e "$ROOT/.ccb/ccb.config" ] || { mkdir -p "$ROOT/.ccb"; cp "$SRC/ccb-templates/ccb.config.example" "$ROOT/.ccb/ccb.config"; }

echo "→ 写 .git/info/exclude（harness overlay 隐身于产品仓）"
EXC="$ROOT/.git/info/exclude"
grep -q "StrongerTrellis overlay" "$EXC" 2>/dev/null || cat >> "$EXC" <<'EOF'

# StrongerTrellis overlay — machine-local, never in product repo / branches / push
/.trellis/
/.mcp.json
/.codegraph/
/.ccb/
/scripts/trellis_multica_sync.py
/AGENTS.md
/hgit
/.harness-vcs/
EOF

echo "→ 建本地 harness 版本仓 .harness-vcs（无 remote）"
if [ ! -d "$ROOT/.harness-vcs" ]; then
  git --git-dir="$ROOT/.harness-vcs" --work-tree="$ROOT" init -q
  printf '/*\n' > "$ROOT/.harness-vcs/info/exclude"
  git --git-dir="$ROOT/.harness-vcs" --work-tree="$ROOT" add -f .trellis scripts/trellis_multica_sync.py hgit .work_context 2>/dev/null || true
  git --git-dir="$ROOT/.harness-vcs" --work-tree="$ROOT" -c user.name=harness-local -c user.email=harness@localhost commit -q -m "baseline: StrongerTrellis overlay adopted" || true
fi

cat <<'NEXT'

✓ overlay 已叠加。手动收尾：
  1) 把 overlay/workflow-customization.md 的定制层块粘进 .trellis/workflow.md（Core Principles 后），替换 <占位>。
     并按其尾注调整 Phase 1/2/3（research-first 前置、breadcrumb→SP、验证拓扑、ADR/HITL、defer git、WIMTB）。
  2) 用 Multica 则设 env：MULTICA_WORKSPACE_ID / TRELLIS_MULTICA_PROJECT_ID，并在 .trellis/config.yaml 挂 hooks + session_auto_commit: false。
  3) 用 codegraph 则 `codegraph init && codegraph install`。
  4) 重启 AI session。harness 改动走 ./hgit（log/diff/checkout 回退）。
NEXT
