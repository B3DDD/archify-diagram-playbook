# 写作规则：让图好看且不假

## 六条硬规则

### 1. 一张图只说一件事

- 主路径 5–9 步；超过 9 步就拆图或用 `cards` 补充。
- 只画"回答当前决定"需要的分支；其他能力进卡片或第二张图。
- 反例：把 CI/CD、监控、权限、计费全塞进一张架构图，读者只会记住"很复杂"。

### 2. 边界要么是真的，要么别画

- `region` / `security-group` 会被读者当成部署域与信任边界。
- 如果只是想分组好看，用节点分组或卡片，不要画边界框。
- 边界必须包住它的全部成员，且外部参与者留在框外。

### 3. 每根箭头写动词或协议

| 好 | 差 |
|---|---|
| `召回`、`审批拒绝`、`HTTPS`、`enqueue` | `调用`、`处理`、`数据` |
| `verify JWT` | `验证` |
| `冻结集回放` | `测试` |

方向也要有意义：返回用 `role: "return"`（workflow）或反向消息（sequence），不要画成双向箭头含糊过去。

### 4. 给证据，不给形容词

- 节点 `sublabel` 写文件名/端口/状态码：`synonyms.py`、`denied_*`、`:8000`。
- 卡片写"为什么"和"代价"，不写"高效""智能""领先"。
- 有仓库来源时，把文件路径放进 `sources`（architecture 支持），让图可核。

### 5. 示意数据必须标 `illustrative`

- 任何不是实测的数字（耗时、金额、百分比），都要么标 `meta.evidence: "illustrative"`，要么在副标题写"示意数据"。
- 与真实报告冲突时以报告为准；图只是表达，不是数据源。

### 6. 中文图设 `meta.locale: "zh-CN"`

- 否则 Viewer 的按钮/提示是英文，一眼看出是拼装货。
- 产品名、协议名、命令保持原文（`BM25`、`MCP`、`denied_approval`）。

## 标签与间距

- 关系标签要为箭头留空间：`label` 越长，两侧节点越要拉开；Archify 会报 `label collision` 时优先缩短标签，其次挪节点。
- 同一行/列的节点宽度尽量一致；`sublabel` 控制在 12–16 个汉字内。
- 图例（`meta.legend`）只在颜色承担语义时给，且要写出真实角色名。

## 三个已知校验坑

| 报错 | 原因 | 改法 |
|---|---|---|
| `boundaries/0/kind must be equal to one of the allowed values` | Architecture 边界 kind 只有 `region` / `security-group` | 用 `region`，语义靠 label |
| `Phase "decide" (2..3) overlaps phase "check" (0..2)` | 阶段区间首尾相接 | 0..1 / 2..3 / 4..5 |
| `composition/ambiguous-corridor` | 两条边共用同一条走廊 | 挪端点列、改 `route`、或删一条边并写进卡片 |

**编码坑**：candidate JSON 必须 UTF-8 **无 BOM**；PowerShell `Set-Content -Encoding UTF8` 会写 BOM，导致 `Unexpected token '﻿'`。用 `[IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($false)))`。

## 自检清单（交付前 60 秒）

1. 从起点沿箭头走一遍：主路径能不能不回头走完？
2. 每个分支的条件，读者能不能在节点或箭头上看见？
3. 有没有"看起来很真但没有来源"的数字？→ 标 illustrative 或删掉
4. 图里有没有形容词？→ 换成证据
5. 缩小到 50% 还能读出主路径吗？→ 不能就拆图
