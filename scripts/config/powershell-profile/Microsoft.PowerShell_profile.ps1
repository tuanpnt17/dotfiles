. $env:USERPROFILE\.config\powershell\user_profile.ps1

#f45873b3-b655-43a6-b217-97c00aa0db58 PowerToys CommandNotFound module

Import-Module -Name Microsoft.WinGet.CommandNotFound
#f45873b3-b655-43a6-b217-97c00aa0db58

# $env:DOCKER_HOST = "tcp://$(wsl hostname -i | ForEach-Object { $_.Trim().Split(' ')[0] }):2375"
$env:DOCKER_HOST = "tcp://172.18.136.222:2375"
