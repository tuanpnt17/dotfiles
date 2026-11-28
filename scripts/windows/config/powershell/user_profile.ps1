# Imports
Import-Module posh-git
Import-Module Terminal-Icons

# Load
$omp_config = Join-Path $PSScriptRoot ".\catppuccin_mocha.omp.json"
oh-my-posh init pwsh --config $omp_config | Invoke-Expression

# PSReadLine
Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineOption -BellStyle None
Set-PSReadLineKeyHandler -Chord 'Ctrl+d' -Function DeleteChar
Set-PSReadLineOption -PredictionSource History

# Fzf
Import-Module PSFzf
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+f' -PSReadlineChordReverseHistory 'Ctrl+r'

# Alias
Set-Alias v nvim
Set-Alias ll ls
Set-Alias g git
Set-Alias grep findstr
Set-Alias y yazi
Set-Alias lg lazygit
Set-Alias lzd lazydocker

function or {
    Set-Location ~/source/repos
}

function .. {
    Set-Location ..
}

function ... {
    Set-Location ../..
}

function .... {
    Set-Location ../../..
}

function ops {
  nvim ~/.config/powershell/user_profile.ps1
}
