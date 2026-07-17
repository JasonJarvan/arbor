# CCB 集成：可见多代理运行时（ST 第三支柱）

> ST 栈 = **Trellis**（工作流引擎）+ **CodeTeam 方法论**（L1–L4 角色 / sendbox / dashboard / RepoMem / 门控）+ **CCB**（可见可控的多 agent 运行时）。本篇定义 CCB 在栈里的分工与用法。研究实证见 `.work_context/ccb-investigation.md`。

## 三层分工（CCB 不越界）

| 层 | 归属 | CCB 是否替代 |
|---|---|---|
| 任务台账（一任务一 issue、语义可长期检索、跨人可见） | **Multica**（或 Dashboard 投影） | ❌ 不替代 |
| **durable 语义 handoff**（handoff/greenlight/blocker/decisions、跨 worktree/离线、人可读留痕） | **sendbox** 信 | ❌ 不替代 |
| **瞬态实时协调**（点对点问答 / 催活 / 要即时结论 / 自动重试） | **CCB `ask`**（替代手动切 pane 带话） | ✅ 接管此动作层 |

**一句话**：CCB 替代「手动多 agent 协调动作」，**不替代** Multica（档案）与 sendbox（语义 handoff）。三者叠用。

## CCB ↔ L1–L4 角色

- CCB 的 **pane agent** 承载 **L4 RootOrche / L3 SubOrche / L2 Impler**（可见、人可进 pane 交互）——不是无头 worker。
- **L1 subagent** 仍由 Impler 在其 pane 内 auto-spawn（trellis-implement/check/research）。
- **级间交办 = CCB `ask <agent>`**：结果**自动回投**发起方对话轮（`CCB_REPLY from=... status=completed`），**不需人带话**。
- 多实例：agent 名唯一、role 可复用 → 1 RootOrche + N SubOrche + M Impler（`[windows]` 配或 `ccb agent add`；`ccb loop capacity` 按 role 伸缩）。

## 路由规则（对齐 durable 定义）
- **瞬态 chatter**（ack/状态/催活/即时结论）→ **CCB `ask`**（全自动，其 `messages.jsonl` 即够）。
- **durable 承诺**（映射 EVE / 决策 / 计划 / 晋升 / 改 scope 的 delivery）→ **从 `ask` 升级为写 sendbox 信 + HITL 落定前确认**。
- **任务档案** → Multica（`after_start/after_archive` hook）。
- 即：**CCB 里跑，durable 结论落 sendbox，任务落 Multica。**
- `--callback` 仅用于「job 正跑时嵌套 ask」；顶层用普通 `ask`（结果照样自动回投）。

## 配置与 UI
- `.ccb/ccb.config`（TOML v2）：`[windows]` = tmux 窗口 + agent 组；`name:provider`；`(worktree)` 给 agent 独立 worktree（并发多 Impler 隔离用）。
- **一 agent 一窗（≈tab）**：每个 agent 单独一个 `[windows]` 条目；切换 `Ctrl-b n/p/0-9`、`Ctrl-b z` 全屏。
- ⚠️ 改布局后 **`ccb kill && ccb` 或 `ccb -n`** 才重建窗口（普通重启只 reattach 旧会话）。
- CCB 用**私有 tmux**（`.ccb/ccbd/tmux.sock`），与 zellij 无冲突可共存（zellij 外层包 CCB-tmux），但换不成 zellij。

## 安全与稳定（融入前必读）
- **权限模型（安全底线）**：默认 `ccb` 疑似开 CLI 自动放行（`ccb -s` = 关闭该 override）。**用 CCB 跑会改代码的 Impler 于真实仓前，必须先确认放行范围 / 用 `-s`**——否则 agent 可能自动放行写操作。
- **稳定入口优先 claude 后端**：codex 后端 `ccb_self` 曾返回空回复（`empty_provider_reply`）。
- 停项目用 `ccb kill`，勿手杀 pane。

## 何时用 CCB / 何时不用
- **用**：多 agent 并发、要实时催/问/自动回投/自动重试、人想可见地盯多 pane。
- **不用**（退回 Trellis 原生 subagent）：单会话一次性 fan-out（subagent 更简单、不额外烧额度）。
- 跨机共享 harness ≠ CCB 职责 → 走 ST 模板 / 共享 harness 仓。
