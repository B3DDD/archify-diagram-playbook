# Agent entry（仓库根）

本仓库是一个 **Agent Skill**：决定「这一刻该不该画 Archify 图、该画哪种」。

**使用方式**：先读同目录的 [`SKILL.md`](SKILL.md)，按其中的触发档位（强/弱/不触发）、类型目录（10 原生 + 23 意图映射）与交付规则执行。

**依赖**：渲染需要 `archify` skill 或 CLI（`node <archify>/bin/archify.mjs`）；本仓库只负责判定与写法，不含渲染器。

**一句话**：值得才画；出手前先讲原因，再问要不要画。
