<#
.SYNOPSIS
  Install skills from doniyor117/skills on Windows (PowerShell 5.1 or 7+).

.DESCRIPTION
  Copies skill folders into a Claude skills directory.
  Run from a clone of the repo, or run it standalone and it downloads the repo first.

.PARAMETER Skill
  Names of skills to install. Default: all of them.

.PARAMETER Scope
  user      installs to  $HOME\.claude\skills        (every project, default)
  workspace installs to  .\.claude\skills            (current project only)

.PARAMETER Target
  Install into this folder instead. Overrides -Scope.

.PARAMETER List
  Show the available skills and exit.

.PARAMETER Force
  Overwrite a skill that is already installed.

.EXAMPLE
  .\install.ps1 -List
  .\install.ps1 no-ai-slop
  .\install.ps1 -Scope workspace -Force

.EXAMPLE
  # No clone needed:
  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/doniyor117/skills/main/install.ps1))) -Scope workspace
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Skill,
    [ValidateSet('user', 'workspace')]
    [string]$Scope = 'user',
    [string]$Target,
    [switch]$List,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$Repo = 'doniyor117/skills'
$Ref = 'main'

$tmp = $null
try {
    $src = $PSScriptRoot
    if (-not $src -or -not (Test-Path (Join-Path $src '.claude-plugin\marketplace.json'))) {
        # Not running from a clone (piped or scriptblock): download the repo.
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $tmp = Join-Path ([IO.Path]::GetTempPath()) ('skills-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tmp | Out-Null
        $zip = Join-Path $tmp 'skills.zip'
        Write-Host "Downloading $Repo@$Ref ..."
        Invoke-WebRequest -Uri "https://github.com/$Repo/archive/refs/heads/$Ref.zip" -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $tmp -Force
        $src = (Get-ChildItem -Path $tmp -Directory | Select-Object -First 1).FullName
    }

    $available = @(Get-ChildItem -Path $src -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } |
        Select-Object -ExpandProperty Name)

    if ($List) {
        Write-Host 'Available skills:'
        $available | ForEach-Object { Write-Host "  $_" }
        return
    }

    if (-not $Target) {
        if ($Scope -eq 'workspace') { $Target = Join-Path (Get-Location).Path '.claude\skills' }
        else { $Target = Join-Path $HOME '.claude\skills' }
    }

    $selected = if ($Skill -and $Skill.Count -gt 0) { $Skill } else { $available }
    foreach ($name in $selected) {
        if ($available -notcontains $name) {
            throw "Unknown skill '$name'. Available: $($available -join ', ')"
        }
    }

    New-Item -ItemType Directory -Path $Target -Force | Out-Null

    foreach ($name in $selected) {
        $dest = Join-Path $Target $name
        if (Test-Path $dest) {
            if (-not $Force) {
                Write-Host "skip   $name (already at $dest, use -Force to overwrite)"
                continue
            }
            Remove-Item -Path $dest -Recurse -Force
        }
        Copy-Item -Path (Join-Path $src $name) -Destination $dest -Recurse
        Write-Host "installed $name -> $dest"
    }
}
finally {
    if ($tmp -and (Test-Path $tmp)) { Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
