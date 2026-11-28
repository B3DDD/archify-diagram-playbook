# 各宿主安装矩阵

> 状态说明：✅ = 官方约定或本机已验证；🟡 = 约定存在但未逐一验证，按「零安装」兜底一样能用。

## 一、一句话安装（任意宿主）

```powershell
# Windows：把 -Dest 换成宿主的 skills 根目录 + 技能名
pwsh -File scripts/install.ps1 -Dest "$env:USERPROFILE\.claude\skills\archify-diagram-playbook"
```

```bash
# macOS / Linux
bash scripts/install.sh --dest ~/.claude/skills/archify-diagram-playbook
```

安装 = 复制整个仓库到目标目录（含 `SKILL.md`、`references/`、`examples/`）。宿主只要能识别「目录里有 `SKILL.md`」或「一个 `*.md` 技能文件」，就能加载。

## 二、逐宿主

### DeepSeek Harness（DSH）✅

| 项 | 值 |
|---|---|
| 用户级 | `~/.dsh/skills/archify-diagram-playbook/` |
| 项目级 | `<workspace>/.dsh/skills/archify-diagram-playbook/` |
| 安装 | `pwsh -File scripts/install.ps1`（默认用户级） |
| 验证 | 新一轮对话的 skill 列表出现该名字；或让 Agent 用 `skill` 工具加载它 |
| 更新 / 卸载 | `-Force` 覆盖；删除目录即卸载 |

### Claude Code ✅

| 项 | 值 |
|---|---|
| 用户级 | `~/.claude/skills/<name>/SKILL.md` |
| 项目级 | `<repo>/.claude/skills/<name>/SKILL.md` |
| 安装 | `git clone <repo> ~/.claude/skills/archify-diagram-playbook` 或 `install.ps1 -Dest ...` |
| 验证 | `/skills` 或让 Claude 说明它有哪些 skill |
| 注意 | 技能名与目录名保持 kebab-case 一致 |

### Codex CLI ✅（约定）

| 项 | 值 |
|---|---|
| 用户级 | `~/.agents/skills/<name>/SKILL.md` |
| 项目级 | `<repo>/.agents/skills/<name>/SKILL.md` |
| 规则文件 | `AGENTS.md`（本仓库已带，克隆后可直接引用） |
| 说明 | Codex 同时认 `AGENTS.md`，用零安装方式也稳 |

### opencode ✅（约定）

| 项 | 值 |
|---|---|
| 路径 | `~/.config/opencode/skills/`、`.opencode/skills/` 或 `.agents/skills/` |

### Kimi Code CLI 🟡

| 项 | 值 |
|---|---|
| 做法 | `kimi --skills-dir <repo路径>` 指向本仓库；或复制到其默认 skills 目录（以 `kimi --help` 输出为准） |
| 兜底 | 在项目规则文件里引用 `SKILL.md` 路径 |

### GrokBot / Grok CLI 🟡

| 项 | 值 |
|---|---|
| 做法 | 若识别 `SKILL.md`，放其 skills 目录；否则用零安装 |
| 兜底 | 把 `SKILL.md` 内容并入规则文件，或让 Agent 读仓库 URL |

### AutoCLAW / WorkBuddy / Zcode 🟡

未见公开的技能目录规范，用三种通用办法：

1. **规则引用**：`需要判断是否配图时，读取 <repo>/SKILL.md 并按其执行。`
2. **内容内联**：把 `SKILL.md` 贴进系统提示 / 项目规则。
3. **URL 直读**：把仓库地址给 Agent，先读 `SKILL.md` 再干活。

## 三、零安装三法（任何 Agent 都能用）

| 方法 | 适用 | 代价 |
|---|---|---|
| 规则文件里写一行引用 | 有 AGENTS.md / CLAUDE.md / 系统提示的宿主 | 每次会话读一次文件 |
| 把 SKILL.md 内联进规则 | 没有技能机制、只能配 prompt 的宿主 | 占上下文（约 3k token） |
| 给仓库 URL 让 Agent 自读 | 一次性任务、临时环境 | 需要网络 |

## 四、常见问题

| 现象 | 原因 | 处理 |
|---|---|---|
| 宿主没发现技能 | 目录少一层（直接把文件放进 skills 根）或名字不是 kebab-case | 确保是 `<skills根>/archify-diagram-playbook/SKILL.md` |
| 加载了但不会画 | 只装了本 Skill，没装 `archify` | 先装 archify（渲染器），本 Skill 只负责判定 |
| 两个技能同名冲突 | 多份安装（用户级 + 项目级） | 删掉项目级那份，保留用户级 |
| 画像不对/太啰嗦 | 触发模式太激进 | 在规则文件写 `[archify signature: off]` 或把模式调成 `ask` |
| 更新后行为没变 | 宿主缓存了技能 | 重启宿主，或重新加载技能目录 |
