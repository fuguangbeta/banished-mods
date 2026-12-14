
<#
    Banished EXE Patcher  -  standalone, per-patch, reversible.
    All patches touch ONLY Application-steam-x64.exe.
    Every patch can be applied or restored on its own.
#>
param(
    [ValidateSet("menu","status","apply","restore","restoreall","verify")]
    [string]$Action = "menu",
    [string[]]$Patch = @(),
    [string]$GameDir = "",
    [switch]$WhatIf
)

$ErrorActionPreference = "Stop"
$ExeName  = "Application-steam-x64.exe"
$LogPath  = Join-Path $PSScriptRoot "patch-log.txt"

# ----------------------------------------------------------------------------
# Patch table.  Every entry: offset + original bytes + patched bytes.
# Original bytes are verified before anything is written (fail closed).
# ----------------------------------------------------------------------------
$Patches = @(
    [pscustomobject]@{
        Id       = "limit8digit"
        Title    = "Resource limit 999999 -> 99999999"
        TitleCn  = "资源上限 999999 → 99999999"
        Offset   = 0x7C317
        Original = @(0x3F,0x42,0x0F,0x00)
        Patched  = @(0xFF,0xE0,0xF5,0x05)
        Needs    = "limit8digit.pkm"
    },
    [pscustomobject]@{
        Id       = "trade99999"
        Title    = "Trade amount 9999 -> 99999"
        TitleCn  = "贸易站数量 9999 → 99999"
        Offset   = 0x894B1
        Original = @(0x0F,0x27,0x00,0x00)
        Patched  = @(0x9F,0x86,0x01,0x00)
        Needs    = "limit8digit.pkm"
    }
)

function Write-Log([string]$Text) {
    # Logging is auxiliary. A failed log write must never abort a patch:
    # it once threw before Save-Exe ran, so the patch silently never hit disk.
    try {
        $line = "[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Text
        Add-Content -Path $LogPath -Value $line -Encoding UTF8 -ErrorAction Stop
    } catch { }
}

function Get-GameDir {
    param([string]$Dir)
    if ($Dir) { return (Resolve-Path $Dir).Path }
    Write-Host ""
    Write-Host "Enter the folder that contains $ExeName"
    Write-Host "  e.g.  D:\Banished"
    $d = Read-Host "Path"
    if (-not $d) { return $null }
    return $d.Trim('"').Trim()
}

function Get-ExePath {
    param([string]$Dir)
    $p = Join-Path $Dir $ExeName
    if (-not (Test-Path -LiteralPath $p)) { return $null }
    return $p
}

function Test-ExeRunning {
    $names = @("Application-steam-x64","Application-x64-profile","Application-x32-profile","Banished")
    foreach ($n in $names) {
        if (Get-Process -Name $n -ErrorAction SilentlyContinue) { return $true }
    }
    return $false
}

function Get-PatchState {
    param([byte[]]$Bytes, $Def)
    $off = [int]$Def.Offset
    if ($Bytes.Length -lt ($off + 4)) { return "TOOSHORT" }
    $cur = @($Bytes[$off], $Bytes[$off+1], $Bytes[$off+2], $Bytes[$off+3])
    $isOrig = $true; $isPat = $true
    for ($i = 0; $i -lt 4; $i++) {
        if ($cur[$i] -ne $Def.Original[$i]) { $isOrig = $false }
        if ($cur[$i] -ne $Def.Patched[$i])  { $isPat  = $false }
    }
    if ($isOrig) { return "ORIGINAL" }
    if ($isPat)  { return "PATCHED" }
    return "UNKNOWN"
}

function Format-State([string]$s) {
    switch ($s) {
        "ORIGINAL" { return "not applied" }
        "PATCHED"  { return "applied" }
        "UNKNOWN"  { return "UNKNOWN BYTES (different build)" }
        default    { return $s }
    }
}

function Show-Status {
    param([string]$ExePath)
    $bytes = [IO.File]::ReadAllBytes($ExePath)
    Write-Host ""
    Write-Host ("Executable : " + $ExePath)
    Write-Host ("Size       : " + $bytes.Length + " bytes")
    Write-Host ""
    Write-Host ("  {0,-14} {1,-30} {2,-10} {3}" -f "ID", "Description", "Offset", "State")
    Write-Host ("  " + ("-" * 78))
    foreach ($d in $Patches) {
        $st = Get-PatchState -Bytes $bytes -Def $d
        Write-Host ("  {0,-14} {1,-30} 0x{2:X6}   {3}" -f $d.Id, $d.TitleCn, $d.Offset, (Format-State $st))
    }
    Write-Host ""
    return $bytes
}

function New-Backup {
    param([string]$ExePath)
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $dst = $ExePath + ".backup-" + $stamp
    $n = 1
    while (Test-Path -LiteralPath $dst) { $dst = $ExePath + ".backup-" + $stamp + "-" + $n; $n++ }
    Copy-Item -LiteralPath $ExePath -Destination $dst -Force
    Write-Host ("  backup  -> " + $dst)
    Write-Log ("backup " + $dst)
    return $dst
}

function Save-Exe {
    param([string]$ExePath, [byte[]]$Bytes)
    $tmp = $ExePath + ".tmp-patch"
    [IO.File]::WriteAllBytes($tmp, $Bytes)
    Move-Item -LiteralPath $tmp -Destination $ExePath -Force
}

function Invoke-Apply {
    param([string]$ExePath, [string[]]$Ids)
    if (Test-ExeRunning) {
        Write-Host "ERROR: Banished is running. Close it first." -ForegroundColor Red
        return $false
    }
    $bytes = [IO.File]::ReadAllBytes($ExePath)
    $todo = @()
    foreach ($d in $Patches) {
        if ($Ids.Count -gt 0 -and ($Ids -notcontains $d.Id)) { continue }
        $st = Get-PatchState -Bytes $bytes -Def $d
        if ($st -eq "PATCHED")  { Write-Host ("  " + $d.Id + " : already applied, skipped") ; continue }
        if ($st -ne "ORIGINAL") {
            Write-Host ("ERROR: " + $d.Id + " : unexpected bytes at 0x" + $d.Offset.ToString("X") + " - this is not a 1.0.7 build. Nothing was changed.") -ForegroundColor Red
            Write-Log ("ABORT " + $d.Id + " state=" + $st)
            return $false
        }
        $todo += $d
    }
    if ($todo.Count -eq 0) { Write-Host "  nothing to do."; return $true }
    if ($WhatIf) {
        foreach ($d in $todo) { Write-Host ("  [dry-run] would patch " + $d.Id + " at 0x" + $d.Offset.ToString("X")) }
        return $true
    }
    New-Backup -ExePath $ExePath | Out-Null
    foreach ($d in $todo) {
        $off = [int]$d.Offset
        for ($i = 0; $i -lt 4; $i++) { $bytes[$off + $i] = [byte]$d.Patched[$i] }
        Write-Host ("  patched : " + $d.Id + " @ 0x" + $off.ToString("X"))
        Write-Log ("apply " + $d.Id + " @ 0x" + $off.ToString("X"))
    }
    Save-Exe -ExePath $ExePath -Bytes $bytes
    Write-Host "  done." -ForegroundColor Green
    return $true
}

function Invoke-Restore {
    param([string]$ExePath, [string[]]$Ids)
    if (Test-ExeRunning) {
        Write-Host "ERROR: Banished is running. Close it first." -ForegroundColor Red
        return $false
    }
    $bytes = [IO.File]::ReadAllBytes($ExePath)
    $todo = @()
    foreach ($d in $Patches) {
        if ($Ids.Count -gt 0 -and ($Ids -notcontains $d.Id)) { continue }
        $st = Get-PatchState -Bytes $bytes -Def $d
        if ($st -eq "ORIGINAL") { Write-Host ("  " + $d.Id + " : already original, skipped"); continue }
        if ($st -ne "PATCHED") {
            Write-Host ("ERROR: " + $d.Id + " : unexpected bytes, refusing to touch.") -ForegroundColor Red
            return $false
        }
        $todo += $d
    }
    if ($todo.Count -eq 0) { Write-Host "  nothing to do."; return $true }
    if ($WhatIf) { foreach ($d in $todo) { Write-Host ("  [dry-run] would restore " + $d.Id) }; return $true }
    New-Backup -ExePath $ExePath | Out-Null
    foreach ($d in $todo) {
        $off = [int]$d.Offset
        for ($i = 0; $i -lt 4; $i++) { $bytes[$off + $i] = [byte]$d.Original[$i] }
        Write-Host ("  restored: " + $d.Id + " @ 0x" + $off.ToString("X"))
        Write-Log ("restore " + $d.Id)
    }
    Save-Exe -ExePath $ExePath -Bytes $bytes
    Write-Host "  done." -ForegroundColor Green
    return $true
}

function Show-Menu {
    param([string]$ExePath)
    while ($true) {
        $bytes = Show-Status -ExePath $ExePath
        Write-Host "  1  apply ALL patches"
        Write-Host "  2  apply ONE patch (choose)"
        Write-Host "  3  restore ONE patch (choose)"
        Write-Host "  4  restore ALL patches"
        Write-Host "  5  refresh status"
        Write-Host "  0  exit"
        $c = Read-Host "Choose"
        switch ($c) {
            "1" { Invoke-Apply -ExePath $ExePath -Ids @() | Out-Null }
            "2" {
                for ($i=0; $i -lt $Patches.Count; $i++) { Write-Host ("    " + ($i+1) + ") " + $Patches[$i].TitleCn) }
                $n = Read-Host "Number"
                $idx = 0
                if ([int]::TryParse($n, [ref]$idx) -and $idx -ge 1 -and $idx -le $Patches.Count) {
                    Invoke-Apply -ExePath $ExePath -Ids @($Patches[$idx-1].Id) | Out-Null
                } else { Write-Host "  invalid choice" }
            }
            "3" {
                for ($i=0; $i -lt $Patches.Count; $i++) { Write-Host ("    " + ($i+1) + ") " + $Patches[$i].TitleCn) }
                $n = Read-Host "Number"
                $idx = 0
                if ([int]::TryParse($n, [ref]$idx) -and $idx -ge 1 -and $idx -le $Patches.Count) {
                    Invoke-Restore -ExePath $ExePath -Ids @($Patches[$idx-1].Id) | Out-Null
                } else { Write-Host "  invalid choice" }
            }
            "4" { Invoke-Restore -ExePath $ExePath -Ids @() | Out-Null }
            "5" { }
            "0" { return }
            default { Write-Host "  invalid choice" }
        }
    }
}

# ----------------------------------------------------------------------------
# main
# ----------------------------------------------------------------------------
Write-Host ""
Write-Host "==================== Banished EXE Patcher ===================="
Write-Host "  only Application-steam-x64.exe is modified"
Write-Host "  every patch is independent and reversible"
Write-Host "=============================================================="

$dir = Get-GameDir -Dir $GameDir
if (-not $dir) { Write-Host "no path given."; return }
$exe = Get-ExePath -Dir $dir
if (-not $exe) {
    Write-Host ("ERROR: " + $ExeName + " not found in " + $dir) -ForegroundColor Red
    return
}

switch ($Action) {
    "status"     { Show-Status -ExePath $exe | Out-Null }
    "verify"     { Show-Status -ExePath $exe | Out-Null }
    "apply"      { Invoke-Apply   -ExePath $exe -Ids $Patch | Out-Null; Show-Status -ExePath $exe | Out-Null }
    "restore"    { Invoke-Restore -ExePath $exe -Ids $Patch | Out-Null; Show-Status -ExePath $exe | Out-Null }
    "restoreall" { Invoke-Restore -ExePath $exe -Ids @()    | Out-Null; Show-Status -ExePath $exe | Out-Null }
    default      { Show-Menu -ExePath $exe }
}
