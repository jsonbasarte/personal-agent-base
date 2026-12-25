# Personal Agent Base

Reusable agent prompts and stack-aware skills for installing a personal engineering team into any software project. Works with Codex, Claude Code, Gemini CLI, and Google Antigravity.

You talk to one agent, the `Lead`. It receives every request, delegates the work to specialists, and returns one combined result.

The agents stay project-agnostic. Stack-specific guidance is installed as optional skill packs, so the same team works across `.NET/C#`, `React`, `Next.js`, `NestJS`, and future stacks without bloating every prompt.

## Quick Start

You need Git and at least one of these tools installed and signed in: [Codex](https://developers.openai.com/codex), [Claude Code](https://code.claude.com/docs), [Gemini CLI](https://github.com/google-gemini/gemini-cli), or [Antigravity](https://antigravity.google).

### 1. Get This Repository

```bash
git clone https://github.com/jsonbasarte/personal-agent-base.git
cd personal-agent-base
```

### 2. Install Into Your Project

macOS or Linux:

```bash
./scripts/install.sh /path/to/your/project
```

Windows PowerShell:

```powershell
.\scripts\install.ps1 -TargetPath C:\path\to\your\project
```

The installer asks you to confirm the detected stack packs. Press Enter to accept them. It does not ask which tool you use and installs support for all of them. See [Install Into A Project](#install-into-a-project) to choose tools or skip the question.

If your project already had an `AGENTS.md`, `CLAUDE.md`, or `GEMINI.md`, follow the message the installer prints before you continue.

### 3. Start Your Tool

Go to your project folder and run one of these:

| Tool | Command |
| --- | --- |
| Codex | `codex` |
| Claude Code | `claude` |
| Gemini CLI | `gemini` |
| Antigravity | `agy` |

```bash
cd /path/to/your/project
claude
```

If the tool asks whether you trust the folder, accept it for your own project. The tool may ignore the agents until you do.

### 4. Check The Setup

Ask this first:

```text
Which role are you acting as, and which specialists can you delegate to?
```

The answer should name the `Lead` and the specialists. If it does not, check that `AGENTS.md` contains the Personal Agent Base instructions. In Claude Code, `/memory` shows which instruction files were loaded.

To make agents pass your tests before they finish, also set up the [Verify Gate](#verify-gate).

### 5. Describe Your Task

Write what you want in plain language. The Lead picks the specialists.

```text
Explain how login works in this project.
```

```text
Add a password reset page and its API endpoint.
```

```text
Test my latest changes. Run only the related tests.
```

```text
Audit this project for exposed keys and vulnerabilities.
```

## Agent Team Architecture

```mermaid
flowchart TD
    User([User]) <-->|request and result| Lead[Lead]

    Lead <--> Understand
    Lead <--> Build
    Lead <--> Check

    subgraph Understand[Understand]
        CU[Codebase Understanding]
        DB[Debugger]
    end

    subgraph Build[Build]
        FE[Frontend Builder]
        BE[Backend Builder]
    end

    subgraph Check[Check]
        TE[Tester]
        CR[Code Reviewer]
        SA[Security Auditor]
    end

    Stacks[(Optional stack packs)] -.->|only when relevant| Lead
```

Specialists report back to the Lead and do not delegate further.

| Agent | Responsibility | Edits code |
| --- | --- | --- |
| [`Lead`](agents/lead.md) | Receives every request, routes it, briefs specialists, and owns the final result | No |
| [`Codebase Understanding`](agents/codebase-understanding.md) | Explains unfamiliar code, architecture, and request flow | No |
| [`Debugger`](agents/debugger.md) | Reproduces failures and isolates root causes | Only when assigned a fix |
| [`Frontend Builder`](agents/frontend-builder.md) | Builds UI, client state, forms, routing, and accessibility | Yes |
| [`Backend Builder`](agents/backend-builder.md) | Builds APIs, services, data access, jobs, scripts, CI, and setup | Yes |
| [`Tester`](agents/tester.md) | Checks expected output, runs only related tests, and covers edge cases and regressions | Test files only |
| [`Code Reviewer`](agents/code-reviewer.md) | Finds bugs, logic errors, edge cases, and missing tests | No |
| [`Security Auditor`](agents/security-auditor.md) | Finds exposed keys, sensitive data leaks, vulnerabilities, and design flaws | No |

### How A Request Flows

The Lead uses only the steps a request needs:

| Request | Path |
| --- | --- |
| Explain code | Lead → Codebase Understanding → Lead |
| Find a root cause | Lead → Debugger → Lead |
| Test, review, or audit only | Lead → Tester, Code Reviewer, or Security Auditor → Lead |
| Build or fix something | The path below, skipping steps that do not apply |

```mermaid
flowchart TD
    Request([Build or fix request]) --> Investigate["Codebase Understanding or Debugger<br/>(if the area or cause is unclear)"]
    Investigate --> Contract[Lead settles scope and API contract]
    Contract -->|UI| FE[Frontend Builder]
    Contract -->|API, data, setup| BE[Backend Builder]
    FE --> TE["Tester<br/>(expected output, related tests, edge cases, regressions)"]
    BE --> TE
    TE --> Passed{Tests pass?}
    Passed -->|no, back to the owning builder| Contract
    Passed -->|yes| CR["Code Reviewer<br/>(correctness, data, production behavior)"]
    Passed -->|yes| SA["Security Auditor<br/>(auth, secrets, personal data, untrusted input)"]
    CR --> Findings{Confirmed findings?}
    SA --> Findings
    Findings -->|yes, back to the owning builder| Contract
    Findings -->|no| Result([Lead returns combined result])
```

### How Delegation Runs

- The Lead is your main session. It starts one subagent per assignment, and independent assignments can run in parallel.
- When subagents are not available, the same session takes on each specialist role in turn.
- The installed `AGENTS.md` is what makes the Lead the default entry point.

## Supported Tools

All tools share one set of prompts in `.agents/prompts/`. Each tool gets only the small files it needs to find them.

```mermaid
flowchart LR
    Codex[Codex] --> AG[AGENTS.md]
    Claude[Claude Code] --> CM[CLAUDE.md] --> AG
    Gemini[Gemini CLI] --> GM[GEMINI.md] --> AG
    Anti[Antigravity] --> AG
    AG --> Prompts[".agents/prompts<br/>Lead and specialists"]
```

| Tool | Reads instructions from | Specialist subagents | Skills | Call a skill |
| --- | --- | --- | --- | --- |
| Codex | `AGENTS.md` | General subagents given the specialist prompt | `.agents/skills/` | `$base-tester` |
| Claude Code | `CLAUDE.md`, which imports `AGENTS.md` | `.claude/agents/` | `.claude/skills/` | `/base-tester` |
| Gemini CLI | `GEMINI.md`, which imports `AGENTS.md` | `.gemini/agents/` | `.agents/skills/` | Ask for it by name |
| Antigravity | `AGENTS.md` | `.agents/agents/` | `.agents/skills/` | Ask for it by name |

- **Read-only roles:** in Claude Code, Gemini CLI, and Antigravity, the understanding, review, and audit agents have no file-editing tools. They can still run shell commands, so your tool's permission settings remain the real safeguard. In Codex, read-only is an instruction only.
- **Trust:** these tools can ignore project files until you trust the folder. If the agents do not appear, check that first.
- **Gemini CLI or Antigravity:** Google [moved individual accounts from Gemini CLI to Antigravity](https://developers.googleblog.com/en/an-important-update-transitioning-gemini-cli-to-antigravity-cli/) in June 2026. The `gemini` install option covers both.

## Verify Gate

The verify gate stops an agent from finishing while your project check fails. It is off until you add `.agents/verify.sh`:

```bash
cp .agents/verify.sh.example .agents/verify.sh
```

Add your own test or lint commands to that file, then approve the hooks in your tool. In Codex, type `/hooks` to approve them.

When an agent changes files and the check fails, the gate sends the output back to it, up to two times per prompt. After that the agent may finish, with a warning that the check is still failing.

| Tool | Status |
| --- | --- |
| Claude Code | Tested in a real session |
| Codex | Tested in a real session, except the `/hooks` approval |
| Gemini CLI | Tested with sample input only |
| Antigravity | Tested with sample input only |

See [`docs/verify-gate.md`](docs/verify-gate.md) for setup and trust steps, how it works, and its limits.

## Contents

| Agent | Prompt | Skill | Checklist |
| --- | --- | --- | --- |
| Lead | [`lead.md`](agents/lead.md) | [`$base-lead`](skills/base-lead/SKILL.md) | [`lead.md`](checklists/lead.md) |
| Codebase Understanding | [`codebase-understanding.md`](agents/codebase-understanding.md) | [`$base-codebase-understanding`](skills/base-codebase-understanding/SKILL.md) | [`codebase-understanding.md`](checklists/codebase-understanding.md) |
| Debugger | [`debugger.md`](agents/debugger.md) | [`$base-debugger`](skills/base-debugger/SKILL.md) | [`debugger.md`](checklists/debugger.md) |
| Frontend Builder | [`frontend-builder.md`](agents/frontend-builder.md) | [`$base-frontend-builder`](skills/base-frontend-builder/SKILL.md) | [`frontend-builder.md`](checklists/frontend-builder.md) |
| Backend Builder | [`backend-builder.md`](agents/backend-builder.md) | [`$base-backend-builder`](skills/base-backend-builder/SKILL.md) | [`backend-builder.md`](checklists/backend-builder.md) |
| Tester | [`tester.md`](agents/tester.md) | [`$base-tester`](skills/base-tester/SKILL.md) | [`tester.md`](checklists/tester.md) |
| Code Reviewer | [`code-reviewer.md`](agents/code-reviewer.md) | [`$base-code-reviewer`](skills/base-code-reviewer/SKILL.md) | [`code-review.md`](checklists/code-review.md) |
| Security Auditor | [`security-auditor.md`](agents/security-auditor.md) | [`$base-security-auditor`](skills/base-security-auditor/SKILL.md) | [`security-audit.md`](checklists/security-audit.md) |

Optional stack packs, templates, and tooling:

- [`skills/stack-dotnet/SKILL.md`](skills/stack-dotnet/SKILL.md): optional `.NET/C#` pack.
- [`skills/stack-react/SKILL.md`](skills/stack-react/SKILL.md): optional `React/Next.js/TypeScript` pack.
- [`skills/stack-nestjs/SKILL.md`](skills/stack-nestjs/SKILL.md): optional `NestJS/Node/TypeScript` pack.
- [`adapters/`](adapters): thin subagent, instruction, and hook files for each tool.
- [`hooks/verify-gate.sh`](hooks/verify-gate.sh): shared logic of the verify gate.
- [`templates/verify.sh.example`](templates/verify.sh.example): starting point for a project check.
- [`templates/AGENTS.md`](templates/AGENTS.md): project-level instruction file for installed repos.
- [`scripts/install.sh`](scripts/install.sh): macOS/Linux installer with stack detection.
- [`scripts/install.ps1`](scripts/install.ps1): PowerShell installer with stack detection.
- [`team.json`](team.json): machine-readable list of roles, skills, and checklists.
- [`tests/`](tests): tests for the verify gate and the installers.
- [`docs/verify-gate.md`](docs/verify-gate.md): verify gate setup, behavior, and limits.
- [`docs/skills.md`](docs/skills.md): how to combine core roles with stack packs.
- [`docs/efficient-prompting.md`](docs/efficient-prompting.md): concise prompt templates.

## Recommended Design

Use a layered model:

- The Lead as the entry point for every request.
- One specialist role + its base skill for the job being done.
- Add one or more stack packs only when the project needs them.

Examples:

- Review a legacy API: `Code Reviewer` + `$stack-dotnet`
- Build a new dashboard screen: `Frontend Builder` + `$stack-react`
- Add an endpoint and migration: `Backend Builder` + `$stack-dotnet`
- Diagnose a NestJS auth failure: `Debugger` + `$stack-nestjs`
- Verify a fix without running the whole suite: `Tester`
- Check for leaked keys before a release: `Security Auditor`
- Understand a mixed frontend/backend repo: `Codebase Understanding` + only the relevant stack packs

This keeps prompts lean and prevents irrelevant framework rules from loading into every task.

## Install Into A Project

From this repository:

```bash
./scripts/install.sh /path/to/your/project
```

PowerShell:

```powershell
.\scripts\install.ps1 -TargetPath C:\path\to\your\project
```

The installer always copies the prompts, checklists, and base skills. It then:

1. Installs support for Codex, Claude Code, and Gemini, unless you choose specific tools.
2. Detects common stacks from the target project.
3. Prompts once to confirm or override the stack packs to install.

Choose specific tools:

```bash
./scripts/install.sh /path/to/your/project --tools claude
./scripts/install.sh /path/to/your/project --tools codex,gemini
```

```powershell
.\scripts\install.ps1 -TargetPath C:\path\to\your\project -Tools claude
```

Skip the prompt and force stack packs:

```bash
./scripts/install.sh /path/to/your/project --stacks dotnet,react
./scripts/install.sh /path/to/your/project --stacks none
```

```powershell
.\scripts\install.ps1 -TargetPath C:\path\to\your\project -Stacks dotnet,react
.\scripts\install.ps1 -TargetPath C:\path\to\your\project -Stacks none
```

The installer creates:

```text
<target-project>/AGENTS.md            instructions for every tool
<target-project>/.agents/prompts/     Lead and specialist prompts
<target-project>/.agents/checklists/  one checklist per role
<target-project>/.agents/skills/      Codex, Gemini CLI, Antigravity
<target-project>/.agents/hooks/       verify gate scripts
<target-project>/.agents/agents/      Antigravity
<target-project>/.agents/hooks.json   Antigravity hooks
<target-project>/.codex/hooks.json    Codex hooks
<target-project>/.claude/             Claude Code agents, skills, and hook settings
<target-project>/.gemini/             Gemini CLI agents and hook settings
<target-project>/CLAUDE.md            imports AGENTS.md
<target-project>/GEMINI.md            imports AGENTS.md
```

The installer does not overwrite your own files:

- **`AGENTS.md` exists:** it writes `AGENTS.personal-agent-base.md` instead. Merge its contents into your `AGENTS.md`, because the Lead is not the default entry point until you do.
- **`CLAUDE.md` or `GEMINI.md` exists:** it leaves the file alone and prints the import line to add.
- **A hook or settings file exists:** it leaves the file alone and prints what to merge.
- **You have an agent with the same name:** it keeps yours and tells you.

Running the installer again does not remove stack packs installed earlier. It lists any that you did not select this time, so you can delete the ones you no longer need.

### Upgrading An Existing Install

Earlier versions installed into `.codex/`. Everything now lives in `.agents/`, which Codex documents as its project skills folder. Some names also changed:

| Earlier | Now |
| --- | --- |
| `.codex/agents/` | `.agents/prompts/` |
| `.codex/checklists/`, `.codex/skills/` | `.agents/checklists/`, `.agents/skills/` |
| `team-orchestrator.md`, `$base-agent-team` | `lead.md`, `$base-lead` |
| `builder.md`, `$base-builder` | `frontend-builder.md` and `backend-builder.md`, `$base-frontend-builder` and `$base-backend-builder` |

Run the installer again to add the new files. It lists the old files it finds but does not delete them, in case you edited them. Remove them once you have checked, and update `AGENTS.md` as described above.

## Use In Projects

Describe the task and let the Lead route it. Skill names below use the Codex form. See [Supported Tools](#supported-tools) for the others.

```text
Use $base-lead.

Add password reset to the account page, including the API. Check it for security issues before you finish.
```

To skip routing, call a specialist directly with at most one stack pack:

- `$base-codebase-understanding`
- `$base-debugger`
- `$base-frontend-builder`
- `$base-backend-builder`
- `$base-tester`
- `$base-code-reviewer`
- `$base-security-auditor`

Add only the relevant stack guidance:

- `$stack-dotnet`
- `$stack-react`
- `$stack-nestjs`

See [`docs/efficient-prompting.md`](docs/efficient-prompting.md) for more prompt templates.

### Testing

The `Tester` starts from the changed files and runs only the tests that cover them or depend on them. It takes expected results from the requirement rather than from the new code, and edits test files only. It says when a full run is still worth doing, for example before a release.

### Security Audits

The `Security Auditor` is read-only. It reports the type and location of an exposed secret without printing its value, and recommends revoking and rotating the secret before removing it from code. It complements dedicated secret and dependency scanners and does not replace them.

## Principles

- Understand the existing project before editing.
- Keep diffs focused and production-ready.
- Avoid deprecated syntax, APIs, and tools.
- Avoid over-engineered or generic solutions.
- Prefer SOLID, readable, maintainable code when adding or changing implementation.
- Load only the context relevant to the current task.
- Never print, commit, or test exposed secrets.
