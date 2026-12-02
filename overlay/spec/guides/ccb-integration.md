# CCB 集成：可见多代理运行时（Arbor 第三支柱）

> Arbor 栈 = **Trellis**（工作流引擎）+ **CodeTeam 方法论**（L1–L4 角色 / sendbox / dashboard / RepoMem / 门控）+ **CCB**（可见可控的多 agent 运行时）。本篇定义 CCB 在栈里的分工与用法。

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

## Task-scoped agent identity

- `.ccb/ccb.config` 的唯一 static agent 应是 `rootorc`。L2 Impler、L3 SubOrche 和 Reviewer 都按 task 生命周期创建并 release；不预留闲置 pane。
- 每个 task 的 canonical `slug_id` 是 Trellis task 的 `task.json.name`（安全 slug），不是人类可读 `title`，也不是带日期的 task 目录名。
- 派出 agent 时定义 `agent_id = <slug_id>--<role_key>`，例如 `feature-auth--impler`、`feature-auth--reviewer`。对同一个 agent，CCB `agent_name`/`ccb ask` target、CCB window 名、Claude Code 会话名（启动后 `/rename <agent_id>`）、sendbox 收件目录 `toAgent/<agent_id>/` 和 handoff frontmatter 的 `agent_id` 必须精确一致。
- 后缀满足 CCB 的全项目唯一性：仅串行运行一个 agent 时可复用裸 `slug_id`；Impler 与 Reviewer 可能并存时必须使用角色后缀。`role_key` 取 `impler`、`reviewer`、`suborc`；frontmatter 仍保留规范化 `role`，CCB Role Pack 仍负责领域能力。
- 不强行统一 CCB `job_id`/`message_id`、Claude 内部 session UUID、runtime/worktree 路径、Trellis task 目录、Git branch 或 issue ID。这些必须在 handoff frontmatter（`task_slug`、`agent_id`、`task`、`multica_issue`）和 Dashboard 关联记录。

### 创建与释放

1. 如需 Role Pack，先安装：`ccb roles install <role-id>`。
2. 创建 agent：`ccb agent add <agent_id>:claude --role <role-id> --window <agent_id> --hidden --json`。
3. 进入 Claude Code 后立即 `/rename <agent_id>`，读取 `toAgent/<agent_id>/` 的 handoff。
4. 完成 durable handoff、归档 task 并确认无 queued work 后：`ccb agent release <agent_id> --idle-only --json`。

## CCB 原生 Role vs L1–L4（两个正交轴，别混）

- **L1–L4 = 编排层级/权限轴（纵向）**：agent 在指挥链的**位置**——谁派谁、谁对 human、谁跑 TDD、谁过 HITL。定义**协作协议 + 跑哪些 steps**。是本 harness（CodeTeam 方法论）的约定。
- **CCB 原生 Role（Agent Roles Spec / Role Pack）= 专才/能力轴（横向）**：agent **会什么**——打包 skill+memory+tool 的可移植专才包，投射到 agent 上。定义**领域能力**，install 一次可复用。
- **正交、可叠加**：一个 agent = 层级 × 专才。例：`impler1:claude` 挂 `frontend_engineer` = "会前端的 L2 Impler"。

| CCB 原生 Role | 是什么 | 常配到哪一 L 层 |
|---|---|---|
| `su_ccb` | 需求分析/规划/派发/评审门/归档/恢复 工作流操作 | **L4 RootOrche / L3 SubOrche**（编排能力包） |
| `archi` | 架构评审/边界/耦合/可维护性风险门 | **L2/L3 reviewer**；喂 HITL / challenge-before-ack 门 |
| `frontend_engineer` / `mobile_app_engineer` | 领域实现专才 | **L2 Impler**（专才实现者） |
| `ccb_self` | CCB 自维护/配置/诊断/守护恢复 | **跨层 meta**（harness 自省，非某一层；≈ trellis-meta 定位） |
| `mother` | 角色创建/来源审计/蓝图/规范合规 | **跨层 meta**（造/管 Role 本身） |

**一句话区别**：**L1–L4 管"你在指挥链哪层、按什么协议协作"；CCB Role 管"你带什么专才技能包"。** 落地：给某一 L 层的 CCB agent 挂一个 Role Pack（`ccb roles add agentroles.<role>:<provider>` 或配 `agentroles.<role>:<provider>` 到 `[windows]` 叶子）。

## 路由规则（对齐 durable 定义）
- **瞬态 chatter**（ack/状态/催活/即时结论）→ **CCB `ask`**（全自动，其 `messages.jsonl` 即够）。
- **durable 承诺**（映射 EVE / 决策 / 计划 / 晋升 / 改 scope 的 delivery）→ **自动走 `ask` 送达 + 自动生成一份信物落 sendbox（人只过目、不手写）+ 在「认作已定」（晋升/提交/改 scope）前停下等 user 确认**（对齐 `sendbox.md` durable 口径）。
- **任务档案** → Multica（`after_start/after_archive` hook）。
- 即：**CCB 里跑，durable 结论落 sendbox，任务落 Multica。**
- `--callback` 仅用于「job 正跑时嵌套 ask」；顶层用普通 `ask`（结果照样自动回投）。

## 配置与 UI
- `.ccb/ccb.config`（TOML v2）：`[windows]` = tmux 窗口 + agent 组；`name:provider`；`(worktree)` 给 agent 独立 worktree（并发多 Impler 隔离用）。
- **一 agent 一窗（≈tab）**：每个 agent 单独一个 `[windows]` 条目；切换 `Ctrl-b n/p/0-9`、`Ctrl-b z` 全屏。
- ⚠️ 改布局后 **`ccb kill && ccb` 或 `ccb -n`** 才重建窗口（普通重启只 reattach 旧会话）。
- CCB 用**私有 tmux**（`.ccb/ccbd/tmux.sock`），不碰系统级终端复用器；但 CCB **硬依赖 tmux**，不可替换为其它复用器。

### 固定的本地 Config UI 端点（可选）

`ccb config ui` 默认每次启动会生成新 token。若需要稳定的项目本地端点，可从 `overlay/ccb-templates/` 复制 `config-ui.py`、`config-ui.json`，并将 `config-ui.service.example` 复制为 `<REPO_ROOT>/.ccb/config-ui.service`；替换 service 文件中的 `<REPO_ROOT>`、`<CCB_BIN_DIR>`、`<project>`，再执行：

```bash
systemctl --user link <REPO_ROOT>/.ccb/config-ui.service
systemctl --user enable --now config-ui.service
```

服务只监听 `127.0.0.1`，首启将 owner-only token 写入 `.ccb/config-ui.token`；token 不应提交到版本控制，也不应写入 `ccb.config` 或 `config-ui.json`。用 `python3 .ccb/config-ui.py --check` 验证配置，怀疑泄露时用 `python3 .ccb/config-ui.py --rotate-token` 作废旧 token。

> CCB Sidebar 的“打开 Config UI”是 CCB 原生入口，当前没有项目级重定向钩子；它仍会运行 `ccb config ui` 并产生临时随机端口/token。固定服务应直接访问其固定端口，不能把该 Sidebar 按钮当作固定入口。

## 安全与稳定（融入前必读）
- **权限模型（安全底线）**：默认 `ccb` 疑似开 CLI 自动放行（`ccb -s` = 关闭该 override）。**用 CCB 跑会改代码的 Impler 于真实仓前，必须先确认放行范围 / 用 `-s`**——否则 agent 可能自动放行写操作。
- **稳定入口优先 claude 后端**：codex 后端 `ccb_self` 曾返回空回复（`empty_provider_reply`）。
- 停项目用 `ccb kill`，勿手杀 pane。

## 何时用 CCB / 何时不用
- **用**：多 agent 并发、要实时催/问/自动回投/自动重试、人想可见地盯多 pane。
- **不用**（退回 Trellis 原生 subagent）：单会话一次性 fan-out（subagent 更简单、不额外烧额度）。
- 跨机共享 harness ≠ CCB 职责 → 走 Arbor 模板 / 共享 harness 仓。
