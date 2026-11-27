# install.ps1 — copy this skill into a DSH skills root (idempotent)
param(
  [switch]$Force,
  [string]$Project = ""
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $PSScriptRoot
$name = 'archify-diagram-playbook'

if ($Project -ne "") {
  $root = Join-Path (Resolve-Path $Project) ".dsh\skills"
} else {
  $root = Join-Path $env:USERPROFILE ".dsh\skills"
}
$dest = Join-Path $root $name

if ((Test-Path $dest) -and -not $Force) {
  Write-Host "已存在：$dest"
  Write-Host "覆盖安装请加 -Force"
  exit 0
}

New-Item -ItemType Directory -Force -Path $root | Out-Null
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $here $dest

# 去掉开发期文件，避免被当作技能内容
foreach ($junk in @('.git', '.gitignore', '.archify')) {
  $p = Join-Path $dest $junk
  if (Test-Path $p) { Remove-Item -Recurse -Force $p }
}

Write-Host "已安装：$dest"
Write-Host "验证：新开一轮对话，skill 列表里应出现 $name；或让 agent 调用 skill 工具加载它。"
