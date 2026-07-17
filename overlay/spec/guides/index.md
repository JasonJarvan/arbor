# Thinking Guides

> **Purpose**: Expand your thinking to catch things you might not have considered.

---

## Why Thinking Guides?

**Most bugs and tech debt come from "didn't think of that"**, not from lack of skill:

- Didn't think about what happens at layer boundaries → cross-layer bugs
- Didn't think about code patterns repeating → duplicated code everywhere
- Didn't think about edge cases → runtime errors
- Didn't think about future maintainers → unreadable code

These guides help you **ask the right questions before coding**.

---

## Available Guides

| Guide | Purpose | When to Use |
|-------|---------|-------------|
| [Code Reuse Thinking Guide](./code-reuse-thinking-guide.md) | Identify patterns and reduce duplication | When you notice repeated patterns |
| [Cross-Layer Thinking Guide](./cross-layer-thinking-guide.md) | Think through data flow across layers | Features spanning multiple layers |
| [角色层与任务分层 L1–L4](./roles-and-tiering.md) | L4 RootOrche/L3 SubOrche/L2 Impler/L1 subagent + 各级 steps + 生命周期场景 | 多 session 协作、分解/派活 |
| [HS 15-step 落点映射](./pipeline-mapping.md) | HarnessStack 15 步 → Trellis 3 阶段/guides 的对照 | 想知道某 HS 步进哪了 |
| [Sendbox 定向交办](./sendbox.md) | 跨 session 角色交办（read_first 绝对路径 + process-completeness + 生命周期）| RootOrche→Impler 派活、回报（durable） |
| [CCB 集成](./ccb-integration.md) | 可见多代理运行时（Arbor 第三支柱）；瞬态 `ask` 自动路由 vs sendbox durable；权限安全 | 多 agent 并发实时协调 |
| [Dashboard 待办投影](./dashboard.md) | 跨 session「此刻轮到人做什么」单一视图 | 多 session/待办堆积时 |
| [Execution Policy & Skip Discipline](./execution-policy.md) | 四级门控 / Skip Bias / 跳过审计 | 判断某步跑/跳、如何记录 |
| [RepoMem 层：文档边界与晋升](./repomem-doc-boundary.md) | 三层认知论 / 文档边界表 / Pairing Rules / persist 纪律 | 沉淀知识、晋升 ADR、避免复述 |
| [Verification & Gates](./verification-and-gates.md) | 验证 lens / security-scan MR gate / 评审 / Challenge-before-ack | 验证、发 MR、晋升知识 |
| [Engineering 方法论簇](./methodology/) | persist 提炼的 T1–T9（LLM 测试/验证纪律/契约SSOT/MR/依赖/数据契约/错误处理/本地文档/handoff）| 见各簇文件 |

> **<project> 定制约定总入口**：`.trellis/workflow.md` §<project> 定制层。

---

## ADR Index（架构决策记录）—— RepoMem.read（Phase 1.0b）必读

> 规划前必扫本段，避免重复决策 / 违背既有约束。ADR 收过三门的架构决策（模板 [`decisions/TEMPLATE.md`](./decisions/TEMPLATE.md)）；每条带 `Origin` 溯源。可逆实现选择不进 ADR（留 task notes / 相应 guide）。

| ADR | 标题 | Status | Origin |
|---|---|---|---|
| _（暂无；首条 ADR 落 `decisions/0001-*.md` 后登记于此）_ | | | |

---

## Quick Reference: Thinking Triggers

### When to Think About Cross-Layer Issues

- [ ] Feature touches 3+ layers (API, Service, Component, Database)
- [ ] Data format changes between layers
- [ ] Multiple consumers need the same data
- [ ] You're not sure where to put some logic
- [ ] You are adding an event kind, JSONL record, RPC payload, or config field
- [ ] UI / command code starts casting raw payload fields directly

→ Read [Cross-Layer Thinking Guide](./cross-layer-thinking-guide.md)

### When to Think About Code Reuse

- [ ] You're writing similar code to something that exists
- [ ] You see the same pattern repeated 3+ times
- [ ] You're adding a new field to multiple places
- [ ] **You're modifying any constant or config**
- [ ] **You're creating a new utility/helper function** ← Search first!
- [ ] Two files read the same untyped payload field with local casts
- [ ] Multiple branches update the same derived state from `kind` / `action`

→ Read [Code Reuse Thinking Guide](./code-reuse-thinking-guide.md)

### When Verifying AI Cross-Review Results

- [ ] Reviewer claims "user input can be malicious" → Check the actual data source (internal manifest? user config? external API?)
- [ ] Reviewer flags "missing validation" → Is the data from a trusted internal source?
- [ ] Reviewer says "behavior change" → Read the code comments — is it intentional design?
- [ ] Reviewer identifies a "bug" in test → Mentally delete the feature being tested — does the test still pass? If yes → tautological test

**Common AI reviewer false-positive patterns**:
1. **Trust boundary confusion**: Treating internal data (bundled JSON manifests) as untrusted external input
2. **Ignoring design comments**: Flagging intentional behavior documented in code comments as bugs
3. **Variable misreading**: Not tracing a variable to its actual definition (e.g., Map keyed by path vs name)

**Verification rule**: Every CRITICAL/WARNING finding must be verified against the actual code before prioritizing. Budget ~35% false-positive rate for AI reviews.

---

## Pre-Modification Rule (CRITICAL)

> **Before changing ANY value, ALWAYS search first!**

```bash
# Search for the value you're about to change
grep -r "value_to_change" .
```

This single habit prevents most "forgot to update X" bugs.

---

## How to Use This Directory

1. **Before coding**: Skim the relevant thinking guide
2. **During coding**: If something feels repetitive or complex, check the guides
3. **After bugs**: Add new insights to the relevant guide (learn from mistakes)

---

## Contributing

Found a new "didn't think of that" moment? Add it to the relevant guide.

---

**Core Principle**: 30 minutes of thinking saves 3 hours of debugging.
