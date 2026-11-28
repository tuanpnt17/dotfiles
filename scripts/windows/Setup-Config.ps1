<#
.SYNOPSIS
    Restore Windows app config (PowerShell 7, Windows Terminal, GlazeWM, tacky-borders) on a new machine.

.DESCRIPTION
    Config files are kept in the .\config folder next to this script:
        config\powershell\              -> ~\.config\powershell\   (user_profile.ps1, oh-my-posh theme)
        config\powershell-profile\      -> folder of $PROFILE      (profile + powershell.config.json)
        config\windows-terminal\        -> Windows Terminal LocalState\settings.json
        config\glazewm\                 -> ~\.glzr\glazewm\        (config.yaml)
        config\tacky-borders\           -> ~\.config\tacky-borders\ (config.yaml)
        config\wsl\                     -> ~\.wslconfig            (WSL2 VM settings)

    tacky-borders is not on winget: the latest release is downloaded from GitHub into
    .\tools (git-ignored). GlazeWM starts it from %USERPROFILE%\dotfiles\scripts\windows\tools,
    so clone the repo to ~\dotfiles.

    To add a tool: put its file under .\config and add one line to $Mappings.

    Default mode : restore .\config onto this machine + install modules and font.
    -Backup      : copy the current machine's config INTO .\config (then commit to git).

.PARAMETER Backup
    Collect current config into .\config instead of restoring.

.PARAMETER Force
    Overwrite existing files on restore (a .bak copy is kept) and re-download tacky-borders.

.EXAMPLE
    # Old machine: refresh .\config after changing your setup, then commit
    pwsh .\Setup-Config.ps1 -Backup

    # New machine: clone dotfiles to ~\dotfiles, run Install-Apps.ps1, then:
    pwsh ~\dotfiles\scripts\windows\Setup-Config.ps1

.NOTES
    - Must be run in PowerShell 7 (pwsh), not Windows PowerShell 5.1.
    - Lives in the dotfiles repo (~\dotfiles\scripts\windows). Not a stow package, so `make` ignores it.
    - The WSL side (Arch) is set up separately: see ..\archlinux\.
#>

[CmdletBinding()]
param(
    [switch]$Backup,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------

# Modules from PowerShell Gallery
$Modules = @(
    'PSReadLine'
    'posh-git'
    'Terminal-Icons'
    'PSFzf'                              # needs fzf (installed by Install-Apps.ps1)
    'z'
    'Microsoft.WinGet.Client'
    'Microsoft.WinGet.CommandNotFound'   # suggests winget package for unknown commands
)

# Nerd Font for oh-my-posh / Terminal-Icons (installs CaskaydiaCove + CaskaydiaMono)
$NerdFont = 'CascadiaCode'

# tacky-borders (window borders, not on winget): GitHub repo + install path used by GlazeWM
$TackyRepo    = 'luke-you/tacky-borders'
$TackyExe     = Join-Path $PSScriptRoot 'tools\tacky-borders.exe'

# Paths
$DotfilesDir  = Join-Path $PSScriptRoot 'config'
$ConfigDir    = Join-Path $env:USERPROFILE '.config\powershell'
$ProfileDir   = Split-Path $PROFILE.CurrentUserCurrentHost
$WtSettings   = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'

# Mapping: dotfiles source <-> machine target
$Mappings = @(
    @{ Src = 'powershell\user_profile.ps1';                         Dst = Join-Path $ConfigDir 'user_profile.ps1' }
    @{ Src = 'powershell\catppuccin_mocha.omp.json';                Dst = Join-Path $ConfigDir 'catppuccin_mocha.omp.json' }
    @{ Src = 'powershell-profile\Microsoft.PowerShell_profile.ps1'; Dst = $PROFILE.CurrentUserCurrentHost }
    @{ Src = 'powershell-profile\powershell.config.json';           Dst = Join-Path $ProfileDir 'powershell.config.json' }
    @{ Src = 'windows-terminal\settings.json';                      Dst = $WtSettings }
    @{ Src = 'glazewm\config.yaml';                                 Dst = Join-Path $env:USERPROFILE '.glzr\glazewm\config.yaml' }
    @{ Src = 'tacky-borders\config.yaml';                           Dst = Join-Path $env:USERPROFILE '.config\tacky-borders\config.yaml' }
    @{ Src = 'wsl\.wslconfig';                                      Dst = Join-Path $env:USERPROFILE '.wslconfig' }
)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

function Write-Step($msg) { Write-Host "`n=== $msg ===" -ForegroundColor Magenta }

# Copy a file, creating the target folder; keep a .bak if overwriting
function Copy-ConfigFile {
    param([string]$From, [string]$To, [switch]$Overwrite)

    if (-not (Test-Path $From)) {
        Write-Host "  [missing] $From" -ForegroundColor DarkGray
        return
    }
    if ((Test-Path $To) -and -not $Overwrite) {
        Write-Host "  [skip] $To (exists, use -Force to overwrite)" -ForegroundColor DarkGray
        return
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $To) | Out-Null
    # Keep a .bak on restore only (in backup mode git already keeps history)
    if ((Test-Path $To) -and -not $Backup) { Copy-Item $To "$To.bak" -Force }
    Copy-Item $From $To -Force
    Write-Host "  [copy] $To" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# Backup mode: machine -> dotfiles
# ---------------------------------------------------------------------------
if ($Backup) {
    Write-Step 'Backup config into .\config'
    foreach ($m in $Mappings) {
        Copy-ConfigFile -From $m.Dst -To (Join-Path $DotfilesDir $m.Src) -Overwrite
    }
    Write-Host "`nDone. Review and commit:  git -C '$PSScriptRoot' status" -ForegroundColor Cyan
    return
}

# ---------------------------------------------------------------------------
# Restore mode: dotfiles -> machine
# ---------------------------------------------------------------------------

# 0. Pre-checks
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-Error 'Run this script with PowerShell 7: pwsh .\Setup-Config.ps1'
    exit 1
}
foreach ($cmd in 'oh-my-posh', 'fzf', 'git') {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        Write-Warning "'$cmd' not found. Run Install-Apps.ps1 first, then restart the terminal."
    }
}

# 1. Modules
Write-Step 'PowerShell modules'
Set-PSResourceRepository -Name PSGallery -Trusted   # avoid "untrusted repository" prompts
foreach ($name in $Modules) {
    if (Get-InstalledPSResource -Name $name -ErrorAction SilentlyContinue) {
        Write-Host "  [skip] $name (already installed)" -ForegroundColor DarkGray
        continue
    }
    Write-Host "  [install] $name" -ForegroundColor Cyan
    try   { Install-PSResource -Name $name -Scope CurrentUser -TrustRepository -Quiet }
    catch { Write-Host "  [fail] $name : $_" -ForegroundColor Red }
}

# 2. Nerd Font (needed for prompt icons)
Write-Step "Nerd Font ($NerdFont)"
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh font install $NerdFont
} else {
    Write-Host '  [skip] oh-my-posh not found' -ForegroundColor DarkGray
}

# 3. tacky-borders: download latest release zip, verify SHA256, extract the exe
Write-Step 'tacky-borders'
if ((Test-Path $TackyExe) -and -not $Force) {
    Write-Host "  [skip] $TackyExe (exists, use -Force to update)" -ForegroundColor DarkGray
} elseif (Get-Process tacky-borders -ErrorAction SilentlyContinue) {
    Write-Host '  [skip] tacky-borders is running, close it first' -ForegroundColor Yellow
} else {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) "tacky-borders-$PID"
    try {
        New-Item -ItemType Directory -Force $tmp | Out-Null
        $release = Invoke-RestMethod "https://api.github.com/repos/$TackyRepo/releases/latest"
        $zip     = $release.assets | Where-Object name -like 'tacky-borders-*.zip' | Select-Object -First 1
        $sums    = $release.assets | Where-Object name -eq 'sha256sums.txt'
        Write-Host "  [download] $($zip.name)" -ForegroundColor Cyan

        Invoke-WebRequest $zip.browser_download_url -OutFile "$tmp\$($zip.name)"
        Invoke-WebRequest $sums.browser_download_url -OutFile "$tmp\sha256sums.txt"

        # Verify checksum against the release's sha256sums.txt
        $expected = (Select-String -Path "$tmp\sha256sums.txt" -Pattern ([regex]::Escape($zip.name)) |
                     Select-Object -First 1).Line.Split(' ')[0]
        $actual   = (Get-FileHash "$tmp\$($zip.name)" -Algorithm SHA256).Hash
        if (-not $expected -or $actual -ne $expected) { throw "SHA256 mismatch for $($zip.name)" }

        Expand-Archive "$tmp\$($zip.name)" -DestinationPath $tmp -Force
        New-Item -ItemType Directory -Force (Split-Path $TackyExe) | Out-Null
        Copy-Item "$tmp\tacky-borders.exe" $TackyExe -Force
        Write-Host "  [ok] $($release.tag_name) -> $TackyExe" -ForegroundColor Green
    }
    catch { Write-Host "  [fail] tacky-borders: $_" -ForegroundColor Red }
    finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# 4. Config files
Write-Step 'Config files'
foreach ($m in $Mappings) {
    Copy-ConfigFile -From (Join-Path $DotfilesDir $m.Src) -To $m.Dst -Overwrite:$Force
}

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host '  - Restart Windows Terminal to load the new profile and font.'
Write-Host '  - Restart GlazeWM (quit + start again; startup_commands do not run on alt+shift+r reload) so it launches tacky-borders.'
Write-Host '  - If $PROFILE was skipped (e.g. synced by OneDrive), check it dot-sources ~\.config\powershell\user_profile.ps1'
Write-Host '  - If .wslconfig changed: wsl --shutdown, then reopen WSL to apply it.'
Write-Host '  - Set up the Arch WSL side: see ~\dotfiles\scripts\archlinux\README.md'
