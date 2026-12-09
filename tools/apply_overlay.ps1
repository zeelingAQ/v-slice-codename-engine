param(
  [Parameter(Mandatory = $true)][string]$Engine
)

# 把本仓库的补丁、CNE 层和转换数据叠到已克隆的宿主引擎上。
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$Engine = (Resolve-Path -LiteralPath $Engine).Path

if (-not (Test-Path -LiteralPath (Join-Path $Engine 'Project.xml'))) {
  throw "找不到 $Engine\Project.xml，请指向宿主引擎根目录"
}

Write-Host "[overlay] 引擎: $Engine"

# 1) 补丁
Get-ChildItem -LiteralPath (Join-Path $repo 'patches') -Filter *.patch | ForEach-Object {
  & git -C $Engine apply $_.FullName
  if ($LASTEXITCODE -ne 0) { throw "补丁打不上: $($_.Name)" }
  Write-Host "  [patch] $($_.Name)"
}

# 2) CNE 层
$layerSrc = Join-Path $repo 'source\funkin\cne'
$layerDst = Join-Path $Engine 'source-originFunkin\funkin\cne'
New-Item -ItemType Directory -Force -Path $layerDst | Out-Null
Copy-Item -Path (Join-Path $layerSrc '*') -Destination $layerDst -Recurse -Force
Write-Host "  [layer] source-originFunkin\funkin\cne"

# 3) 数据与资源
$dataSrc = Join-Path $repo 'data\assets\shared'
$dataDst = Join-Path $Engine 'assets\shared'
if (Test-Path -LiteralPath $dataSrc) {
  Get-ChildItem -LiteralPath $dataSrc -Force | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $dataDst -Recurse -Force
  }
  Write-Host "  [data] assets\shared"
}

Write-Host '[overlay] 完成'