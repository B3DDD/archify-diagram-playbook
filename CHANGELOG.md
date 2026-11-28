# Changelog

## 0.3.0 — 2026-11-28

- **Multi-host packaging**: `references/hosts.md` with a per-host install matrix (DSH, Claude Code, Codex, opencode, Kimi, GrokBot, AutoCLAW/WorkBuddy/Zcode) plus three zero-install fallbacks.
- Installers accept an arbitrary destination: `install.ps1 -Dest <path>` / `install.sh --dest <path>`.
- Ship `AGENTS.md` and `CLAUDE.md` entry files so AGENTS.md/CLAUDE.md-aware hosts discover the skill after cloning.
- README rewritten around the tagline **「给 Archify 装个扳机：值得才画」** with a 3-line pitch, honest failure modes, and the host matrix.

## 0.2.1 — 2026-11-27

- Add **drawing signature**: 2–4 lines stating which 4-factor criteria fired, the tier, the chosen diagram type and why, signed with the skill name and version.
- Signature has three forms (strong-tier 3 lines / weak-tier prompt 1 line / explicit request 1 line), a per-session off switch and a durable `[archify signature: off]` toggle independent of the diagram switch.

## 0.2.0 — 2026-11-27

- **Type catalog**: all 10 native Archify types with scenarios, what they show, required prompt inputs, trigger signals and common misuse; plus 23 requested diagram kinds mapped to native / approximate / not-supported (BPMN, swimlane, C4, DDD, journey map, git graph, fishbone, FTA…).
- **Trigger model**: 4-factor score (many objects / complex relations / clear purpose / diagram beats text), strong-vs-weak two-tier trigger, `off`/`ask`/`auto` modes, three prompt templates, eight anti-spam rules, six worked judgments.
- Split `type-router.md` into `type-catalog.md` (what exists) and `trigger.md` (when it fires).

## 0.1.2 — 2026-11-27

- Add **artifact trigger (B)**: a README / design doc / report / proposal ships with one core diagram by default, without the user asking.
- Add pre-delivery self-check: diagram exists, diagram is referenced by the artifact, numbers/boundaries agree with the text.

## 0.1.1 — 2026-11-27

- Add the skill-manual workflow diagram (gate → router → rules → finalize → delivery, with a "don't draw" branch and a repair loop) to the README.
- Export SVG and a 1280×800 preview.

## 0.1.0 — 2026-11-27

- Initial skill: decision gate, 10-type router, six writing rules, delivery contract.
- References: type router, scenarios (10 high-value + 5 don'ts), writing rules with three known validation traps, DSH install guide.
- Examples: three validated candidates (architecture, workflow, waterfall) with honest labelling of illustrative data.
- Install scripts for Windows (PowerShell) and macOS/Linux.
