# Arbor

> **A stronger agent harness for ultra-long-horizon coding — with a visible multi-agent TUI workspace.**
>
> Lineage: **[Trellis](https://www.npmjs.com/package/@mindfoldhq/trellis)** (workflow engine) × **CodeTeam methodology** (a distilled HarnessStack discipline layer) × **[CCB](https://www.npmjs.com/package/@seemseam/ccb)** (visible multi-agent runtime).
>
> 中文说明见 [README.zh.md](./README.zh.md)。

Arbor combines three things into a harness that survives **ultra-long-horizon coding** (one goal spanning dozens of sessions, many concurrent sub-tasks, needing audit and rollback):

- **Trellis** — the workflow engine (3 phases Plan/Execute/Finish, task system, per-turn breadcrumb).
- **CodeTeam methodology** — the discipline layer: L1–L4 role tiering, explicit gates (incl. auto-judge/HITL), layered memory (RepoMem + ADR + promotion gate + challenge-before-ack), multi-lens verification, sendbox semantic handoff, a pending-actions Dashboard, and a task ledger.
- **CCB** — a visible, controllable multi-agent runtime (rootorc/suborc/impler as real terminals in tmux panes; `ask` A2A auto-replies + retries). It takes over the **live multi-agent coordination** action layer.

Three-layer division: **ledger = your issue tracker · durable semantic handoff = sendbox · transient live coordination = CCB** (see [`ccb-integration.md`](./overlay/spec/guides/ccb-integration.md)).

Arbor is not a fork of Trellis or CCB. It is an **adoptable overlay** that never pollutes the product repo (`.git/info/exclude` + a separate local `hgit` history repo).

## What Arbor adds on top of Trellis

| Capability | Trellis native | Arbor adds |
|---|---|---|
| Role / task tiering L1–L4 | parent/child + subagents | explicit **RootOrche / SubOrche / Impler / subagent**, each running a tailored slice of the pipeline; lifecycle walkthroughs |
| Gates & audit | task/commit confirm | four-level **Execution Policy** (auto / **auto-judge** / ask-first / HITL) + Skip Bias + no-silent-skip audit |
| Layered memory | spec update + journal + mem | **three-tier epistemics** + ADR (with `Origin` traceability) + Document-Boundary table + Pairing Rules + **HITL promotion gate + challenge-before-ack** |
| Verification | single check | multi-lens: check + behavior self-verify + **dependency security-scan as a hard MR gate** + human smoke |
| Cross-session handoff | mem/journal (recall) | **sendbox** directed letters (absolute read_first + process-completeness + lifecycle/WIMTB) |
| Cognitive load | breadcrumb/statusline | **Dashboard** — one projection of "what does the human owe now" across sessions |
| Persistence | local files | task-ledger mirror (one task = one issue, parent/child ↔ L3/L2, WIMTB on finish) |
| Code intelligence | grep/glob | **codegraph** MCP (symbols/callers/impact) feeding red-team evidence + promotion discipline |
| Multi-agent runtime | one-shot subagent | **CCB** (visible tmux-pane agents + `ask` A2A auto-reply/retry); durable → sendbox, tasks → ledger |
| No product-repo pollution | `.trellis/` committed | **`.git/info/exclude` overlay + separate `hgit` history** — versioned/rollbackable, never in feature branches/push |
| Methodology corpus | — | 9 `methodology/` clusters distilled from real projects |

## Install

**Option A — hand a prompt to an agent (recommended).** Paste the bootstrap prompt in [INSTALL.md](./INSTALL.md) into a fresh coding-agent session opened in your repo; it installs the dependencies (Trellis, and optionally CCB / codegraph), runs `trellis init`, clones Arbor, and runs `adopt.sh`.

**Option B — manual.**
```bash
npm i -g @mindfoldhq/trellis            # required; optional: @seemseam/ccb, codegraph
trellis init --claude --codex -u <your-name>
git clone https://github.com/JasonJarvan/arbor.git /tmp/arbor
bash /tmp/arbor/adopt.sh                 # lays overlay, writes .git/info/exclude, builds local history repo
# restart your AI session
```
Step-by-step adoption + adaptation checklist: **[ADOPT.md](./ADOPT.md)**.

## Architecture: overlay + local history repo

- **Overlay** — `overlay/` lays into your project's `.trellis/spec/guides/`, `scripts/`, `.work_context/` templates + a workflow.md customization block.
- **Invisible to the product repo** — those paths go into `.git/info/exclude` (per-clone, uncommitted) → product repo / feature branches / push never see them.
- **Rollbackable** — a separate git repo (`.harness-vcs`, no remote) + an `hgit` wrapper versions the harness; `hgit log` / `hgit checkout <sha> -- <path>` to roll back, decoupled from product `git`.
- **Team / multi-machine** — `hgit remote add` + push to share; or Trellis's native `--workflow-source`.

## Adaptation surface

Replace placeholders when adopting: `<REPO_ROOT>` (your repo's absolute path), task-ledger env (Multica, or your own tracker), subtree/language + security scanners, git/MR conventions, local-docs convention. See ADOPT.md.

## Layout

```
overlay/spec/guides/            # discipline + methodology guides (the core)
overlay/scripts/                # trellis_multica_sync.py (env-configured) + hgit
overlay/work_context-templates/ # sendbox (toAgent/toHuman) + Dashboard scaffolds
overlay/ccb-templates/          # .ccb/ccb.config example (L1–L4 → CCB agents)
overlay/workflow-customization.md  # the workflow.md customization block
INSTALL.md · adopt.sh · ADOPT.md   # install prompt + one-shot adopt + guide
```

## License

Arbor itself (guides / scripts / config templates / docs) is open-source under Apache-2.0 — see [`LICENSE`](./LICENSE).

**Dependencies are separate and not bundled**: Trellis (AGPL-3.0-only), CCB (AGPL-3.0-only), and optional codegraph / Multica are installed by you and remain under their own licenses. Arbor interoperates with them **via the CLI as separate processes** — it is an interoperability overlay, not a derivative work, and redistributes none of their code.
