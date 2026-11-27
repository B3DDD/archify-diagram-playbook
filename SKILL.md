---
name: archify-diagram-playbook
description: Use when a reply or document needs a diagram to support a decision — system layering and boundaries, approval/gate flows, request lifecycles, data flow and compliance, time/cost breakdown, state transitions, or field/schema alignment. Decides whether to draw at all, which Archify diagram type fits, how to keep the diagram honest (evidence labels, illustrative data), and how to deliver it (interactive HTML, SVG, screenshot). 触发场景：评审架构/审批流程/时间成本/数据链路/状态机/字段口径，或用户问“这里该不该画图、画哪种图、怎么画才不误导”。渲染由 archify skill 完成。
---

# 图解决策层（Archify Diagram Playbook）

这个 skill 不教怎么画图——画图的机制在 `archify` skill 里。它只回答三个问题：

1. **这一轮该不该配图？**
2. **该配哪种图？**
3. **怎么让这张图可交付、不误导？**

## 一、先过闸门：这张图帮谁做什么决定

写不出这句话，就不画。Archify 是决策工具，不是装饰。

**A 类（决定型）**：三个问题全"是"才画：

1. 读者要据此做决定吗？（评审、立项、验收、排障、判断能力）
2. 它会被反复看、甚至被点开探索吗？（不只是聊天里扫一眼）
3. 图里有"边界/顺序/时间"这类一画就清楚、一说就绕晕的关系吗？

任一为"否"→ 写文字、表格或 Mermaid。

**B 类（产出物型）**：交付物本身就是给人看的文档时，**默认配一张核心图，不需要用户再要**：

| 交付物 | 默认画什么 |
|---|---|
| 项目/仓库 README、落地页 | 一张核心 `architecture` |
| 设计文档、技术方案 | 对应类型一张（流程 `workflow` / 数据 `dataflow`） |
| 复盘、事故报告 | `timeline` 或 `waterfall` |
| 客户提案（合规/数据出域） | `dataflow` 或 `architecture` |
| 课程、知识体系 | `tree` |

**没有图的 README 不算完成**；交付前按第四节第 7 步自检。

## 二、类型路由：读者在决定什么 → 画哪种

| 读者在决定 | 类型 | 一句话 |
|---|---|---|
| 系统怎么分层、边界在哪、谁依赖谁 | `architecture` | 组件 + 真实边界 + 主路径 |
| 流程会不会卡、谁审批、哪里会失败 | `workflow` | 车道 + 阶段 + 每条失败边 |
| 一次请求里谁等谁、何时并发 | `sequence` | 参与者 + 消息 + 返回 |
| 数据/单据/钱流向哪、哪里脱敏 | `dataflow` | 每跳一个 label（是什么数据） |
| 时间花在哪（含等待与重叠） | `waterfall` | 父 span + 子步骤 start/duration |
| 状态怎么流转、怎么重试 | `lifecycle` | 主路径 + 每条转移（含失败回边） |
| 字段口径是否一致 | `erd` | 表 + 字段 + 键角色 |
| 事件先后（事故/发布） | `timeline` | 时间戳 + 来源车道 |
| 模块/能力怎么拆 | `tree` | 单父包含关系 |
| 类/接口关系 | `class` | 类型 + 关系种类 |

详细判据与输入清单见 [references/type-router.md](references/type-router.md)。

## 三、六条硬规则（决定图"好看且不假"）

1. **一张图只说一件事**：主路径 5–9 步；多出来的进 `cards` 或第二张图。
2. **边界要么是真的，要么别画**：`region` / `security-group` 会被读者当成部署与信任事实。
3. **每根箭头写动词或协议**：`召回` / `审批拒绝` / `HTTPS`；不要"调用""处理"这类空词。
4. **给证据，不给形容词**：节点写 `synonyms.py`、`denied_*`、`trace_id`，不写"智能""高效"。
5. **示意数据必须标 `illustrative`**：数字不是实测就要写清楚，否则就是造假。
6. **中文图设 `meta.locale: "zh-CN"`**，否则 Viewer 按钮是英文。

完整写法与反例见 [references/writing-rules.md](references/writing-rules.md)。

## 四、最小流程

1. 写一句"这张图帮谁做什么决定"；
2. 定类型（第二节），定主路径（5–9 步），再写节点与关系；
3. 按 `archify` skill 的 `candidate.json` + `finalize <type> ... --quality showcase --json` 执行；
4. 产物：`.html`（交互）+ 需要贴文档时导 `.svg`；候选与收据归档 `.archify/<type>-<slug>-<YYYYMMDD-HHMMSS>/`；
5. 自检：从起点沿箭头走一遍，条件（审批/分支/失败）必须在节点或箭头上看得见；
6. 回答里放**一次**（每轮最多一张）+ 一句能独立读懂的结论；
7. 只有真的截图看过，才说"视觉确认"；否则说"自动校验通过"；
8. **交付前自检（B 类必查）**：交付物里有 README/设计文档/方案/报告吗？→ 有没有图？图进交付物了吗？图与正文数字一致吗？三项任一为"否"，本轮不算完成。

交付与归档细则见 [references/delivery.md](references/delivery.md)。

## 五、三个已知校验坑（省你半小时）

| 报错 | 原因 | 改法 |
|---|---|---|
| `boundaries/0/kind must be equal to one of the allowed values` | Architecture 的边界 kind 只有 `region` / `security-group` | 用 `region`，语义靠 label 表达 |
| `Phase "decide" (2..3) overlaps phase "check" (0..2)` | Workflow 阶段区间首尾相接 | 改成 0..1 / 2..3 / 4..5 |
| `composition/ambiguous-corridor` | 两条边共享同一条走廊 | 挪端点列、改 `route`，或去掉一条边并由卡片说明 |

另：写 JSON 用 UTF-8 **无 BOM**，带 BOM 会报 `Unexpected token '﻿'`。

## 六、什么时候不要用

| 场合 | 替代 |
|---|---|
| 聊天里随口解释概念 | 文字或 Mermaid |
| 图要进 Word/PPT 且对方要改 | 导 SVG 当底稿，或文档里重画 |
| 数据实测且频繁变 | 脚本生成的结果表/截图 |
| 全景 40+ 节点 | 拆 overview + drilldown |
| 像素级/工程制图 | 专业工具 |

场景清单（含 10 个高回报 + 5 个别用）见 [references/scenarios.md](references/scenarios.md)。

## 七、样例

`examples/` 里三个可直接 `finalize` 的候选（架构 / 流程 / 瀑布），来自真实项目，标注了各自的"为什么值得画"。

## 八、安装到 DSH

见 [references/dsh-install.md](references/dsh-install.md)：用户级 `~/.dsh/skills/` 与项目级 `<workspace>/.dsh/skills/` 两种位置、验证方法、更新与卸载。
