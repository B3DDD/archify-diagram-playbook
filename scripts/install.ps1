# install.ps1 — copy this skill into any Agent host's skills directory (idempotent)
# 用法：
#   pwsh -File scripts/install.ps1                                   # DSH 用户级 ~/.dsh/skills
#   pwsh -File scripts/install.ps1 -Project .                        # 当前项目 .dsh/skills
#   pwsh -File scripts/install.ps1 -Dest "C:\Users\me\.claude\skills\archify-diagram-playbook"
#   pwsh -File scripts/install.ps1 -Force                            # 覆盖
param(
  [switch]$Force,
  [string]$Project = "",
  [string]$Dest = ""
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $PSScriptRoot
$name = 'archify-diagram-playbook'

if ($Dest -ne "") {
  $dest = $Dest
} elseif ($Project -ne "") {
  $dest = Join-Path (Resolve-Path $Project) ".dsh\skills\$name"
} else {
  $dest = Join-Path $env:USERPROFILE ".dsh\skills\$name"
}

if ((Test-Path $dest) -and -not $Force) {
  Write-Host "已存在：$dest"
  Write-Host "覆盖安装请加 -Force"
  exit 0
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $here $dest

# 去掉开发期文件，避免被当作技能内容
foreach ($junk in @('.git', '.gitignore', '.archify')) {
  $p = Join-Path $dest $junk
  if (Test-Path $p) { Remove-Item -Recurse -Force $p }
}

Write-Host "已安装：$dest"
Write-Host "验证：新开一轮对话，skill 列表里应出现 $name；或让 agent 调用 skill 工具加载它。"
