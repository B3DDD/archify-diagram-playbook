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

1. **闸门** — 三问全「是」才继续（要据此做决定 / 会被反复看 / 有边界·顺序·时间）；任一「否」→ 文字、表格或 Mermaid；
2. **路由** — 按"读者在决定什么"选 10 类图之一；
3. **写法** — 六条规则：一张图一件事、真边界、动词标签、证据代替形容词、示意数据标 illustrative、中文设 locale；
4. **成图** — `finalize` 四道门（validate → deliver → check → browser-check），失败就改 `candidate.json` 重跑；
5. **交付** — HTML（交互）+ SVG（贴文档），候选与收据归档到 `.archify/<type>-<slug>-<日期>/`。

交互版：[skill-manual.workflow.html](docs/diagrams/skill-manual.workflow.html) · [SVG](docs/diagrams/skill-manual.workflow.svg)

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
| `SKILL.md` | The skill: gate, type router, six rules, minimal flow, three known validation traps |
| `references/type-router.md` | Per-type input checklists |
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
