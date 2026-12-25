param(
    [string]$TargetPath = (Get-Location).Path,
    [string]$Stacks = "",
    [string]$Tools = "all"
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoDir = Split-Path -Parent $ScriptDir

if (-not (Test-Path -Path $TargetPath -PathType Container)) {
    throw "Target path does not exist: $TargetPath"
}

if ([string]::IsNullOrWhiteSpace($Tools) -or $Tools -eq "all") {
    $Tools = "codex,claude,gemini"
}

$selectedTools = @($Tools.Split(",") | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($tool in $selectedTools) {
    if ($tool -notin @("codex", "claude", "gemini")) {
        throw "Unknown tool: $tool. Use codex, claude, gemini, or all."
    }
}

function Normalize-Stacks {
    param([string]$Raw)

    if ([string]::IsNullOrWhiteSpace($Raw) -or $Raw -eq "none") {
        return @()
    }

    return $Raw.Split(",") |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ } |
        Select-Object -Unique
}

function Detect-Stacks {
    param([string]$Path)

    $detected = New-Object System.Collections.Generic.List[string]

    if (Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -in @("Directory.Build.props", "Directory.Build.targets") -or $_.Extension -in @(".sln", ".csproj") } |
        Select-Object -First 1) {
        $detected.Add("dotnet")
    }

    $packageJson = Join-Path $Path "package.json"
    if (Test-Path $packageJson) {
        $packageText = Get-Content -Path $packageJson -Raw
        if ($packageText -match '"(react|next)"') {
            $detected.Add("react")
        }
        if ($packageText -match '"@nestjs/') {
            $detected.Add("nestjs")
        }
    }

    if ((Test-Path (Join-Path $Path "nest-cli.json")) -and -not ($detected -contains "nestjs")) {
        $detected.Add("nestjs")
    }

    if (-not ($detected -contains "react")) {
        $reactConfig = Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -in @("next.config.js", "next.config.mjs", "next.config.ts", "vite.config.ts", "vite.config.js") } |
            Select-Object -First 1
        if ($reactConfig) {
            $detected.Add("react")
        }
    }

    return $detected | Select-Object -Unique
}

if ([string]::IsNullOrWhiteSpace($Stacks)) {
    $detectedStacks = Detect-Stacks -Path $TargetPath
    $defaultDisplay = if ($detectedStacks.Count -gt 0) { $detectedStacks -join "," } else { "none" }

    if ($Host.Name -ne "ServerRemoteHost") {
        $response = Read-Host "Detected stack packs [$defaultDisplay]. Press Enter to accept, type comma-separated packs, or 'none'"
        if ([string]::IsNullOrWhiteSpace($response)) {
            $selectedStacks = $detectedStacks
        }
        else {
            $selectedStacks = Normalize-Stacks -Raw $response
        }
    }
    else {
        $selectedStacks = $detectedStacks
    }
}
else {
    $selectedStacks = Normalize-Stacks -Raw $Stacks
}

$selectedStacks = @($selectedStacks | Where-Object { $_ })

$baseSkills = @(
    "base-lead",
    "base-codebase-understanding",
    "base-debugger",
    "base-frontend-builder",
    "base-backend-builder",
    "base-tester",
    "base-code-reviewer",
    "base-security-auditor"
)
$knownStacks = @("dotnet", "react", "nestjs")

function Install-Skills {
    param([string]$SkillDir)

    $destination = Join-Path $TargetPath $SkillDir
    New-Item -ItemType Directory -Force -Path $destination | Out-Null

    foreach ($skill in $baseSkills) {
        Copy-Item -Path (Join-Path $RepoDir "skills/$skill") -Destination $destination -Recurse -Force
    }

    foreach ($stack in $selectedStacks) {
        if ($stack -in $knownStacks) {
            Copy-Item -Path (Join-Path $RepoDir "skills/stack-$stack") -Destination $destination -Recurse -Force
        }
        else {
            Write-Warning "Ignoring unknown stack pack: $stack"
        }
    }

    # Stack packs from earlier runs are reported, not deleted, because they may have local edits.
    foreach ($stack in $knownStacks) {
        if (($selectedStacks -notcontains $stack) -and (Test-Path -Path (Join-Path $destination "stack-$stack"))) {
            Write-Host "Stack pack from an earlier install was not selected and is still present: $SkillDir/stack-$stack"
        }
    }
}

# Installs subagent files without overwriting a project's own agent of the same name.
function Install-Agents {
    param([string]$Tool, [string]$AgentDir)

    $destination = Join-Path $TargetPath $AgentDir
    New-Item -ItemType Directory -Force -Path $destination | Out-Null

    foreach ($source in Get-ChildItem -Path (Join-Path $RepoDir "adapters/$Tool/agents") -Filter "*.md") {
        $target = Join-Path $destination $source.Name
        if ((Test-Path -Path $target) -and -not (Select-String -Path $target -SimpleMatch ".agents/prompts/$($source.Name)" -Quiet)) {
            Write-Host "Kept your existing $AgentDir/$($source.Name). The Personal Agent Base version was not installed."
        }
        else {
            Copy-Item -Path $source.FullName -Destination $target -Force
        }
    }
}

# Installs a small instruction file that imports AGENTS.md.
function Install-Instructions {
    param([string]$Tool, [string]$File)

    $source = Join-Path $RepoDir "adapters/$Tool/$File"
    $target = Join-Path $TargetPath $File

    if (-not (Test-Path -Path $target)) {
        Copy-Item -Path $source -Destination $target
        Write-Host "Wrote $File."
        return
    }

    $linksToAgents = (Get-Item -Path $target).Target -match "AGENTS\.md$"
    if (-not $linksToAgents -and -not (Select-String -Path $target -Pattern "@(\./)?AGENTS\.md" -Quiet)) {
        Write-Host "Existing $File found and left unchanged. Add this line to it: $((Get-Content -Path $source -Raw).Trim())"
    }
}

# Installs the verify gate for one tool without overwriting existing hooks or settings.
function Install-Hooks {
    param([string]$Tool, [string]$Config)

    $hookDir = Join-Path $TargetPath ".agents/hooks"
    $configSource = Join-Path $RepoDir "adapters/$Tool/$(Split-Path -Leaf $Config)"
    $configTarget = Join-Path $TargetPath $Config
    New-Item -ItemType Directory -Force -Path $hookDir | Out-Null
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $configTarget) | Out-Null

    foreach ($source in @((Join-Path $RepoDir "hooks/verify-gate.sh"), (Join-Path $RepoDir "adapters/$Tool/hooks/$Tool.sh"))) {
        $name = Split-Path -Leaf $source
        $target = Join-Path $hookDir $name
        if (-not (Test-Path -Path $target)) {
            Copy-Item -Path $source -Destination $target
        }
        elseif ((Get-FileHash -Path $source).Hash -ne (Get-FileHash -Path $target).Hash) {
            Write-Host "Kept your existing .agents/hooks/$name, which differs from this version. To update it, merge changes from: $source"
        }
    }

    if (-not (Test-Path -Path $configTarget)) {
        Copy-Item -Path $configSource -Destination $configTarget
        Write-Host "Wrote $Config."
    }
    elseif (-not (Select-String -Path $configTarget -SimpleMatch ".agents/hooks/$Tool.sh" -Quiet)) {
        Write-Host "Existing $Config found and left unchanged. Merge this into it to turn on the verify gate:"
        Get-Content -Path $configSource | ForEach-Object { Write-Host "  $_" }
    }
}

# Prompts and checklists are shared by every tool.
$promptDir = Join-Path $TargetPath ".agents/prompts"
$checklistDir = Join-Path $TargetPath ".agents/checklists"
New-Item -ItemType Directory -Force -Path $promptDir | Out-Null
New-Item -ItemType Directory -Force -Path $checklistDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir "agents/*.md") -Destination $promptDir -Force
Copy-Item -Path (Join-Path $RepoDir "checklists/*.md") -Destination $checklistDir -Force

$targetAgents = Join-Path $TargetPath "AGENTS.md"
$templateAgents = Join-Path $RepoDir "templates/AGENTS.md"

if (-not (Test-Path -Path $targetAgents)) {
    Copy-Item -Path $templateAgents -Destination $targetAgents
    Write-Host "Wrote AGENTS.md."
}
elseif ((Get-FileHash -Path $targetAgents).Hash -ne (Get-FileHash -Path $templateAgents).Hash) {
    Copy-Item -Path $templateAgents -Destination (Join-Path $TargetPath "AGENTS.personal-agent-base.md") -Force
    Write-Host "Existing AGENTS.md found. Wrote AGENTS.personal-agent-base.md instead."
    Write-Host "Merge it into AGENTS.md so requests go to the Lead agent."
}

# Codex, Gemini CLI, and Antigravity all read .agents/skills. Claude Code reads .claude/skills.
if (($selectedTools -contains "codex") -or ($selectedTools -contains "gemini")) {
    Install-Skills -SkillDir ".agents/skills"
}

if ($selectedTools -contains "codex") {
    Install-Hooks -Tool "codex" -Config ".codex/hooks.json"
}

if ($selectedTools -contains "claude") {
    Install-Skills -SkillDir ".claude/skills"
    Install-Agents -Tool "claude" -AgentDir ".claude/agents"
    Install-Instructions -Tool "claude" -File "CLAUDE.md"
    Install-Hooks -Tool "claude" -Config ".claude/settings.json"
}

# Antigravity is the current Google client for many accounts, so "gemini" covers both.
if ($selectedTools -contains "gemini") {
    Install-Agents -Tool "gemini" -AgentDir ".gemini/agents"
    Install-Agents -Tool "antigravity" -AgentDir ".agents/agents"
    Install-Instructions -Tool "gemini" -File "GEMINI.md"
    Install-Hooks -Tool "gemini" -Config ".gemini/settings.json"
    Install-Hooks -Tool "antigravity" -Config ".agents/hooks.json"
}

Copy-Item -Path (Join-Path $RepoDir "templates/verify.sh.example") -Destination (Join-Path $TargetPath ".agents/verify.sh.example") -Force
if (-not (Test-Path -Path (Join-Path $TargetPath ".agents/verify.sh"))) {
    Write-Host "The verify gate is off until you copy .agents/verify.sh.example to .agents/verify.sh and add your checks."
}

# Earlier versions installed into .codex. Those files are reported, not deleted, because they may have local edits.
$retiredPaths = @()
$retiredPaths += @("team-orchestrator", "builder", "lead", "codebase-understanding", "debugger", "frontend-builder", "backend-builder", "code-reviewer", "security-auditor") | ForEach-Object { ".codex/agents/$_.md" }
$retiredPaths += @("builder", "lead", "codebase-understanding", "debugger", "frontend-builder", "backend-builder", "code-review", "security-audit") | ForEach-Object { ".codex/checklists/$_.md" }
$retiredPaths += @("base-agent-team", "base-builder", "base-lead", "base-codebase-understanding", "base-debugger", "base-frontend-builder", "base-backend-builder", "base-code-reviewer", "base-security-auditor", "stack-dotnet", "stack-react", "stack-nestjs") | ForEach-Object { ".codex/skills/$_" }

$retiredFound = @($retiredPaths | Where-Object { Test-Path -Path (Join-Path $TargetPath $_) })
if ($retiredFound.Count -gt 0) {
    Write-Host "Files from an earlier version are no longer used. Remove them if you have not edited them:"
    $retiredFound | ForEach-Object { Write-Host "  $_" }
}

$stackSummary = if ($selectedStacks.Count -gt 0) { $selectedStacks -join "," } else { "none" }
Write-Host "Installed Personal Agent Base into $TargetPath"
Write-Host "Installed for tools: $($selectedTools -join ',')"
Write-Host "Installed stack packs: $stackSummary"
