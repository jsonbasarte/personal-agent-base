param(
    [string]$TargetPath = (Get-Location).Path,
    [string]$Stacks = ""
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoDir = Split-Path -Parent $ScriptDir

if (-not (Test-Path -Path $TargetPath -PathType Container)) {
    throw "Target path does not exist: $TargetPath"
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

$AgentDir = Join-Path $TargetPath ".codex\agents"
$ChecklistDir = Join-Path $TargetPath ".codex\checklists"
$SkillDir = Join-Path $TargetPath ".codex\skills"

New-Item -ItemType Directory -Force -Path $AgentDir | Out-Null
New-Item -ItemType Directory -Force -Path $ChecklistDir | Out-Null
New-Item -ItemType Directory -Force -Path $SkillDir | Out-Null

Copy-Item -Path (Join-Path $RepoDir "agents\*.md") -Destination $AgentDir -Force
Copy-Item -Path (Join-Path $RepoDir "checklists\*.md") -Destination $ChecklistDir -Force

$baseSkillDirs = @(
    "base-lead",
    "base-codebase-understanding",
    "base-debugger",
    "base-frontend-builder",
    "base-backend-builder",
    "base-code-reviewer",
    "base-security-auditor"
)

foreach ($skill in $baseSkillDirs) {
    Copy-Item -Path (Join-Path $RepoDir "skills\$skill") -Destination $SkillDir -Recurse -Force
}

foreach ($stack in $selectedStacks) {
    switch ($stack) {
        "dotnet" { Copy-Item -Path (Join-Path $RepoDir "skills\stack-dotnet") -Destination $SkillDir -Recurse -Force }
        "react" { Copy-Item -Path (Join-Path $RepoDir "skills\stack-react") -Destination $SkillDir -Recurse -Force }
        "nestjs" { Copy-Item -Path (Join-Path $RepoDir "skills\stack-nestjs") -Destination $SkillDir -Recurse -Force }
        default { Write-Warning "Ignoring unknown stack pack: $stack" }
    }
}

$TargetAgents = Join-Path $TargetPath "AGENTS.md"
$TemplateAgents = Join-Path $RepoDir "templates\AGENTS.md"

if (Test-Path -Path $TargetAgents) {
    Copy-Item -Path $TemplateAgents -Destination (Join-Path $TargetPath "AGENTS.personal-agent-base.md") -Force
    Write-Host "Existing AGENTS.md found. Wrote AGENTS.personal-agent-base.md instead."
    Write-Host "Merge it into AGENTS.md so requests go to the Lead agent."
}
else {
    Copy-Item -Path $TemplateAgents -Destination $TargetAgents -Force
    Write-Host "Wrote AGENTS.md."
}

# Files from earlier versions are reported, not deleted, because they may have local edits.
$retiredPaths = @(
    "agents\team-orchestrator.md",
    "agents\builder.md",
    "checklists\builder.md",
    "skills\base-agent-team",
    "skills\base-builder"
)

foreach ($retired in $retiredPaths) {
    if (Test-Path -Path (Join-Path $TargetPath ".codex\$retired")) {
        Write-Host "Retired file from an earlier version, safe to remove if unmodified: .codex\$retired"
    }
}

# Stack packs from earlier runs are reported, not deleted, because they may have local edits.
foreach ($stack in @("dotnet", "react", "nestjs")) {
    if (($selectedStacks -notcontains $stack) -and (Test-Path -Path (Join-Path $TargetPath ".codex\skills\stack-$stack"))) {
        Write-Host "Stack pack from an earlier install was not selected and is still present: .codex\skills\stack-$stack"
    }
}

$stackSummary = if ($selectedStacks.Count -gt 0) { $selectedStacks -join "," } else { "none" }
Write-Host "Installed Personal Agent Base into $TargetPath"
Write-Host "Installed stack packs: $stackSummary"
