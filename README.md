# archify-diagram-playbook

> **A skill that decides *whether* and *which* diagram to draw — not how to render it.**
> Turn "draw me a diagram" into "this diagram helps you make this decision", and keep it honest.

[Archify](https://github.com/tt-a1i/archify) renders beautiful, validated HTML diagrams. What it does not decide is **when a diagram is worth it, which type fits the question, and how not to mislead the reader**. That judgment is what this skill packages.

## Why this exists

Most agent-drawn diagrams fail in one of three ways:

1. **Drawn too often** — a 900 KB interactive canvas to explain a two-line concept;
2. **Wrong type** — a flow chart for a "who waits for whom" question, or an architecture for a state machine;
3. **Confidently wrong** — illustrative numbers that look measured, arrows labelled "调用", boundaries invented for decoration.

This skill adds a gate (`should we draw at all?`), a router (`which of the 10 Archify types?`), six writing rules, and a delivery contract with explicit honesty requirements.

## How it works

![Skill manual](docs/preview/skill-manual.png)

1. **触发判定** — 四要素打分（对象多 / 关系复杂 / 用途明确 / **图种更优**），判强档、弱档或不触发；
2. **路由** — 按"读者在决定什么"选 10 类原生图之一，并说明"你要的图种是原生 / 近似 / 不建议"；
3. **写法** — 六条规则：一张图一件事、真边界、动词标签、证据代替形容词、示意数据标 illustrative、中文设 locale；
4. **成图** — `finalize` 四道门（validate → deliver → check → browser-check），失败就改 `candidate.json` 重跑；
5. **交付** — HTML（交互）+ SVG（贴文档），候选与收据归档到 `.archify/<type>-<slug>-<日期>/`。

交互版：[skill-manual.workflow.html](docs/diagrams/skill-manual.workflow.html) · [SVG](docs/diagrams/skill-manual.workflow.svg)

## Trigger model

**目标：重要场合自动出图，日常对话不打扰。**

| 档位 | 条件 | `ask`（默认） | `auto` |
|---|---|---|---|
| **强档** | 四要素 **4/4** + 用途 ∈ {评审, 排障, 决策} + 原生类型 + 白名单 + 无冷却 | 问一句 | **直接画** |
| **弱档** | 3/4 且含"图种更优"，或 4/4 但用途 ∈ {对齐, 汇报, 记忆} | 问一句 | 问一句 |
| 不触发 | ≤2 分，或命中不触发清单 | 不画 | 不画 |

- **四要素**：对象多（≥3 实体/角色/系统/阶段/方案）· 关系复杂（依赖/分支/时序/状态/因果/增减/权衡）· 用途明确（评审/对齐/排障/汇报/决策/记忆）· **图种更优（否决项：说不出为什么图更好就不画）**。
- **强档白名单**：系统架构/部署评审、跨角色流程（含审批门）、故障复盘、数据链路与合规、交付文档（README/设计/方案/评审材料）。
- **防打扰**：每轮 ≤1 次；同话题冷却 3 轮；拒绝后 10 轮不提同类；候选 ≤2 个；用户说"别画图"→ 本会话关闭；同主题不重复画。
- **模式**：`off`（只被动）/ `ask`（默认，先讲原因再问）/ `auto`（强档直接画）。优先级：本轮显式指令 > 会话状态 > 全局配置 > 默认。

完整判定表、三句提示模板、六个判定示例见 [references/trigger.md](references/trigger.md)。

## Diagram types

Archify **原生 10 类**：`architecture` · `workflow`（泳道即 lanes）· `sequence` · `dataflow` · `lifecycle` · `erd` · `class` · `tree` · `timeline` · `waterfall`。

用户嘴里的图种并不都原生支持，本 skill 会明说：

| 你想画 | 用什么 | 支持度 |
|---|---|---|
| 分层架构 / 部署 / 微服务依赖 / 安全架构 | `architecture` | 原生 |
| 流程图 / 泳道图 / CI-CD / BPMN / 活动图 / 服务蓝图 | `workflow` | 原生 / 近似（BPMN、活动图无元模型） |
| 时序图 / API 调用链 | `sequence` | 原生 |
| 状态机 | `lifecycle` | 原生 |
| 数据平台 / 湖仓 / 血缘 | `dataflow` | 原生 |
| 字段口径 / 表结构 | `erd` | 原生 |
| 组织架构 / 故障树 | `tree` | 原生 / 近似（无与或门） |
| 事故复盘 / 发布史 | `timeline` | 原生 |
| 耗时构成 | `waterfall` | 原生 |
| C4 / DDD 上下文映射 | `architecture` | 近似（一张图一个层级，用 drilldown 串） |
| 用户旅程图 / Git 分支图 / 鱼骨图 | — | **不建议**（语义不匹配） |

23 种意图的逐条映射、每类必给输入、常见误用见 [references/type-catalog.md](references/type-catalog.md)。

## Signature

每次由触发判定出图（或提问）后，会附 2–4 行签名，让人看出"判定过程真实发生"：

```
【绘图签名】命中：对象多（4 类角色）· 关系复杂（2 条失败边 + 回灌）· 用途=评审 · 图种更优（文字会漏交接）
判档：强档 4/4　图种：architecture（讲"谁在谁的边界内"，不是"先做什么后做什么"）
落款：archify-diagram-playbook v0.2.1
```

- 弱档提问：一行版；显式请求：一行版；不触发：不加（除非用户问"为什么没图"）；
- 关掉：会话内说"关掉签名"，或长期在规则文件写 `[archify signature: off]`（恢复 `on`）；
- 签名开关与配图开关**相互独立**。

## Install

### As a DSH skill (recommended for DeepSeek Harness)

```powershell
# Windows
pwsh -File scripts/install.ps1
```

```bash
# macOS / Linux
bash scripts/install.sh
```

Installs to `~/.dsh/skills/archify-diagram-playbook/` — user scope, all sessions, no reinstall later. Project scope option: `scripts/install.ps1 -Project .` → `<workspace>/.dsh/skills/`.

### As a Claude Code / Codex skill

```bash
git clone <this-repo> ~/.claude/skills/archify-diagram-playbook
# Codex: copy to ~/.codex/skills/ or reference SKILL.md from AGENTS.md
```

### Requirements

- The `archify` skill (or CLI) for rendering: `node <archify>/bin/archify.mjs`
- Node.js ≥ 18

## Use

Once installed, ask things like:

- "评审这个架构，顺便画张图" → `architecture`
- "误删文件谁拦截？画出来" → `workflow`
- "这轮 Agent 任务的时间花在哪？" → `waterfall`
- "数据出不出域？" → `dataflow`
- "这里该不该画图、画哪种？" → the gate answers, and may say **no**

## What's inside

| Path | Purpose |
|---|---|
| `SKILL.md` | The skill: trigger score, strong/weak tiers, type router, six rules, flow, three validation traps |
| `references/trigger.md` | 4-factor scoring, strong/weak tiers, off·ask·auto modes, prompt templates, anti-spam rules, worked examples |
| `references/type-catalog.md` | The 10 native types in detail + 23 intents mapped to native / approximate / not-supported |
| `references/scenarios.md` | 10 high-value scenarios + 5 "don't draw" cases |
| `references/writing-rules.md` | Evidence labels, spacing, validation traps, 60-second self-check |
| `references/delivery.md` | HTML/SVG/screenshot, archive layout, honesty table |
| `references/dsh-install.md` | DSH skill roots, verify, update, uninstall |
| `examples/` | Three validated candidates (architecture / workflow / waterfall) |

## Examples

```bash
# from the repo root, with archify installed
node <archify>/bin/archify.mjs finalize architecture examples/p1-rag-architecture.candidate.json examples/out/p1.html --quality showcase --json
node <archify>/bin/archify.mjs finalize workflow     examples/p3-harness-gate.candidate.json   examples/out/p3.html --quality showcase --json
node <archify>/bin/archify.mjs finalize waterfall    examples/p2-agent-run-waterfall.candidate.json examples/out/p2.html --quality showcase --json
```

All three pass `validate → deliver → check → browser-check`. The waterfall's numbers are **illustrative**, not measured — the skill's honesty rule requires saying so.

## Preview

| Architecture — boundaries and the reask gate | Workflow — four failure edges | Waterfall — where the time went |
|---|---|---|
| ![architecture](docs/preview/p1-rag-architecture.png) | ![workflow](docs/preview/p3-harness-gate.png) | ![waterfall](docs/preview/p2-agent-run-waterfall.png) |

Screenshots are the delivered HTML at 1280×800; the waterfall's durations are illustrative and labelled as such in the diagram itself.

## Design principles

1. **No decision, no diagram** — a diagram is evidence for a decision, not decoration.
2. **One message per diagram** — 5–9 steps on the main path; the rest goes to cards or a second diagram.
3. **Boundaries must be real** — a trust boundary you invent becomes a false claim.
4. **Labels are claims** — every arrow carries a verb or protocol.
5. **Illustrative data is labelled** — otherwise it is fabrication.
6. **Claim only what you checked** — automated gates ≠ visual review.

## Compatibility

- **DeepSeek Harness**: auto-discovered skill (`~/.dsh/skills`), validated on 0.2.2-rc.3
- **Claude Code / Codex / other AGENTS.md hosts**: the body is plain Markdown; reference it from your rules file if auto-discovery is unavailable

## License

MIT — see [LICENSE](LICENSE).

## Acknowledgements

Diagram mechanics, schemas, validators and the viewer come from [Archify](https://github.com/tt-a1i/archify) by tt-a1i. This repo only packages the judgment layer on top.
