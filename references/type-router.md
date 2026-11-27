# 类型路由：读者在决定什么 → 画哪种图

## 快速判断

- **结构**（有什么、边界在哪）→ `architecture`
- **动作**（按什么顺序、谁批准）→ `workflow` / `sequence`
- **资源**（数据、单据、钱）→ `dataflow`
- **时间**（耗时构成、事件先后）→ `waterfall` / `timeline`
- **状态**（怎么流转、怎么重试）→ `lifecycle`
- **口径**（字段是否一致）→ `erd`
- **层级**（模块/能力怎么拆）→ `tree`
- **类型系统** → `class`

## 十种类型的输入清单

### architecture
- 主路径组件（5–9 个），每个：`label` + `sublabel`（文件/端口/角色）+ 有证据时给 `tag`
- 真实边界（部署域、安全组、进程）；不要为了好看画边界
- 关系：谁调用谁、协议/动词、是否异步（`variant: dashed`）
- 2 张卡片：为什么这样分层 / 边界与代价

### workflow
- 车道（调用方 / 守卫 / 审批 / 执行…），每条车道一个职责
- 阶段（校验 / 决策 / 执行），区间不重叠
- 节点：`lane` + `col` + 类型（`security` 用于闸门）
- 每条失败边都要有落点（`denied_*`），不要只有 happy path

### sequence
- 参与者（人 / 服务 / 存储），每个真实存在
- 消息：方向、方法/协议、同步或异步
- 返回与超时；参与者内部动作写在消息 `note` 上，不要另起参与者

### dataflow
- 2–5 个阶段，每跳一个 `label` 说明"是什么数据"
- `security` 变体专用于 PII/策略，`dashed` 用于异步批量
- 终点若是存储，用 `database` 并写出 store 名

### waterfall
- 父 span（整轮任务）+ 子步骤（`start` + `duration`）
- 等待类步骤单独一条（审批/排队/IO），这是这张图的价值所在
- `meta.unit` 明确（s/ms），`meta.evidence: "illustrative"` 若不是实测

### lifecycle
- 主路径状态；每条转移（含失败回边）
- 终态明确；卡住能否回到可编辑态

### erd
- 表 + 每个物理列（类型、注释）、键角色（`pk`/`fk`，复合键用列表）
- 按功能域分组；超过 ~8 表/50 字段改用 `standard` 并考虑拆图

### timeline / tree / class
- `timeline`：时间戳事件 + 来源车道，不写"大约"
- `tree`：单父包含；超过 3 层考虑 drilldown
- `class`：类型 + 关系种类（依赖/关联/继承/实现/组合）

## 拿不准时

`archify` skill 提供 `node bin/archify.mjs guide "<scenario>" --json`，用一句话场景让它给类型建议；它给的是结构参考，不是事实来源。
