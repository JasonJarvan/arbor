---
name: arbor-sync
description: 在 Arbor 模板仓与某个采纳实例仓（如 everme）之间双向同步 overlay guides。push（实例→Arbor）先去隐私化再解冲突；pull（Arbor→实例）先特化占位再解冲突。因需隐私审计 + 冲突调解的判断，必须由 Agent 执行，不能只跑脚本。
---

# arbor-sync：Arbor ↔ 实例仓 双向同步

Arbor（泛化模板，占位 `<REPO_ROOT>`/`<project>`）与实例仓（具体值，harness overlay 在 `.trellis/spec/guides/` 等、`hgit` 记史）**故意解耦**，中间隔一道泛化 gap。同步**不是 git pull**，是**带转换 + 人判断**的操作。脚本（`sync.sh`）只做机械 copy+sed；**你（Agent）负责隐私审计与冲突调解**。

## 前置
确认并设好：
- `ARBOR_ROOT`（Arbor 仓根）、`INSTANCE_ROOT`（实例仓根）
- `INSTANCE_ABS`（实例绝对路径，如 `/abs/path/to/proj`）、`PROJECT`（实例项目名，如 `everme`）
- 同步范围：默认 `spec/guides/`（含 methodology、decisions/TEMPLATE）；`scripts/`、`ccb-templates/`、`workflow-customization.md` 按需。

## push：实例 → Arbor（把实验田改进泛化上推）
1. **选文件**：`hgit -C $INSTANCE_ROOT log`/`diff` 找本轮改动的 guide；或用户点名。
2. **机械泛化**：`sync.sh generalize <files>` → 拷到 staging + sed（`$INSTANCE_ABS`→`<REPO_ROOT>`、`$PROJECT`→`<project>`、`$HOME`→`<HOME>`）。
3. **隐私审计门（阻断，必须过）**：`sync.sh audit <staging>` 扫——绝对路径 / 内部仓名（其它私有项目）/ 密钥 / UUID / 邮箱 / 组织内网名。**有残留就停下修，绝不带泄漏 push。** 脚本报的可疑项你逐条人判（有的是正当示例）。
4. **冲突调解**：`diff` staged-泛化 vs Arbor 当前。Arbor 可能有外部改动——**做意图级合并**，别覆盖无关的 Arbor 改动；真冲突列给用户定。
5. **落定**：给用户看 diff → 批准后写入 Arbor → commit（Apache 头/NOTICE 不动）→ push。

## pull：Arbor → 实例（把模板更新拉回实例）
1. **机械特化**：`sync.sh specialize <files>` → 拷 Arbor overlay 到 staging + sed（`<REPO_ROOT>`→`$INSTANCE_ABS`、`<project>`→`$PROJECT`）。
2. **冲突调解**：`diff` staged-特化 vs 实例当前 guide。实例可能有本地定制——**意图级三方合并**，真冲突列给用户定，别盖掉本地定制。
3. **落定**：给用户看 diff → 批准后写入实例 → `hgit add -f + commit`。

## 铁律
- **绝不盲目覆盖**：两向都先 diff + 意图合并 + 冲突交人。
- **push 前隐私门必过**：审计有泄漏则中止。
- 脚本只做 copy+sed；**审计判断 + 冲突调解是你的活**，这就是它是 Skill 不是纯脚本的原因。
- 只同步 guide 内容；实例特有的 `.ccb/ccb.config`、Multica env、workflow.md 里的 `<project>` 具体值**不上推**（那是实例私有）。
- 主流向是 push（实例=实验田→泛化上模板）；pull 用于模板收到外部贡献时。

## 长期更省心
若把 guide 正文做到**完全泛化**（everme 特例移进 workflow.md 定制层 + host-config），两边 guide 就一致，同步退化成纯拷贝 / `git subtree`，无需本 Skill 的 sed 转换（仍需冲突判断）。见 README「适配面」。
