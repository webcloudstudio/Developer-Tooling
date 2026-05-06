# newwin_setup.ps1
#
# One-time setup for the newwin tool. Does three things:
#   1. Adds 10 "IDE Scheme N" profiles to Windows Terminal settings.json.
#      Each scheme has fg/bg/tabColor (tabColor matches fg, so the tab
#      header strip is the same color as your text).
#   2. Generates newwin_default.bat, the launcher invoked by the desktop
#      shortcut. It opens the projects-root with the 3-pane IDE layout.
#   3. Creates "Eds Terminal.lnk" on the Desktop with the WT icon.
#
# Cleans up old per-project shortcuts and bat files left from earlier
# versions.
#
# Usage (from PowerShell):
#   $env:MYPROJECTS = "C:\Users\barlo\projects"   # if not already set
#   powershell -ExecutionPolicy Bypass -File newwin_setup.ps1
#
# From WSL bash:
#   powershell.exe -ExecutionPolicy Bypass -File C:\Users\barlo\projects\bin\newwin_setup.ps1 -MyProjects "$MYPROJECTS"

param(
    [string]$MyProjects
)

$ErrorActionPreference = 'Stop'

# Resolve $MYPROJECTS — accept Linux-style /mnt/c/... or Windows-style C:\...
if (-not $MyProjects) { $MyProjects = $env:MYPROJECTS }
if (-not $MyProjects) {
    Write-Error "MYPROJECTS not set. Pass -MyProjects <path> or set the environment variable."
    exit 1
}
if ($MyProjects -match '^/mnt/([a-zA-Z])/(.*)$') {
    $MyProjects = "{0}:\{1}" -f $matches[1].ToUpper(), ($matches[2] -replace '/', '\')
}
if (-not (Test-Path $MyProjects)) {
    Write-Error "MYPROJECTS path does not exist: $MyProjects"
    exit 1
}

$BinDir       = $PSScriptRoot
$JsonPath     = Join-Path $BinDir 'newwin.json'
$SettingsPath = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$WtExe        = "C:\Users\barlo\AppData\Local\Microsoft\WindowsApps\wt.exe"
$DesktopDir   = [Environment]::GetFolderPath('Desktop')

# WSL distro for the IDE profiles. Adjust if not Ubuntu.
$Distro = 'Ubuntu'

# Read newwin.json for appearance.
$cfg = Get-Content -Raw $JsonPath | ConvertFrom-Json
$fontSize = if ($cfg.appearance.fontSize) { [int]$cfg.appearance.fontSize } else { 11 }
$fontFace = if ($cfg.appearance.fontFace) { $cfg.appearance.fontFace } else { 'Cascadia Mono' }

# ------------------------------------------------------------------
# 10 color schemes (must match the SCHEME_NAMES list in `newwin`).
# tabColor = fg so the tab-strip matches your text.
# ------------------------------------------------------------------
$schemes = @(
    @{ idx=0; theme='Matrix';    fg='#00FF41'; bg='#0D0208' },
    @{ idx=1; theme='Amber';     fg='#FFBB00'; bg='#0D0800' },
    @{ idx=2; theme='Ocean';     fg='#00DFFF'; bg='#000D1A' },
    @{ idx=3; theme='Synthwave'; fg='#FF79C6'; bg='#1E0030' },
    @{ idx=4; theme='Doom';      fg='#FF4444'; bg='#0D0000' },
    @{ idx=5; theme='Iceberg';   fg='#E8F4FD'; bg='#001D3D' },
    @{ idx=6; theme='Solar';     fg='#FF6B35'; bg='#180800' },
    @{ idx=7; theme='Midnight';  fg='#D4AAFF'; bg='#0F0025' },
    @{ idx=8; theme='Blossom';   fg='#FFB7C5'; bg='#200015' },
    @{ idx=9; theme='Neon';      fg='#BAFF29'; bg='#0A1500' }
)
$schemeGuids = 0..9 | ForEach-Object { '{cafebabe-c0de-c0de-0000-00000000000' + $_ + '}' }

function Get-SchemeIndex([string]$basename) {
    $sum = 0
    foreach ($c in $basename.ToCharArray()) { $sum += [int][char]$c }
    return $sum % 10
}

# ------------------------------------------------------------------
# 1. Update settings.json — add/refresh the 10 IDE Scheme profiles.
# ------------------------------------------------------------------
$settings = Get-Content -Raw $SettingsPath | ConvertFrom-Json

if (-not $settings.profiles.defaults) {
    $settings.profiles | Add-Member -NotePropertyName 'defaults' -NotePropertyValue ([PSCustomObject]@{}) -Force
}
$settings.profiles.defaults | Add-Member -NotePropertyName 'suppressApplicationTitle' -NotePropertyValue $true -Force

# Drop the old "Ubuntu IDE" profile if it's still there.
$settings.profiles.list = @($settings.profiles.list | Where-Object {
    $_.guid -ne '{7e1a8c3b-4f2d-4e5a-9c0b-1d6e8f3a2b5c}'
})

foreach ($s in $schemes) {
    $guid     = $schemeGuids[$s.idx]
    $profName = "IDE Scheme $($s.idx) ($($s.theme))"
    $existing = $settings.profiles.list | Where-Object { $_.guid -eq $guid } | Select-Object -First 1
    if (-not $existing) {
        $existing = [PSCustomObject]@{ guid = $guid }
        $settings.profiles.list += $existing
    }
    $props = @{
        guid                     = $guid
        name                     = $profName
        commandline              = "wsl.exe -d $Distro"
        hidden                   = $false
        suppressApplicationTitle = $true
        foreground               = $s.fg
        background               = $s.bg
        cursorColor              = $s.fg
        tabColor                 = $s.fg
        fontSize                 = $fontSize
        fontFace                 = $fontFace
    }
    foreach ($k in $props.Keys) { $existing | Add-Member -NotePropertyName $k -NotePropertyValue $props[$k] -Force }
    Write-Host ("  [scheme {0}] {1,-10}  fg={2}  bg={3}" -f $s.idx, $s.theme, $s.fg, $s.bg)
}

$settings | ConvertTo-Json -Depth 32 | Set-Content -Path $SettingsPath -Encoding UTF8
Write-Host ""

# ------------------------------------------------------------------
# 2. Generate newwin_default.bat (the launcher run by the Desktop shortcut).
# ------------------------------------------------------------------
$basename = Split-Path $MyProjects -Leaf
$idx      = Get-SchemeIndex $basename
$scheme   = $schemes[$idx]
$profName = "IDE Scheme $idx ($($scheme.theme))"
$pArg     = "`"$profName`""
$dArg     = "`"$MyProjects`""

$wtCmd = "wt new-tab --profile $pArg --title `"$basename`" -d $dArg ; split-pane -V --profile $pArg -d $dArg ; move-focus left ; split-pane -H --profile $pArg -d $dArg"

$batPath = Join-Path $BinDir 'newwin_default.bat'
"@echo off`r`nREM Auto-generated by newwin_setup.ps1`r`n$wtCmd`r`n" |
    Set-Content -Path $batPath -Encoding ASCII -NoNewline

Write-Host "  [+] $batPath  (scheme $idx / $($scheme.theme))"

# ------------------------------------------------------------------
# 3. Create "Eds Terminal" Desktop shortcut.
# ------------------------------------------------------------------
$lnkPath = Join-Path $DesktopDir 'Eds Terminal.lnk'
$ws = New-Object -ComObject WScript.Shell
$s  = $ws.CreateShortcut($lnkPath)
$s.TargetPath       = $batPath
$s.WorkingDirectory = $BinDir
$s.WindowStyle      = 7   # minimized — cmd flashes briefly in taskbar
$s.IconLocation     = "$WtExe,0"
$s.Description      = "Open Ed's Terminal IDE on the projects root"
$s.Save()
Write-Host "  [+] $lnkPath"

# ------------------------------------------------------------------
# Cleanup leftovers from earlier versions.
# ------------------------------------------------------------------
$cleaned = 0
Get-ChildItem $DesktopDir -Filter "* IDE.lnk" -ErrorAction SilentlyContinue | ForEach-Object {
    Remove-Item $_.FullName -Force; $cleaned++; Write-Host "  [-] removed: $($_.Name)"
}
Get-ChildItem $BinDir -Filter "open_*.bat" -ErrorAction SilentlyContinue | ForEach-Object {
    Remove-Item $_.FullName -Force; $cleaned++; Write-Host "  [-] removed: $($_.Name)"
}

Write-Host ""
Write-Host "Done. Close and reopen Windows Terminal once for the new profiles to load."
