#requires -Version 5
<#
  疾病频率补丁（Application-steam-x64.exe, 1.0.7 build 170910）
  作用：让疾病抽签随游戏时间推进，而不是随帧 —— 倍速不再稀释；抽签分母改用实际市民数 —— 人口不再放大；
        读档瞬间的异常时间步被截断（避免读档白送一次病）；满健康市民几乎不发病。
  本补丁与「资源上限补丁」互不重叠，可任意顺序安装；两者都装也没问题。
  用法：
    powershell -ExecutionPolicy Bypass -File DiseasePatcher.ps1 -GameDir "<游戏目录>"          # 安装
    powershell -ExecutionPolicy Bypass -File DiseasePatcher.ps1 -GameDir "<游戏目录>" -Restore # 还原
#>
param(
  [string]$GameDir,
  [switch]$Restore,
  [switch]$Status
)
$ErrorActionPreference = "Stop"
$exeName = "Application-steam-x64.exe"

if (-not $GameDir) { $GameDir = Split-Path -Parent $PSScriptRoot }
$exe = Join-Path $GameDir $exeName
if (-not (Test-Path $exe)) { Write-Host "找不到 $exeName：$GameDir" -ForegroundColor Red; exit 1 }
if (Get-Process -Name "Application-steam-x64" -ErrorAction SilentlyContinue) {
  Write-Host "游戏正在运行，请先退出。" -ForegroundColor Red; exit 1
}

function HexToBytes([string]$hex) {
  $n = [int]($hex.Length / 2)
  $a = New-Object byte[] $n
  for ($i = 0; $i -lt $n; $i++) { $a[$i] = [Convert]::ToByte($hex.Substring($i * 2, 2), 16) }
  return ,$a
}
function Eq([byte[]]$buf, [int]$off, [byte[]]$pat) {
  if ($off -lt 0 -or $off + $pat.Length -gt $buf.Length) { return $false }
  for ($i = 0; $i -lt $pat.Length; $i++) { if ($buf[$off + $i] -ne $pat[$i]) { return $false } }
  return $true
}

$blocksFile = Join-Path $PSScriptRoot "blocks.json"
if (-not (Test-Path $blocksFile)) { Write-Host "缺少 blocks.json" -ForegroundColor Red; exit 1 }
$blocks = Get-Content $blocksFile -Raw -Encoding UTF8 | ConvertFrom-Json

$bytes = [IO.File]::ReadAllBytes($exe)
$patched = 0; $clean = 0; $bad = @()
foreach ($b in $blocks) {
  $old = HexToBytes $b.old; $new = HexToBytes $b.new
  if (Eq $bytes $b.off $new) { $patched++ }
  elseif (Eq $bytes $b.off $old) { $clean++ }
  else { $bad += $b.off }
}

if ($Restore) {
  $bak = "$exe.disease-bak"
  if (Test-Path $bak) {
    Copy-Item $bak $exe -Force
    Write-Host "已还原：$exeName" -ForegroundColor Green
  } else {
    Write-Host "没有找到备份 $($exeName).disease-bak，无法还原。" -ForegroundColor Yellow
    exit 1
  }
  exit 0
}

if ($Status) {
  if ($bad.Count -gt 0) { Write-Host "状态：不匹配（不是 1.0.7 170910，或已被其它工具改写）" -ForegroundColor Red }
  elseif ($patched -eq $blocks.Count) { Write-Host "状态：已安装" -ForegroundColor Green }
  elseif ($clean -eq $blocks.Count) { Write-Host "状态：未安装" -ForegroundColor Gray }
  else { Write-Host "状态：部分安装（异常）" -ForegroundColor Yellow }
  exit 0
}
Write-Host ("块状态：已打 {0} / 未打 {1} / 不匹配 {2}（共 {3}）" -f $patched, $clean, $bad.Count, $blocks.Count)
if ($bad.Count -gt 0) {
  Write-Host "字节校验失败，可能不是 1.0.7 build 170910，或文件已被其它工具修改。未做任何改动。" -ForegroundColor Red
  exit 1
}
if ($patched -eq $blocks.Count) { Write-Host "补丁已经装过，无需重复。" -ForegroundColor Yellow; exit 0 }

$bak = "$exe.disease-bak"
if (-not (Test-Path $bak)) { Copy-Item $exe $bak -Force; Write-Host "备份：$exeName.disease-bak" }

foreach ($b in $blocks) {
  $new = HexToBytes $b.new
  [Array]::Copy($new, 0, $bytes, [int]$b.off, $new.Length)
}
$tmp = "$exe.__tmp"
[IO.File]::WriteAllBytes($tmp, $bytes)
Move-Item $tmp $exe -Force
Write-Host "已安装疾病频率补丁。重启游戏后生效。" -ForegroundColor Green
