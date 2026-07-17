# Arbor Guides

> Arbor 在 Trellis `.trellis/spec/guides/` 上叠加的**纪律与方法论**。规划/实现/评审时按需读对应 guide。总入口约定见 `.trellis/workflow.md` 的定制层。

## Guides

| Guide | 用途 | 何时读 |
|-------|------|--------|
| [角色层与任务分层 L1–L4](./roles-and-tiering.md) | L4 RootOrche / L3 SubOrche / L2 Impler / L1 subagent + 各级 steps + 生命周期场景 | 多 session 协作、分解/派活 |
| [Execution Policy & Skip](./execution-policy.md) | 四级门控（auto/auto-judge/ask-first/HITL）+ Skip Bias + 跳过审计 + hooks add-only | 判断某步跑/跳、如何记录 |
| [RepoMem 层：文档边界与晋升](./repomem-doc-boundary.md) | 三层认知论 + Document Boundary 权威表 + Pairing Rules + persist 纪律 + read 装载 | 沉淀知识、晋升 ADR、避免复述 |
| [Verification & Gates](./verification-and-gates.md) | 多 lens 验证 + security-scan 接 MR 硬门 + 评审 + Challenge-before-ack | 验证、发 MR、晋升知识 |
| [Sendbox 定向交办](./sendbox.md) | 跨 session 角色交办（read_first 绝对路径 + process-completeness + 生命周期/WIMTB） | durable handoff / 回报 |
| [Dashboard 待办投影](./dashboard.md) | 跨 session「此刻轮到人做什么」单一视图 | 多 session/待办堆积 |
| [CCB 集成](./ccb-integration.md) | 可见多代理运行时（第三支柱）；瞬态 `ask` vs sendbox durable；权限安全；CCB Role vs L1–L4 | 多 agent 并发实时协调 |
| [HS 15-step 落点映射](./pipeline-mapping.md) | HarnessStack 15 步 → Trellis 3 阶段/guides 对照 | 想知道某方法论步进哪了 |
| [Engineering 方法论簇](./methodology/) | T1–T9（LLM 测试 / 验证纪律 / 契约防漂移 / MR / 依赖治理 / 数据契约 / 错误处理 / 本地文档 / handoff 归因）+ Tier3 | 对应场景取用 |
| [ADR 模板](./decisions/TEMPLATE.md) | 架构决策记录（三门自检 + `Origin` 溯源） | 产生 durable 架构决策时 |

## ADR Index（RepoMem.read 必读）

> 规划前必扫，避免重复决策 / 违背既有约束。ADR 只收过三门（难逆/反直觉/真权衡）的架构决策；可逆实现选择留 task notes 或相应 guide。

| ADR | 标题 | Status | Origin |
|---|---|---|---|
| _（暂无；首条落 `decisions/0001-*.md` 后登记于此）_ | | | |
