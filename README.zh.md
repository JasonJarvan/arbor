# Arbor

> **A stronger agent harness for ultra-long-horizon coding — with a visible multi-agent TUI workspace.**
>
> 专为超长程 Coding 任务设计的更强 agent harness，带可见的多代理 TUI 工作区。
>
> 血统 / lineage：**[Trellis](https://www.npmjs.com/package/@mindfoldhq/trellis)**（工作流引擎）× **CodeTeam 方法论**（HarnessStack 纪律层）× **[CCB](https://www.npmjs.com/package/@seemseam/ccb)**（可见多代理运行时）。

Arbor 把三样东西合成一套能扛**超长程编码**的 harness：

- **Trellis** —— 工作流引擎（3 阶段 Plan/Execute/Finish、任务系统、breadcrumb）。
- **CodeTeam 方法论** —— 吸纳自 HarnessStack 的纪律层：L1–L4 角色分层、显式门控（含 auto-judge/HITL）、记忆分层（RepoMem + ADR + 晋升门 + challenge-before-ack）、多镜头验证、sendbox 语义交办、Dashboard 待办投影、Multica 任务台账。
- **CCB** —— 可见可控的多 agent 运行时（tmux pane 里的 rootorc/suborc/impler，`ask` A2A 自动回投+重试），接管「实时多 agent 协调」这一动作层。

三层分工：**Multica 存任务档案 · sendbox 存 durable 语义交办 · CCB 跑瞬态实时协调**（详见 [`ccb-integration.md`](./overlay/spec/guides/ccb-integration.md)）。

它不是 fork Trellis/CCB，而是一个**可 adopt 的 overlay**：照常 `trellis init`（可选装 CCB），再把本仓 overlay 叠上去。**全程不污染产品仓**（`.git/info/exclude` + 独立 `hgit` 本地版本仓）。

---

## 为什么需要它（Trellis 之外多了什么）

Trellis 原生擅长：任务脚手架、per-turn breadcrumb、跨工具对话检索（`trellis mem`）、TDD 模板。但面对**超长程任务**（一个目标跨几十个会话、多个并发子任务、需要审计和回退），会缺几层。Arbor 补齐：

| 能力 | Trellis 原生 | Arbor 增强 |
|---|---|---|
| **角色/任务分层 L1–L4** | parent/child + 子代理 | 显式 **RootOrche / SubOrche / Impler / subagent** 四级，各按级别挑 Pipeline steps；生命周期走查（fast 单改 / full 特性 / 超长程并发） |
| **门控与审计** | 建任务/commit 确认 | 四级 **Execution Policy**（auto / **auto-judge** / ask-first / HITL）+ Skip Bias 轴 + 禁止静默跳过（双机制审计） |
| **记忆分层** | spec 更新 + journal + mem | **三层认知论**（规范/描述/权威）+ ADR（persist/architecture，带 Origin 溯源）+ Document Boundary 权威表 + Pairing Rules + **HITL 晋升门 + Challenge-before-ack**（防橡皮图章） |
| **验证拓扑** | 单 check | 多镜头：trellis-check + 行为自验双 lens + **依赖安全扫描接 MR 硬门** + 人工 smoke |
| **跨会话交办** | mem/journal（回忆） | **sendbox** 定向交办信（`toAgent/`+`toHuman/`，read_first 绝对路径 + process-completeness + 生命周期/WIMTB） |
| **认知负担** | breadcrumb/statusline | **Dashboard** 跨会话「此刻轮到人做什么」单一投影 |
| **持久化** | 本地文件 | **Multica** issue 镜像（一 task=一 issue，parent/child↔L3/L2，完成 WIMTB 附件+摘要） |
| **代码情报** | grep/glob | **codegraph** MCP（符号/调用/影响面）——喂养 red-team 证据、晋升纪律的客观基准 |
| **多代理运行时** | 一次性 subagent | **CCB**（可见 tmux pane 多 agent + `ask` A2A 自动回投/重试）——接管实时多 agent 协调；durable 落 sendbox、任务落 Multica |
| **不污染产品仓** | `.trellis/` 提交进仓 | **`.git/info/exclude` overlay + 独立 `hgit` 本地版本仓**：harness 有史可退、却永不进功能分支/push |
| **方法论沉淀** | — | 9 簇 `methodology/`（LLM 测试、验证纪律、契约防漂移、MR、依赖治理、错误处理、本地文档、handoff 归因…）从真实项目提炼 |

---

## 快速上手

**前置**：Node（`npm i -g @mindfoldhq/trellis`）；可选 [codegraph](https://www.npmjs.com/package/@codegraph)、[multica](https://multica.ai) CLI。

```bash
# 1) 在你的仓库初始化 Trellis（选平台）
trellis init --claude --codex -u <your-name>

# 2) 叠加 Arbor overlay
git clone https://github.com/JasonJarvan/arbor.git /tmp/arbor
bash /tmp/arbor/adopt.sh            # 见 ADOPT.md：铺 guides、装 overlay、建本地版本仓、写 .git/info/exclude

# 3) 重启 AI session —— workflow.md 定制层 + guides 即生效
```

细节、逐步适配、可调项：见 **[ADOPT.md](./ADOPT.md)**。

---

## 架构：overlay + 本地版本仓

- **overlay**：本仓 `overlay/` 铺进你项目的 `.trellis/spec/guides/`、`scripts/`、`.work_context/` 模板 + 一段 workflow.md 定制层。
- **不进产品仓**：这些路径写进你项目的 `.git/info/exclude`（per-clone，不提交）→ 产品仓 / 功能分支 / push **永远看不见**。
- **有史可退**：一个独立 git 仓（`.harness-vcs`，无 remote）+ `hgit` wrapper 专门版本化 harness——`hgit log` / `hgit checkout <sha> -- <path>` 回退，与产品 `git` 互不干扰。
- **多机/团队**：`hgit remote add` + push 即变共享；或走 Trellis 原生 `--workflow-source` 自定义 marketplace。

---

## 适配面（本仓以 一个内部仓 为 worked example，adopt 时替换）

- `<REPO_ROOT>` → 你仓库的绝对路径（sendbox read_first 需绝对路径）。
- Multica：设 `MULTICA_WORKSPACE_ID` / `TRELLIS_MULTICA_PROJECT_ID`（不用 Multica 则禁用 config.yaml 的 hooks）。
- 子树/语言（示例是 Go+npm 多子树）、安全扫描器（govulncheck / npm audit）、git/MR 约定（示例是 GitLab 发布列车 + `/commit` `/pr`）→ 换成你的。
- 本地文档约定（示例 `.work_context/` + engineering.md §12）→ 换成你的。

---

## 目录

```
overlay/spec/guides/            # 纪律与方法论 guides（本仓核心）
  roles-and-tiering.md          # L1–L4 角色/分层 + 生命周期
  execution-policy.md           # 四级门控 + Skip + hooks add-only
  repomem-doc-boundary.md       # 记忆分层 + 文档边界 + Pairing
  verification-and-gates.md     # 多 lens + security gate + challenge-before-ack
  sendbox.md / dashboard.md     # 跨会话交办 / 待办投影（host 配置 + 规范）
  ccb-integration.md            # CCB 多代理运行时集成（三层分工 + 权限安全）
  pipeline-mapping.md           # HarnessStack 15-step → Trellis 落点
  decisions/TEMPLATE.md         # ADR 模板（带 Origin）
  methodology/                  # 9 簇工程纪律（真实项目提炼）
overlay/scripts/                # trellis_multica_sync.py（env 配置）+ hgit
overlay/work_context-templates/ # sendbox（toAgent/toHuman）+ Dashboard 脚手架
overlay/ccb-templates/          # .ccb/ccb.config 示例（L1–L4→CCB agents，一 agent 一窗）
adopt.sh / ADOPT.md             # 一键 adopt + 说明
```

---

*吸纳自 HarnessStack（OpenSpec / Superpowers / RepoMem / ECC 方法论）。Trellis 是 MindfoldHQ 的作品；本仓是其上的增强 overlay，不隶属、不 fork。*

---

## License

Arbor 本体（guides / scripts / config 模板 / 文档）以 **Apache-2.0** 开源（见 `LICENSE`）。

**依赖工具各自独立、Arbor 不打包其代码**：Trellis（AGPL-3.0-only）、CCB（AGPL-3.0-only）、可选 codegraph / Multica 均需你**自行安装**，仍受其各自 license 约束。Arbor 只通过 CLI 与它们互操作（独立进程），是**互操作性 overlay**，非其衍生作品。

> English: see [README.md](./README.md).
