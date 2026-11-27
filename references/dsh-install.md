# 在 DeepSeek Harness（DSH）里安装这个 skill

## 它会出现在哪

DSH 的 `skill-filesystem` 提供方按固定根目录扫描（目录内含 `SKILL.md` 即被识别）：

| 作用域 | 路径 | 说明 |
|---|---|---|
| 用户级（推荐） | `~/.dsh/skills/<name>/SKILL.md` | 对所有会话、所有工作区生效 |
| 用户级（共享 agents 根） | `~/.agents/skills/<name>/SKILL.md` | 与其它 agent 共享 |
| 项目级 | `<workspace>/.dsh/skills/<name>/SKILL.md` | 只在这个项目生效，优先级更高 |
| 项目级（agents） | `<workspace>/.agents/skills/<name>/SKILL.md` | 同上 |

技能名必须是 kebab-case（`^[a-z0-9]+(-[a-z0-9]+)*$`）；目录名建议与 `name` 一致。

## 安装（Windows / PowerShell）

```powershell
# 在仓库根目录执行
pwsh -File scripts/install.ps1
# 或手动复制
Copy-Item -Recurse -Force .\archify-diagram-playbook "$env:USERPROFILE\.dsh\skills\archify-diagram-playbook"
```

## 安装（macOS / Linux）

```bash
bash scripts/install.sh
```

## 验证

1. **文件在**：`~/.dsh/skills/archify-diagram-playbook/SKILL.md` 存在；
2. **被识别**：在 DSH 里新开一轮，skill 目录里应出现 `archify-diagram-playbook`；
3. **能加载**：让 agent 调用 `skill` 工具、名字传 `archify-diagram-playbook`，应返回本文件正文；
4. **能触发**：问一个"该不该画架构图/画哪种图"的问题，看它是否被自动选中。

> DSH 对 skill 目录有文件监听，通常无需重启；若无变化，重启一次 Desktop。

## 更新

```powershell
# 拉新版本后重装（覆盖）
pwsh -File scripts/install.ps1 -Force
```

## 卸载

```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\.dsh\skills\archify-diagram-playbook"
```

## 依赖

- 本 skill 只做判断与流程，**渲染需要 `archify` skill（或 archify CLI）**；
- CLI 入口：`node <archify-skill-dir>/bin/archify.mjs`；
- 没有 Node 时无法生成图，此时退回 Mermaid 或文字表格。
