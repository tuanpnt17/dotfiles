. $env:USERPROFILE\.config\powershell\user_profile.ps1

#f45873b3-b655-43a6-b217-97c00aa0db58 PowerToys CommandNotFound module

Import-Module -Name Microsoft.WinGet.CommandNotFound
#f45873b3-b655-43a6-b217-97c00aa0db58

# Docker engine runs inside WSL (archlinux) and listens on :2375.
# localhostForwarding=true in ~\.wslconfig exposes it on Windows localhost,
# so no per-machine WSL IP is needed.
$env:DOCKER_HOST = "tcp://localhost:2375"
