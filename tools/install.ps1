# Redline Suite 1.0.9 (zh-CN) installer script (Windows PowerShell 5.1+ / PowerShell 7+)
# Installs Release artifacts (plugins\Spool.asi, plugins\EngineToneMotion.asi, plugins\Spool.ini,
# scripts\Redline.luau, scripts\EngineTone.luau, scripts\Overrun.luau) into the target game folder.
# Preserves custom user values in plugins\Spool.ini unless -ForceIni is passed (or upgrades comments
# cleanly when values match defaults). Never deletes scripts\EngineToneAudio\, scripts\OverrunAudio\,
# or scripts\.data\Overrun.json.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File tools\install.ps1
#   powershell -ExecutionPolicy Bypass -File tools\install.ps1 -GameDir "F:\GTA_6\vodka-continued-win64" -ForceIni

[CmdletBinding()]
param(
    [string]$GameDir = "F:\GTA_6\vodka-continued-win64",
    [string]$BuildDir = "",
    [switch]$ForceIni
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

if (-not $BuildDir) {
    $BuildDir = Join-Path $RepoRoot "build"
}

if (-not (Test-Path -LiteralPath $GameDir)) {
    throw "Target game directory does not exist: $GameDir"
}

$TargetPlugins = Join-Path $GameDir "plugins"
$TargetScripts = Join-Path $GameDir "scripts"
New-Item -ItemType Directory -Force -Path $TargetPlugins | Out-Null
New-Item -ItemType Directory -Force -Path $TargetScripts | Out-Null

function Resolve-PluginBinary([string]$FileName) {
    $candidates = @(
        (Join-Path $BuildDir "plugins\$FileName"),
        (Join-Path $BuildDir "plugins\Release\$FileName"),
        (Join-Path $BuildDir "Release\$FileName"),
        (Join-Path $RepoRoot "plugins\$FileName")
    )
    foreach ($p in $candidates) {
        if (Test-Path -LiteralPath $p) {
            return (Resolve-Path -LiteralPath $p).Path
        }
    }
    throw "Built artifact $FileName not found. Build Release first via CMake (build\plugins\$FileName)."
}

function Parse-IniEntries([string]$Path) {
    $map = @{}
    $section = ""
    $rawBytes = [System.IO.File]::ReadAllBytes($Path)
    $offset = if ($rawBytes.Length -ge 3 -and $rawBytes[0] -eq 0xEF -and $rawBytes[1] -eq 0xBB -and $rawBytes[2] -eq 0xBF) { 3 } else { 0 }
    $text = [System.Text.Encoding]::UTF8.GetString($rawBytes, $offset, $rawBytes.Length - $offset)
    foreach ($rawLine in ($text -split "`r?`n")) {
        $line = $rawLine
        $semi = $line.IndexOf(';')
        if ($semi -ge 0) { $line = $line.Substring(0, $semi) }
        $compact = ($line.ToCharArray() | Where-Object { [int]$_ -gt 32 }) -join ''
        if ([string]::IsNullOrEmpty($compact)) { continue }
        if ($compact.StartsWith('[') -and $compact.EndsWith(']')) {
            $section = $compact.ToLowerInvariant()
            continue
        }
        $eq = $compact.IndexOf('=')
        if ($eq -le 0) { continue }
        $k = $compact.Substring(0, $eq).ToLowerInvariant()
        $v = $compact.Substring($eq + 1).ToLowerInvariant()
        $map["$section|$k"] = $v
    }
    return $map
}

function Maps-Match([hashtable]$A, [hashtable]$B) {
    if ($A.Count -ne $B.Count) { return $false }
    foreach ($key in $A.Keys) {
        if (-not $B.ContainsKey($key)) { return $false }
        $va = $A[$key]
        $vb = $B[$key]
        $da = 0.0
        $db = 0.0
        if ([double]::TryParse($va, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$da) -and
            [double]::TryParse($vb, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$db)) {
            if ([Math]::Abs($da - $db) -gt 1e-6) { return $false }
        } elseif ($va -ne $vb) {
            return $false
        }
    }
    return $true
}

# 1. Install native .asi plugins
foreach ($asiName in @("Spool.asi", "EngineToneMotion.asi")) {
    $srcAsi = Resolve-PluginBinary $asiName
    $dstAsi = Join-Path $TargetPlugins $asiName
    try {
        Copy-Item -LiteralPath $srcAsi -Destination $dstAsi -Force -ErrorAction Stop
        Write-Host "[Installed] plugins\$asiName ($((Get-Item -LiteralPath $dstAsi).Length) B)"
    } catch {
        throw "Failed to overwrite $dstAsi (close the game if it is currently running): $($_.Exception.Message)"
    }
}

# 2. Install or upgrade plugins\Spool.ini while preserving custom user settings
$SrcIni = Join-Path $RepoRoot "plugins\Spool.ini"
$DstIni = Join-Path $TargetPlugins "Spool.ini"
if (-not (Test-Path -LiteralPath $DstIni)) {
    Copy-Item -LiteralPath $SrcIni -Destination $DstIni -Force
    Write-Host "[Installed] plugins\Spool.ini (zh-CN commented defaults)"
} elseif ($ForceIni) {
    Copy-Item -LiteralPath $SrcIni -Destination $DstIni -Force
    Write-Host "[Overwritten] plugins\Spool.ini (-ForceIni)"
} else {
    $defaultMap = Parse-IniEntries $SrcIni
    $existingMap = Parse-IniEntries $DstIni
    if (Maps-Match $defaultMap $existingMap) {
        Copy-Item -LiteralPath $SrcIni -Destination $DstIni -Force
        Write-Host "[Updated] plugins\Spool.ini (values matched defaults; upgraded comments to zh-CN)"
    } else {
        Write-Host "[Preserved] plugins\Spool.ini (custom user values kept; pass -ForceIni to overwrite)"
    }
}

# 3. Install Luau scripts (never deletes EngineToneAudio, OverrunAudio, or .data\Overrun.json)
foreach ($scriptName in @("Redline.luau", "EngineTone.luau", "Overrun.luau")) {
    $srcScript = Join-Path $RepoRoot "scripts\$scriptName"
    if (-not (Test-Path -LiteralPath $srcScript)) {
        throw "Missing script file: $srcScript"
    }
    $dstScript = Join-Path $TargetScripts $scriptName
    Copy-Item -LiteralPath $srcScript -Destination $dstScript -Force
    Write-Host "[Installed] scripts\$scriptName ($((Get-Item -LiteralPath $dstScript).Length) B)"
}

# 4. Read-only audio bank sanity check (Redline 1.0.9 expects 5351 WAV + 13 BIN in EngineToneAudio, 2246 WAV in OverrunAudio)
$EngineAudioDir = Join-Path $TargetScripts "EngineToneAudio"
$OverrunAudioDir = Join-Path $TargetScripts "OverrunAudio"
$expectedEngineWav = 5351
$expectedEngineBin = 13
$expectedOverrunWav = 2246
$engineWavCount = if (Test-Path -LiteralPath $EngineAudioDir) { @(Get-ChildItem -LiteralPath $EngineAudioDir -Filter "*.wav" -File).Count } else { 0 }
$engineBinCount = if (Test-Path -LiteralPath $EngineAudioDir) { @(Get-ChildItem -LiteralPath $EngineAudioDir -Filter "*.bin" -File).Count } else { 0 }
$overrunWavCount = if (Test-Path -LiteralPath $OverrunAudioDir) { @(Get-ChildItem -LiteralPath $OverrunAudioDir -Filter "*.wav" -File).Count } else { 0 }

if ($engineWavCount -eq $expectedEngineWav -and $engineBinCount -eq $expectedEngineBin -and $overrunWavCount -eq $expectedOverrunWav) {
    Write-Host "[Verified] Audio banks intact (1.0.9): EngineToneAudio $engineWavCount/$expectedEngineWav WAV + $engineBinCount/$expectedEngineBin BIN, OverrunAudio $overrunWavCount/$expectedOverrunWav WAV"
} elseif ($engineWavCount -eq 5274 -and $engineBinCount -eq 0 -and $overrunWavCount -eq 510) {
    Write-Warning "Detected legacy Redline 1.0.7 audio banks (EngineToneAudio $engineWavCount/$expectedEngineWav WAV + $engineBinCount/$expectedEngineBin BIN, OverrunAudio $overrunWavCount/$expectedOverrunWav WAV). Plugins and scripts were deployed, but install Redline-1.0.9-FULL.zip audio libraries for the 1.0.8/1.0.9 reworked engines, Elegy R34, and expanded pops."
} else {
    Write-Warning "Audio banks incomplete for Redline 1.0.9 (EngineToneAudio $engineWavCount/$expectedEngineWav WAV + $engineBinCount/$expectedEngineBin BIN, OverrunAudio $overrunWavCount/$expectedOverrunWav WAV). Install Redline-1.0.9-FULL.zip audio libraries if sounds are missing."
}
