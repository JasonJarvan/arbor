# Verification Topology & Merge Gates（<project>）

> 吸纳自 HarnessStack § Verification Topology / Merge Gates / Full-lane smoke gate。详案 proposal #6/S4/#9/N3/N12。

## 验证 lens（多镜头）

| Lens | 问题 | 工具 | 何时 |
|---|---|---|---|
| trellis-check | 规范/lint/type/test/跨层 | `trellis-check` | 每次实现后 |
| 行为自验 | 行为是否真对 | SP `verification-before-completion` | 收尾前（与 check 并列**双 lens**）|
| prd 验收核对 | 是否交付了 prd 承诺 | 逐条对 `prd.md` 验收标准 | 2.2 final pass |
| security-scan | 依赖/供应链是否回归 | 见下 | 依赖变更 + MR 前 |
| 人工 smoke | 真人在真应用里能用吗 | `playwright`/`webapp-testing` skill | 用户可见/交互改动（web/framer）|

## security-scan（依赖安全扫描）—— 接 MR-into-release 硬 gate

- **工具按子树**：变更命中 `server/`|`cli/`（`go.mod`/`go.sum` 或**代码改动**——govulncheck 是可达性扫描，代码触及已知 CVE 路径也算）→ `govulncheck ./...`；命中 `plugins/`|`web/`|`framer/`（`package-lock.json` 变更）→ 对应目录 `npm audit --audit-level=high`。
- **触发**：依赖变更时必跑；多子树各跑各的。
- **gate 位置（关键修正）**：<project> 真闸是 **MR 进 `release/YYYYMMDD`**，**不是** `task.py archive`（本地簿记，拦不住发货）。→ security-scan pass 是 **`/pr` 建 MR 的前置**；**未跑或未裁决 → 不得合入 release**。policy=ask-first（基线已知 CVE 由用户裁 accept-vs-fix）。
- 跳过（无依赖变更）用 Auto-Skip Log；跳过一个**有**依赖变更的扫描 = Recipe Invariant Exception。

## 人工 smoke gate

用户可见/交互改动在收尾前产人工 smoke 清单（覆盖自动化够不到的：真 LLM 输出、视觉/交互保真、确认层、忙态时序），挂 `playwright`/`webapp-testing`。full-lane 建议做；纯后端/逻辑改动可跳（Auto-Skip Log）。

## 代码评审（S4，Phase 3）

- 接 <project> **`/code-review`**（+ 安全相关 **`/security-review`**）+ SP `requesting-code-review`。
- 收到反馈按 SP `receiving-code-review`：**先核实再改，不橡皮图章**（技术上站不住的建议要质疑，不performative 同意）。

## Merge Gates + Challenge-before-ack + HITL 晋升门

- **HITL 晋升门**（知识进 `.trellis/spec/` 或 ADR）：finish 时把晋升候选列给用户评审再落盘，不自动写。
- **Challenge-before-ack（内置于 HITL 晋升门，不可拆，subagent 驱动）**：ack 晋升候选**前**，主会话**必须派一个子代理**唱反调，且**至少**做两件事：
  1. **查重**：把每个晋升候选与既有 `.trellis/spec/` + ADR + methodology + 已有 mem 逐条比对，确认**不存在重复**（重复则删、不晋升）；结构性事实用 codegraph 核（代码可派生的不进 mem）。
  2. **查矛盾**：候选是否与既有 spec/ADR/mem **冲突**（同一主题不同结论、被推翻的旧决策未标 superseded）；**有矛盾则明确列出冲突双方 + 供 user 决定**（保留哪个 / 合并 / 标 superseded），不由子代理或主会话自行裁。
  其余仍查：过度晋升？可逆选择当永久？验收未达标？被否的更强方案？子代理**只挑战**，最终 owner（HITL 时=用户）看着反调 + 冲突清单再拍。
- **顺序**：security-scan（依赖变更时）pass → 进 MR/`/pr`；HITL 晋升在 archive 后（RepoMem.merge 语义）。
- 一个变更未过 trellis-check + 行为自验，不进收尾；依赖变更未过 security-scan，不合 release。
