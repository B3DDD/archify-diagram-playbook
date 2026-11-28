# archify-diagram-playbook

**给 Archify 装个扳机：值得才画。**

> Archify 很强，但 Agent 一装上就容易变成“每句话配一张图”。这个 Skill 只干一件事：**判断这一刻该不该画、该画哪种**——出手前先讲原因，再问你要不要画。
>
> **A trigger layer for Archify — draw only when it matters.**

[Archify](https://github.com/tt-a1i/archify) 负责画得漂亮、校验得住；它不负责决定“**这张图值不值得画**”。这一层判断，就是这个 Skill 打包的东西：4 要素打分 · 强/弱两档 · off/ask/auto 三模式 · 防打扰冷却 · 10 种原生图型 · 23 种常见图种映射（原生/近似/不建议）。

## Why this exists

Agent 画的图通常死在三种地方：

1. **画太勤** —— 两句话能说清的事，甩一张 900 KB 的交互图；
2. **选错型** —— “谁等谁”画成流程图，“状态流转”画成架构图；
3. **假得理直气壮** —— 示意数据当实测、箭头写“调用”、边界是装饰。

这个 Skill 加了四道约束：**闸门**（该不该画）· **路由**（画哪种）· **六条写法规则**（怎么不误导）· **交付契约**（HTML/SVG + 诚实声明）。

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

### Any other Agent host（Claude Code / Codex / Kimi / GrokBot / AutoCLAW / WorkBuddy / Zcode …）

通用安装器：把仓库复制到**任意宿主**的 skills 目录，路径由你指定：

```powershell
# Windows：-Dest 指向宿主的技能根目录
pwsh -File scripts/install.ps1 -Dest "$env:USERPROFILE\.claude\skills\archify-diagram-playbook"
```

```bash
# macOS / Linux
bash scripts/install.sh --dest ~/.claude/skills/archify-diagram-playbook
```

| 宿主 | 放哪里（已知/约定） | 状态 |
|---|---|---|
| **DeepSeek Harness (DSH)** | `~/.dsh/skills/<name>/` 或 `<workspace>/.dsh/skills/` | ✅ 本机已装并验证 |
| **Claude Code** | `~/.claude/skills/<name>/` 或 `.claude/skills/` | ✅ 官方约定 |
| **Codex CLI** | `~/.agents/skills/<name>/` 或 `.agents/skills/`；也读 `AGENTS.md` | ✅ 约定（本仓库带 `AGENTS.md`） |
| **opencode** | `~/.config/opencode/skills/`、`.opencode/skills/` 或 `.agents/skills/` | ✅ 约定 |
| **Kimi Code CLI** | 用 `--skills-dir <repo>` 指向本仓库；默认目录以 `kimi --help` 为准 | 🟡 建议这样接 |
| **GrokBot / Grok CLI** | 若宿主识别 `SKILL.md`，放其 skills 目录；否则用下面的「零安装」 | 🟡 待确认 |
| **AutoCLAW / WorkBuddy / Zcode** | 未见公开技能目录规范 → 用「零安装」三法 | 🟡 通用兜底 |

### 零安装（任何 Agent 都能用，推荐作为兜底）

1. **规则文件引用**：在你的 `AGENTS.md` / `CLAUDE.md` / 系统提示里写一行——
   `需要判断是否配图时，读取 <repo>/SKILL.md 并按其执行。`
2. **直接喂文件**：把 `SKILL.md` 内容贴进宿主的 system prompt 或项目规则；
3. **给 URL**：把仓库地址发给 Agent，让它先读 `SKILL.md` 再干活（最通用，但每会话多一次读取）。

本仓库已内置 `AGENTS.md` 与 `CLAUDE.md` 两个入口文件，AGENTS.md/CLAUDE.md 感知型宿主克隆后即可自动发现。

### Requirements

- The `archify` skill (or CLI) for rendering: `node <archify>/bin/archify.mjs`
- Node.js ≥ 18

各宿主的详细路径、验证方法、更新与卸载见 [references/hosts.md](references/hosts.md)。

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
| `references/hosts.md` | Per-host install matrix (DSH / Claude Code / Codex / Kimi / GrokBot / AutoCLAW …) + zero-install fallbacks |
| `AGENTS.md` · `CLAUDE.md` | 入口文件：让 AGENTS.md/CLAUDE.md 感知型宿主克隆即发现 |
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
