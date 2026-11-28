<#
.SYNOPSIS
    Install Windows applications via winget after a fresh OS install.

.DESCRIPTION
    - Apps are grouped by category below. Comment out (#) any line you don't want.
    - Apps already installed are skipped.
    - Failures are collected and shown in a summary at the end.

.PARAMETER DryRun
    Only print what would be installed, don't install anything.

.PARAMETER Category
    Install only the given categories (e.g. -Category Browsers,DevTools).

.EXAMPLE
    .\Install-Apps.ps1
    .\Install-Apps.ps1 -DryRun
    .\Install-Apps.ps1 -Category CLI,DevTools

.NOTES
    BEFORE RUNNING ON A FRESH MACHINE
    ---------------------------------
    1. Run Windows Update and reboot (winget ships with "App Installer",
       which may be outdated on a fresh install).

    2. Check winget works:
           winget --version
       If not found, update "App Installer" from the Microsoft Store, or run:
           Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe

    3. Open PowerShell as Administrator (avoids a UAC prompt per app).

    4. Allow running local scripts (default policy blocks .ps1 files):
           Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
       Or bypass for this run only:
           powershell -ExecutionPolicy Bypass -File .\Install-Apps.ps1

    5. If the script was copied from OneDrive / USB / download, unblock it:
           Unblock-File .\Install-Apps.ps1

    6. Preview first, then install:
           .\Install-Apps.ps1 -DryRun
           .\Install-Apps.ps1
#>

[CmdletBinding()]
param(
    [switch]$DryRun,
    [string[]]$Category
)

# ---------------------------------------------------------------------------
# App list: Category => winget package IDs
# Find more IDs with:  winget search <name>
# ---------------------------------------------------------------------------
$Apps = [ordered]@{

    Browsers = @(
        'Brave.Brave'
        'Google.Chrome'
        'Mozilla.Firefox'
        'Zen-Team.Zen-Browser'
    )

    Terminal = @(
        'Microsoft.PowerShell'
        'Microsoft.WindowsTerminal'
        'wez.wezterm'
        'JanDeDobbeleer.OhMyPosh'
    )

    # Small command-line utilities
    CLI = @(
        'Git.Git'
        'BurntSushi.ripgrep.GNU'
        'sharkdp.bat'
        'sharkdp.fd'
        'junegunn.fzf'
        'jqlang.jq'
        'jftuga.less'
        'JernejSimoncic.Wget'
        'GnuWin32.File'
        'GnuWin32.Which'
        'JesseDuffield.lazygit'
        'JesseDuffield.Lazydocker'
        'yt-dlp.yt-dlp'
        'yt-dlp.FFmpeg'
        '7zip.7zip'
    )

    Editors = @(
        'Neovim.Neovim'
        'ZedIndustries.Zed'
        'Notepad++.Notepad++'
        'JetBrains.IntelliJIDEA'
    )

    # Languages, runtimes and SDKs
    DevTools = @(
        # .NET 10 only
        'Microsoft.DotNet.SDK.10'
        'Microsoft.DotNet.HostingBundle.10'      # ASP.NET Core runtime for IIS

        # Java: JDK 25 only (alternatives: Microsoft.OpenJDK.25, Oracle.JDK.25)
        'EclipseAdoptium.Temurin.25.JDK'         # JAVA_HOME is set after install (see below)
        'Oracle.VisualVM'                        # JVM profiler / heap & thread viewer
        'DBeaver.DBeaver.Community'              # database GUI

        # Node.js LTS (includes npm)
        'OpenJS.NodeJS.LTS'

        # Go, Rust, Python
        'GoLang.Go'
        'Rustlang.Rustup'                        # needs VS Build Tools (C++) for MSVC linker
        'Python.Python.3.14'
        'Python.Launcher'                        # 'py' command

        # Other tools
        'DenoLand.Deno'
        'Erlang.ErlangOTP'
        'BrechtSanders.WinLibs.POSIX.UCRT'       # GCC/MinGW toolchain
        'Kitware.CMake'
        'Microsoft.WindowsSDK.10.0.26100'
        'Microsoft.VCRedist.2015+.x64'
        'Microsoft.VCRedist.2015+.x86'
    )

    # Cloud, containers, databases, API tools
    Cloud = @(
        'Microsoft.WSL'
        'Docker.DockerCLI'
        'Microsoft.AzureCLI'
        'Microsoft.Azd'
        'Microsoft.WebDeploy'
        'paolosalvatori.ServiceBusExplorer'
        'Postman.Postman'
        'SQLite.SQLite'
        'Microsoft.SQLServerManagementStudio.22'
        'Microsoft.msodbcsql.18'
        'Microsoft.SQLServer.OLEDBDriver.19'
    )

    # Window manager, status bar, hotkeys
    Desktop = @(
        'glzr-io.glazewm'
        'AutoHotkey.AutoHotkey'
    )

    Productivity = @(
        'Anthropic.Claude'
        'Bitwarden.Bitwarden'                    # password manager (desktop)
        'Bitwarden.CLI'                          # 'bw' command
        'Obsidian.Obsidian'
        'Xmind.Xmind'
        'ahrm.sioyek'                            # PDF reader
        'calibre.calibre'
        'Amazon.SendToKindle'
        'xiaoyifang.GoldenDict-ng'
        # Usually pre-installed / company-managed - uncomment if needed
        # 'Microsoft.Office'
        # 'Microsoft.Teams'
        # 'Microsoft.Outlook'
        # 'Microsoft.OneDrive'
    )

    Utilities = @(
        'ShareX.ShareX'
        'OBSProject.OBSStudio'
        'LocalSend.LocalSend'
        'WinDirStat.WinDirStat'
        'TeamViewer.TeamViewer.Host'
    )
}

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

# Check whether a package is already installed (exact ID match)
function Test-WingetPackage {
    param([string]$Id)
    winget list --id $Id --exact --accept-source-agreements 2>$null | Out-Null
    return $LASTEXITCODE -eq 0
}

# Install a single package silently
function Install-WingetPackage {
    param([string]$Id)
    winget install --id $Id --exact --silent `
        --accept-package-agreements --accept-source-agreements `
        --disable-interactivity
    return $LASTEXITCODE -eq 0
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

# Make sure winget is available
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Error 'winget not found. Install "App Installer" from the Microsoft Store first.'
    exit 1
}

# Refresh package sources once at the start
Write-Host 'Updating winget sources...' -ForegroundColor Cyan
winget source update | Out-Null

$installed = @()
$skipped   = @()
$failed    = @()

foreach ($cat in $Apps.Keys) {
    # Filter by -Category if provided
    if ($Category -and $cat -notin $Category) { continue }

    Write-Host "`n=== $cat ===" -ForegroundColor Magenta

    foreach ($id in $Apps[$cat]) {
        if (Test-WingetPackage $id) {
            Write-Host "  [skip] $id (already installed)" -ForegroundColor DarkGray
            $skipped += $id
            continue
        }

        if ($DryRun) {
            Write-Host "  [dry-run] would install $id" -ForegroundColor Yellow
            continue
        }

        Write-Host "  [install] $id" -ForegroundColor Cyan
        if (Install-WingetPackage $id) {
            $installed += $id
        } else {
            Write-Host "  [fail] $id (exit code $LASTEXITCODE)" -ForegroundColor Red
            $failed += $id
        }
    }
}

# ---------------------------------------------------------------------------
# Set JAVA_HOME (Temurin installer only adds java to PATH, not JAVA_HOME)
# Picks the newest JDK 25 folder found and sets it for the current user.
# ---------------------------------------------------------------------------
$jdkRoots = @(
    "$env:ProgramFiles\Eclipse Adoptium"
    "$env:ProgramFiles\Microsoft"
    "$env:ProgramFiles\Java"
)
$jdk = Get-ChildItem $jdkRoots -Directory -Filter 'jdk-25*' -ErrorAction SilentlyContinue |
       Sort-Object Name -Descending | Select-Object -First 1

if (-not $jdk) {
    Write-Host "`n[JAVA_HOME] No JDK 25 found, skipped." -ForegroundColor DarkGray
} elseif ($DryRun) {
    Write-Host "`n[dry-run] would set JAVA_HOME = $($jdk.FullName)" -ForegroundColor Yellow
} else {
    [Environment]::SetEnvironmentVariable('JAVA_HOME', $jdk.FullName, 'User')
    $env:JAVA_HOME = $jdk.FullName   # also apply to current session
    Write-Host "`n[JAVA_HOME] set to $($jdk.FullName)" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
Write-Host "`n=== Summary ===" -ForegroundColor Magenta
Write-Host "Installed: $($installed.Count)" -ForegroundColor Green
Write-Host "Skipped:   $($skipped.Count)"   -ForegroundColor DarkGray
Write-Host "Failed:    $($failed.Count)"    -ForegroundColor Red
if ($failed) {
    Write-Host 'Failed packages (retry manually with: winget install --id <ID> -e):' -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "  - $_" }
}

# Post-install reminders
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host '  - Restart the terminal (or reboot) so PATH changes take effect.'
Write-Host '  - Verify:   dotnet --version; java -version; node -v; npm -v; go version; python --version'
Write-Host '  - Rust:     rustup default stable; cargo --version'
Write-Host '  - WSL:      wsl --install -d archlinux   (then see scripts/archlinux/)'
