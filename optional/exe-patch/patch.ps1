param([string]$Action = "apply", [string]$GameDir = "")
$ErrorActionPreference = "Stop"
if (-not $GameDir) { $GameDir = Read-Host "Enter the Banished folder path (contains Application-steam-x64.exe)" }
$exe = Join-Path $GameDir "Application-steam-x64.exe"
if (-not (Test-Path $exe)) { Write-Host "ERROR: Application-steam-x64.exe not found"; Read-Host "Press Enter to exit"; exit 1 }
$backup = $exe + ".orig_backup"

# 两处 4 字节补丁：把引擎里写死的数值上限放宽
$patches = @(
  @{ Offset = 0x7C317; Name = "Resource limit"; Original = @(63,66,15,0); Patched = @(255,224,245,5) },
  @{ Offset = 0x894B1; Name = "Trade amount";   Original = @(15,39,0,0);  Patched = @(159,134,1,0) }
)

$b = [IO.File]::ReadAllBytes($exe)
if ($Action -eq "restore") {
  if (-not (Test-Path $backup)) { Write-Host "ERROR: backup not found"; Read-Host "Press Enter"; exit 1 }
  Copy-Item $backup $exe -Force
  Write-Host "Restored original executable from backup."
  Read-Host "Press Enter to exit"; exit 0
}

$pending = @()
foreach ($p in $patches) {
  $off = $p.Offset
  if ($b.Length -lt ($off + 4)) { Write-Host ("ERROR: file too small for " + $p.Name); continue }
  $cur = $b[$off..($off+3)]
  $isPatched = (($cur[0] -eq $p.Patched[0]) -and ($cur[1] -eq $p.Patched[1]) -and ($cur[2] -eq $p.Patched[2]) -and ($cur[3] -eq $p.Patched[3]))
  $isOriginal = (($cur[0] -eq $p.Original[0]) -and ($cur[1] -eq $p.Original[1]) -and ($cur[2] -eq $p.Original[2]) -and ($cur[3] -eq $p.Original[3]))
  if ($isPatched) { Write-Host ($p.Name + ": already patched, skipped.") }
  elseif (-not $isOriginal) { Write-Host ("ERROR: " + $p.Name + " has unexpected bytes at 0x" + $off.ToString("X") + ": " + ($cur -join " ") + " - not a 1.0.7 build, nothing changed."); Read-Host "Press Enter"; exit 1 }
  else { $pending += $p }
}

if ($pending.Count -eq 0) { Write-Host "Nothing to do."; Read-Host "Press Enter"; exit 0 }

if (-not (Test-Path $backup)) { Copy-Item $exe $backup; Write-Host ("Backup created: " + $backup) }
foreach ($p in $pending) {
  $off = $p.Offset
  for ($i = 0; $i -lt 4; $i++) { $b[$off + $i] = $p.Patched[$i] }
  Write-Host ($p.Name + ": patched at 0x" + $off.ToString("X"))
}
[IO.File]::WriteAllBytes($exe, $b)
Write-Host "Done. Resource limit is now 99999999, trade amount 99999."
Read-Host "Press Enter to exit"
