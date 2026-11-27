---
name: archify-diagram-playbook
description: Use when deciding whether and how to turn an explanation, review, or document into an Archify diagram — architecture layering, cross-role/approval flows, request lifecycles, data flow and compliance, time/cost breakdown, state machines, field alignment. Applies a 4-factor trigger score (many objects / complex relations / clear purpose / diagram beats text), a strong-vs-weak two-tier trigger, and off/ask/auto modes with anti-spam cooldowns, then routes to one of Archify's 10 native types (or tells you the intent is only approximate/not supported). 触发场景：讲解系统架构、跨角色流程、故障复盘、数据链路、交付文档（README/方案/评审材料），或用户问“这里该不该画图、画哪种图、怎么画才不误导”。渲染由 archify skill 完成。
---

# 图解决策层（Archify Diagram Playbook）

这个 skill 不教怎么画图——画图机制在 `archify` skill 里。它只回答：

1. **该不该画？**（四要素打分 + 强弱档）
2. **画哪种？**（10 种原生类型 + 23 种常见意图的映射）
3. **怎么不误导？**（写法规则 + 交付与诚实声明）

## 一、四要素（满分 4，第 4 项是否决项）

| 要素 | 判断问题 |
|---|---|
| 对象多 | ≥3 个实体/角色/系统/阶段/方案？ |
| 关系复杂 | 有依赖/分支/时序/状态/因果/增减/权衡？ |
| 用途明确 | 用于评审/对齐/排障/汇报/决策/记忆？ |
| **图种更优** | **能说出"为什么图比文字/表格好"吗？说不出来就不画。** |

## 二、强弱两档 + 三模式

| 档位 | 条件 | `ask`（默认） | `auto` |
|---|---|---|---|
| **强档** | 4/4 + 用途∈{评审,排障,决策} + 原生类型 + 白名单 + 无冷却 | 问一句 | **直接画** |
| **弱档** | 3/4 且含"图种更优"，或 4/4 但用途∈{对齐,汇报,记忆} | 问一句 | 问一句 |
| 不触发 | ≤2 分，或命中不触发清单 | 不画 | 不画 |

- 模式 `off` 一律不主动；`ask` 默认；`auto` 只对强档白名单直接画。
- **强档白名单**：系统架构/部署评审、跨角色流程（含审批门）、故障复盘、数据链路与合规、交付文档（README/设计/方案/评审材料）。
- **防打扰**：每轮 ≤1 次；同话题冷却 3 轮；拒绝后 10 轮不提同类；候选 ≤2；用户说"别画图"→ 本会话关闭；同主题不重复画。

完整判定表、模板、示例见 [references/trigger.md](references/trigger.md)。

## 三、画哪种：原生 10 类

| 类型 | 一句话 |
|---|---|
| `architecture` | 组件 + 真实边界 + 主路径 |
| `workflow` | 车道 + 阶段 + 每条失败边（泳道就是 lanes） |
| `sequence` | 参与者 + 消息 + 返回 |
| `dataflow` | 每跳一个"是什么数据"的 label |
| `lifecycle` | 状态 + 事件 + 重试 + 终态 |
| `erd` | 表 + 字段 + 键角色 |
| `class` | 类型 + 关系种类 |
| `tree` | 单父层级 |
| `timeline` | 时间戳 + 来源泳道（真实/示意） |
| `waterfall` | Span 嵌套与等待占比（实测/示意） |

**用户说的图种不一定原生支持**：BPMN/活动图/服务蓝图/价值流用 `workflow` 近似；用户旅程图、Git 分支图、鱼骨图**不建议**用 Archify；C4/DDD 上下文映射用 `architecture` 近似。23 种意图的逐条映射与"必须给的输入"见 [references/type-catalog.md](references/type-catalog.md)。

## 四、六条写法规则（摘要）

1. 一张图一件事，主路径 5–9 步；
2. 边界要么是真的，要么别画；
3. 每根箭头写动词或协议；
4. 给证据（文件名/状态码/字段），不给形容词；
5. 示意数据标 `illustrative`；
6. 中文图设 `meta.locale: "zh-CN"`。

反例与自检见 [references/writing-rules.md](references/writing-rules.md)。

## 五、最小流程

1. 打分并判档（强/弱/不触发），需要时用模板问一句；
2. 定类型与主路径（5–9 步），再写节点与关系；
3. 按 `archify` skill 的 `candidate.json` + `finalize <type> ... --quality showcase --json` 执行；
4. 产物：`.html`（交互）+ 需要贴文档时导 `.svg`；候选与收据归档 `.archify/<type>-<slug>-<YYYYMMDD-HHMMSS>/`；
5. 回答里放一次 + 一句能独立读懂的结论；
6. 只有截图看过才说"视觉确认"，否则说"自动校验通过"；
7. **交付前自检**：交付物含 README/设计/方案/报告时——有图吗？图进交付物了吗？图和正文数字一致吗？任一为"否"，本轮不算完成。

## 六、三个已知校验坑

| 报错 | 原因 | 改法 |
|---|---|---|
| `boundaries/0/kind … allowed values` | Architecture 边界 kind 只有 `region` / `security-group` | 用 `region`，语义靠 label |
| `Phase "decide" (2..3) overlaps …` | 阶段区间首尾相接 | 0..1 / 2..3 / 4..5 |
| `composition/ambiguous-corridor` | 两条边共用走廊 | 挪端点列 / 改 route / 删一条并写进卡片 |

另：JSON 必须 UTF-8 **无 BOM**，否则 `Unexpected token '﻿'`。

## 七、绘图签名（默认开）

出图或提问之后，用 2–4 行让人看出"skill 判定过、不是随手画"：

```
【绘图签名】命中：对象多（4 类角色）· 关系复杂（2 条失败边 + 回灌）· 用途=评审 · 图种更优（文字会漏交接）
判档：强档 4/4　图种：architecture（讲"谁在谁的边界内"）
落款：archify-diagram-playbook v0.2.1
```

弱档提问用一行；显式请求可压成一行；不触发时不加（除非用户问为什么没图）。用户说"关掉签名"→ 本会话停用；长期开关写 `[archify signature: off|on]`。**签名与配图开关相互独立。**

## 八、不触发清单

单点定义、翻译、闲聊、情绪支持、单步骤操作、无数据却要统计图、用户明确"只要文字/别画图"、同主题刚画过。

## 九、参考

| 需要什么 | 读哪个 |
|---|---|
| 23 种意图 → 原生类型映射、每类输入 | [references/type-catalog.md](references/type-catalog.md) |
| 四要素判定、强弱档、模板、防打扰、示例 | [references/trigger.md](references/trigger.md) |
| 场景清单（高回报 / 别用） | [references/scenarios.md](references/scenarios.md) |
| 写法与自检 | [references/writing-rules.md](references/writing-rules.md) |
| 交付、归档、诚实声明 | [references/delivery.md](references/delivery.md) |
| 安装到 DSH | [references/dsh-install.md](references/dsh-install.md) |
