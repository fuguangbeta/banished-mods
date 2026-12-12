#requires -Version 5
<#
  模组开关（按"功能"显示，不暴露打包实现）
  - 输一个数字 = 反转那一项；多项用逗号；也认名字
  - 行走速度 / 疾病 / 御寒 是三个独立开关，八种组合
  - 实现方式：按组合挑一个 citizen_*.pkm，其余改名成 .pkm.off
  - 改动需要重启游戏才生效
#>
param(
  [string]$GameWinData,
  [string]$Toggle,
  [string]$Apply
)

if (-not $GameWinData) {
  $name = -join ([char]0x653E, [char]0x9010, [char]0x4E4B, [char]0x57CE)
  $GameWinData = "D:\" + $name + "\Banished-V1.0.7\WinData"
}
if (-not (Test-Path $GameWinData)) { Write-Host "找不到游戏目录: $GameWinData" -ForegroundColor Red; exit 1 }

$displayName = @{
  fishdockradius="渔场半径"; herbregrow="草药再生"; hospitalcapacity="医院容量";
  infinitemine="无限矿场"; limit8digit="资源上限 8 位"; pasture2x="牧场容量";
  schoolcapacity="学校容量"; storage10x="存储容量 ×10"; tombstonehalf="墓碑留存";
  tooldurability="工具寿命"; tunneloptimize="隧道重建"; weather="天气"; terratools="地形工具"
}

# 八种组合 -> 一个包（全关时不装任何包）
$G = @(); $G += ,@("citizen_all",            $true,  $true,  $true)
$G += ,@("citizen_speed_disease",  $true,  $true,  $false)
$G += ,@("citizen_speed_warmth",   $true,  $false, $true)
$G += ,@("citizen_speed",          $true,  $false, $false)
$G += ,@("citizen_disease_warmth", $false, $true,  $true)
$G += ,@("citizen_disease",        $false, $true,  $false)
$G += ,@("citizen_warmth",         $false, $false, $true)

function Get-State {
  param($dir)
  $items = @()
  Get-ChildItem $dir -File |
    Where-Object { ($_.Name -like "*.pkm" -or $_.Name -like "*.pkm.off") -and $_.Name -notlike "translation_*" } |
    ForEach-Object {
      $on = $_.Name -like "*.pkm"
      $base = if ($on) { [IO.Path]::GetFileNameWithoutExtension($_.Name) }
              else { [IO.Path]::GetFileNameWithoutExtension([IO.Path]::GetFileNameWithoutExtension($_.Name)) }
      $items += [pscustomobject]@{ Base = $base; Enabled = $on; Path = $_.FullName }
    }
  @($items | Sort-Object Base)
}
function Get-Map { param($items) $m = @{}; foreach ($i in $items) { $m[$i.Base] = $i }; $m }
function Is-On { param($m, [string]$b) if ($m.ContainsKey($b)) { return $m[$b].Enabled } return $false }
function Set-Pkg {
  param($m, [string]$b, [bool]$on)
  if (-not $m.ContainsKey($b)) { return }
  $it = $m[$b]
  if ($on -and -not $it.Enabled) { Move-Item $it.Path ($it.Path.Substring(0, $it.Path.Length - 4)) -Force }
  elseif (-not $on -and $it.Enabled) { Move-Item $it.Path ($it.Path + ".off") -Force }
}

# 当前三元组：看哪个 citizen_* 包在装
function Get-Combo {
  param($m)
  foreach ($e in $G) { if (Is-On $m $e[0]) { return @($e[1], $e[2], $e[3]) } }
  return @($false, $false, $false)
}
# 按三元组挑包
function Apply-Combo {
  param($m, $combo)
  $target = $null
  foreach ($e in $G) {
    if ($e[1] -eq $combo[0] -and $e[2] -eq $combo[1] -and $e[3] -eq $combo[2]) { $target = $e[0] }
  }
  foreach ($e in $G) { Set-Pkg $m $e[0] ($e[0] -eq $target) }
  if (-not $target) { Write-Host "  三个功能全部关闭" -ForegroundColor DarkGray }
}

function Get-Rows {
  param($m)
  $c = Get-Combo $m
  $rows = @()
  $rows += [pscustomobject]@{ Kind=0; Key="行走速度"; Enabled=[bool]$c[0] }
  $rows += [pscustomobject]@{ Kind=1; Key="疾病";     Enabled=[bool]$c[1] }
  $rows += [pscustomobject]@{ Kind=2; Key="御寒";     Enabled=[bool]$c[2] }
  foreach ($base in ($m.Keys | Sort-Object)) {
    if ($base -like "citizen_*") { continue }
    $nm = if ($displayName.ContainsKey($base)) { $displayName[$base] } else { $base }
    $rows += [pscustomobject]@{ Kind=3; Key=$nm; Base=$base; Enabled=(Is-On $m $base) }
  }
  $rows
}

function Toggle-Row {
  param($m, $row)
  if ($row.Kind -eq 3) {
    Set-Pkg $m $row.Base (-not $row.Enabled)
    Write-Host ("  {0} -> {1}" -f $row.Key, $(if (-not $row.Enabled) { "打开" } else { "关闭" })) -ForegroundColor Green
    return
  }
  $c = Get-Combo $m
  $c[$row.Kind] = -not $c[$row.Kind]
  Apply-Combo $m $c
  Write-Host ("  {0} -> {1}" -f $row.Key, $(if ($c[$row.Kind]) { "打开" } else { "关闭" })) -ForegroundColor Green
}

function Resolve-Row {
  param($rows, [string]$tok)
  $t = $tok.Trim(); $n = 0
  if ([int]::TryParse($t, [ref]$n)) {
    if ($n -ge 1 -and $n -le $rows.Count) { return $rows[$n - 1] }
    return $null
  }
  foreach ($r in $rows) { if ($r.Key -eq $t) { return $r } }
  foreach ($r in $rows) { if ($r.Key.ToLower() -eq $t.ToLower()) { return $r } }
  return $null
}

if ($Toggle) {
  $m = Get-Map (Get-State $GameWinData); $rows = Get-Rows $m
  foreach ($tok in ($Toggle -split ",")) {
    $row = Resolve-Row $rows $tok
    if (-not $row) { Write-Host ("无效：{0}（可输 1-{1} 的数字，或功能名）" -f $tok.Trim(), $rows.Count) -ForegroundColor Red; continue }
    Toggle-Row $m $row
    $m = Get-Map (Get-State $GameWinData); $rows = Get-Rows $m
  }
  exit 0
}

if ($Apply) {
  $m = Get-Map (Get-State $GameWinData)
  $want = @(); foreach ($tok in ($Apply -split ",")) { $want += $tok.Trim().ToLower() }
  foreach ($base in ($m.Keys | Sort-Object)) { Set-Pkg $m $base ($want -contains $base.ToLower()) }
  Write-Host "已应用（重启游戏后生效）。" -ForegroundColor Green
  exit 0
}

while ($true) {
  $m = Get-Map (Get-State $GameWinData); $rows = Get-Rows $m
  Clear-Host
  Write-Host ""
  Write-Host "  Banished 模组开关" -ForegroundColor Cyan
  Write-Host "  ==================================================" -ForegroundColor DarkGray
  Write-Host "  这个工具用来开关已经装进游戏的模组，不用手动删文件。" -ForegroundColor Gray
  Write-Host "  · [√] 表示已开启，[  ] 表示已关闭" -ForegroundColor Gray
  Write-Host "  · 输入编号后按回车，那一项就会打开或关闭" -ForegroundColor Gray
  Write-Host "  · 想一次改几项，用逗号隔开，例如：2,5" -ForegroundColor Gray
  Write-Host "  · 改完要重启游戏才生效（游戏开着也能改，进游戏前重启即可）" -ForegroundColor Gray
  Write-Host "  · 不删除任何文件，随时可以改回来" -ForegroundColor Gray
  Write-Host "  ==================================================" -ForegroundColor DarkGray
  Write-Host ""
  for ($i = 0; $i -lt $rows.Count; $i++) {
    $r = $rows[$i]
    $mark = if ($r.Enabled) { "[√]" } else { "[  ]" }
    $color = if ($r.Enabled) { "Green" } else { "DarkGray" }
    Write-Host ("  {0,3}) {1} {2}" -f ($i + 1), $mark, $r.Key) -ForegroundColor $color
  }
  Write-Host ""
  $line = Read-Host "  选择"
  if ($line -eq "q") { break }
  if ([string]::IsNullOrWhiteSpace($line)) { continue }
  foreach ($tok in ($line -split ",")) {
    $row = Resolve-Row $rows $tok
    if (-not $row) { Write-Host ("  无效：{0}（可输 1-{1} 的数字，或功能名）" -f $tok.Trim(), $rows.Count) -ForegroundColor Red; continue }
    Toggle-Row $m $row
    $m = Get-Map (Get-State $GameWinData); $rows = Get-Rows $m
  }
  Start-Sleep -Milliseconds 600
}
