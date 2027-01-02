<#
.SYNOPSIS
  Sync the AI agent configuration (rules, skills, sub-agents, MCP) from this repository into the home directory on Windows.

.DESCRIPTION
  Links the contents of .agents and skills into ~/.agents, ~/.claude, ~/.codex, ~/.copilot, and ~/.gemini/config.
  It checks that the tracked skills from skills-lock.json are present first.
  It merges scripts/claude-settings.json into ~/.claude/settings.json.
  It does not install packages and does not touch the shell, git, local, or cron packages.
  Directories become junctions and files become hard links, so no administrator rights are needed.
  Hard links break when git replaces a file, so run this script again after each pull.

.PARAMETER NoPull
  Do not pull the repository before the sync.
#>
param([switch]$NoPull)

$ErrorActionPreference = 'Stop'

$Repo = $PSScriptRoot
$Agents = Join-Path $Repo '.agents'
$HomeAgents = Join-Path $HOME '.agents'
$Manifest = Join-Path $HomeAgents '.dotfiles-sync'
$Stamp = Get-Date -Format 'yyyyMMddHHmmss'

$managed = @()
if (Test-Path $Manifest) { $managed = @(Get-Content $Manifest) }
$newManaged = New-Object System.Collections.Generic.List[string]

function Get-LinkTarget($path) {
  $item = Get-Item -Force $path
  if ($item.LinkType -in 'Junction', 'SymbolicLink') { return ([string]$item.Target).TrimEnd('\') }
  return $null
}

function Test-InRepo($path) {
  return $path -and $path.StartsWith($Repo, [StringComparison]::OrdinalIgnoreCase)
}

function Sync-File($src, $dst) {
  if (Test-Path -LiteralPath $dst) {
    $known = ($managed -contains $dst) -or
      ((Get-FileHash $dst).Hash -eq (Get-FileHash $src).Hash)
    if (-not $known) {
      Move-Item -LiteralPath $dst "$dst.bak-$Stamp"
      Write-Host "backup $dst -> $dst.bak-$Stamp"
    } else {
      Remove-Item -LiteralPath $dst -Force
    }
  }
  try { New-Item -ItemType HardLink -Path $dst -Target $src | Out-Null }
  catch { Copy-Item -LiteralPath $src $dst }
  $newManaged.Add($dst)
}

function Sync-Item($src, $dst) {
  if (-not (Test-Path -LiteralPath $src -PathType Container)) { return Sync-File $src $dst }

  if (-not (Test-Path -LiteralPath $dst)) {
    New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
    Write-Host "link $dst"
    return
  }

  $target = Get-LinkTarget $dst
  if ($target) {
    if ($target -ieq $src) { return }
    if (Test-InRepo $target) {
      (Get-Item -Force $dst).Delete()
      New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
      Write-Host "relink $dst"
    } else {
      Write-Warning "skip $dst (links to $target)"
    }
    return
  }

  if (Test-Path -LiteralPath $dst -PathType Leaf) {
    Write-Warning "skip $dst (is a file)"
    return
  }

  foreach ($child in Get-ChildItem -Force $src) {
    Sync-Item $child.FullName (Join-Path $dst $child.Name)
  }
}

# Remove junctions into the repository whose target no longer exists.
function Remove-StaleLinks($dir) {
  foreach ($item in Get-ChildItem -Force $dir) {
    $target = Get-LinkTarget $item.FullName
    if ((Test-InRepo $target) -and -not (Test-Path -LiteralPath $target)) {
      $item.Delete()
      Write-Host "remove stale $($item.FullName)"
    }
  }
}

function Sync-Skills($dst) {
  New-Item -ItemType Directory -Force $dst | Out-Null
  foreach ($skill in $skills) {
    $path = Join-Path $dst $skill.Name
    # A real skill directory belongs to another installer, such as the global skills CLI.
    if ((Test-Path -LiteralPath $path) -and -not (Get-LinkTarget $path)) {
      Write-Warning "skip $path (not managed by dotfiles)"
      continue
    }
    Sync-Item $skill.FullName $path
  }
  Remove-StaleLinks $dst
}

if (-not $NoPull) {
  if (git -C $Repo status --porcelain --untracked-files=no) {
    Write-Warning 'the working tree has local changes; skip the pull'
  } else {
    $head = git -C $Repo rev-parse HEAD
    git -C $Repo pull --ff-only
    if ($LASTEXITCODE -ne 0) { throw 'git pull --ff-only failed' }
    if ((git -C $Repo rev-parse HEAD) -ne $head) {
      & $PSCommandPath -NoPull
      return
    }
  }
}

function Merge-Json($target, $source) {
  foreach ($property in $source.PSObject.Properties) {
    $current = $target.PSObject.Properties[$property.Name]
    $object = [System.Management.Automation.PSCustomObject]
    if ($current -and $current.Value -is $object -and $property.Value -is $object) {
      Merge-Json $current.Value $property.Value
    } else {
      $target | Add-Member -NotePropertyName $property.Name -NotePropertyValue $property.Value -Force
    }
  }
}

function Sync-ClaudeSettings($path) {
  $settings = $null
  if (Test-Path -LiteralPath $path) { $settings = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json }
  if (-not $settings) { $settings = New-Object System.Management.Automation.PSObject }
  Merge-Json $settings (Get-Content (Join-Path $Repo 'scripts\claude-settings.json') -Raw -Encoding UTF8 | ConvertFrom-Json)
  [IO.File]::WriteAllText($path, ($settings | ConvertTo-Json -Depth 100) + "`n")
  Write-Host "updated $path"
}

function Test-LockedSkills {
  $lock = Get-Content (Join-Path $Repo 'skills-lock.json') -Raw | ConvertFrom-Json
  foreach ($name in $lock.skills.PSObject.Properties.Name) {
    if (-not (Test-Path (Join-Path $Repo "skills\$name\SKILL.md"))) {
      throw "lock-managed skill '$name' is not tracked in skills/"
    }
  }
}

Test-LockedSkills

# Git may check out symbolic links as plain files on Windows.
$skills = @(Get-ChildItem -Directory (Join-Path $Repo 'skills'))

$claude = Join-Path $HOME '.claude'
$codex = Join-Path $HOME '.codex'
$copilot = Join-Path $HOME '.copilot'
$geminiConfig = Join-Path $HOME '.gemini\config'
New-Item -ItemType Directory -Force $HomeAgents, $claude, $codex, $copilot, $geminiConfig | Out-Null

foreach ($entry in Get-ChildItem -Force $Agents) {
  if ($entry.Name -eq 'skills') { continue }
  Sync-Item $entry.FullName (Join-Path $HomeAgents $entry.Name)
}
Sync-Skills (Join-Path $HomeAgents 'skills')

Sync-Item (Join-Path $Agents 'rules') (Join-Path $claude 'rules')
Sync-Item (Join-Path $Agents 'agents') (Join-Path $claude 'agents')
Sync-Item (Join-Path $Agents 'AGENTS.md') (Join-Path $claude 'CLAUDE.md')
Sync-Skills (Join-Path $claude 'skills')
Sync-ClaudeSettings (Join-Path $claude 'settings.json')

Sync-Item (Join-Path $Agents 'agents') (Join-Path $codex 'agents')
Sync-Item (Join-Path $Agents 'AGENTS.md') (Join-Path $codex 'AGENTS.md')

Sync-Item (Join-Path $Agents 'AGENTS.md') (Join-Path $copilot 'copilot-instructions.md')

Sync-Item (Join-Path $Agents 'rules') (Join-Path $geminiConfig 'rules')
Sync-Item (Join-Path $Agents 'AGENTS.md') (Join-Path $geminiConfig 'AGENTS.md')
Sync-Skills (Join-Path $geminiConfig 'skills')

Set-Content -Path $Manifest -Value $newManaged -Encoding utf8
Write-Host 'Agent sync complete.'
