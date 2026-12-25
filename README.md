# Personal Agent Base

Reusable agent prompts and stack-aware skills for installing a personal engineering team into any software project.

You talk to one agent, the `Lead`. It receives every request, delegates the work to specialists, and returns one combined result.

The agents stay project-agnostic. Stack-specific guidance is installed as optional skill packs, so the same team works across `.NET/C#`, `React`, `Next.js`, `NestJS`, and future stacks without bloating every prompt.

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
| [`Code Reviewer`](agents/code-reviewer.md) | Finds bugs, logic errors, edge cases, and missing tests | No |
| [`Security Auditor`](agents/security-auditor.md) | Finds exposed keys, sensitive data leaks, vulnerabilities, and design flaws | No |

### How A Request Flows

The Lead uses only the steps a request needs:

| Request | Path |
| --- | --- |
| Explain code | Lead → Codebase Understanding → Lead |
| Find a root cause | Lead → Debugger → Lead |
| Review or audit only | Lead → Code Reviewer or Security Auditor → Lead |
| Build or fix something | The path below, skipping steps that do not apply |

```mermaid
flowchart TD
    Request([Build or fix request]) --> Investigate["Codebase Understanding or Debugger<br/>(if the area or cause is unclear)"]
    Investigate --> Contract[Lead settles scope and API contract]
    Contract -->|UI| FE[Frontend Builder]
    Contract -->|API, data, setup| BE[Backend Builder]
    FE --> CR["Code Reviewer<br/>(correctness, data, production behavior)"]
    BE --> CR
    FE --> SA["Security Auditor<br/>(auth, secrets, personal data, untrusted input)"]
    BE --> SA
    CR --> Findings{Confirmed findings?}
    SA --> Findings
    Findings -->|yes, back to the owning builder| Contract
    Findings -->|no| Result([Lead returns combined result])
```

### How Delegation Runs

- When the tool supports subagents, the Lead starts one per assignment. Independent assignments can run in parallel.
- When it does not, the same session takes on each specialist role in turn.

The prompts are plain Markdown and do not register native subagents in any specific tool. The installed `AGENTS.md` is what makes the Lead the default entry point.

## Contents

| Agent | Prompt | Skill | Checklist |
| --- | --- | --- | --- |
| Lead | [`lead.md`](agents/lead.md) | [`$base-lead`](skills/base-lead/SKILL.md) | [`lead.md`](checklists/lead.md) |
| Codebase Understanding | [`codebase-understanding.md`](agents/codebase-understanding.md) | [`$base-codebase-understanding`](skills/base-codebase-understanding/SKILL.md) | [`codebase-understanding.md`](checklists/codebase-understanding.md) |
| Debugger | [`debugger.md`](agents/debugger.md) | [`$base-debugger`](skills/base-debugger/SKILL.md) | [`debugger.md`](checklists/debugger.md) |
| Frontend Builder | [`frontend-builder.md`](agents/frontend-builder.md) | [`$base-frontend-builder`](skills/base-frontend-builder/SKILL.md) | [`frontend-builder.md`](checklists/frontend-builder.md) |
| Backend Builder | [`backend-builder.md`](agents/backend-builder.md) | [`$base-backend-builder`](skills/base-backend-builder/SKILL.md) | [`backend-builder.md`](checklists/backend-builder.md) |
| Code Reviewer | [`code-reviewer.md`](agents/code-reviewer.md) | [`$base-code-reviewer`](skills/base-code-reviewer/SKILL.md) | [`code-review.md`](checklists/code-review.md) |
| Security Auditor | [`security-auditor.md`](agents/security-auditor.md) | [`$base-security-auditor`](skills/base-security-auditor/SKILL.md) | [`security-audit.md`](checklists/security-audit.md) |

Optional stack packs, templates, and tooling:

- [`skills/stack-dotnet/SKILL.md`](skills/stack-dotnet/SKILL.md): optional `.NET/C#` pack.
- [`skills/stack-react/SKILL.md`](skills/stack-react/SKILL.md): optional `React/Next.js/TypeScript` pack.
- [`skills/stack-nestjs/SKILL.md`](skills/stack-nestjs/SKILL.md): optional `NestJS/Node/TypeScript` pack.
- [`templates/AGENTS.md`](templates/AGENTS.md): project-level instruction file for installed repos.
- [`scripts/install.sh`](scripts/install.sh): macOS/Linux installer with stack detection.
- [`scripts/install.ps1`](scripts/install.ps1): PowerShell installer with stack detection.
- [`team.json`](team.json): machine-readable list of roles, skills, and checklists.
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

The installer always copies the core agents, checklists, and base skills. It then:

1. Detects common stacks from the target project.
2. Prompts once to confirm or override the stack packs to install.
3. Copies only the selected stack skills.

You can also skip the prompt and force packs:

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
<target-project>/.codex/agents/
<target-project>/.codex/checklists/
<target-project>/.codex/skills/
<target-project>/AGENTS.md
```

If the target project already has `AGENTS.md`, the installer writes `AGENTS.personal-agent-base.md` instead. Merge its contents into your `AGENTS.md`, because the Lead is not the default entry point until you do.

Running the installer again does not remove stack packs installed earlier. It lists any that you did not select this time, so you can delete the ones you no longer need.

### Upgrading An Existing Install

These files were replaced:

| Earlier | Now |
| --- | --- |
| `team-orchestrator.md`, `$base-agent-team` | `lead.md`, `$base-lead` |
| `builder.md`, `$base-builder` | `frontend-builder.md` and `backend-builder.md`, `$base-frontend-builder` and `$base-backend-builder` |

Run the installer again to add the new files. It lists retired files it finds but does not delete them, in case you edited them. Remove them once you have checked, and update `AGENTS.md` as described above.

## Use In Projects

Describe the task and let the Lead route it:

```text
Use $base-lead.

Add password reset to the account page, including the API. Check it for security issues before you finish.
```

To skip routing, call a specialist directly with at most one stack pack:

- `$base-codebase-understanding`
- `$base-debugger`
- `$base-frontend-builder`
- `$base-backend-builder`
- `$base-code-reviewer`
- `$base-security-auditor`

Add only the relevant stack guidance:

- `$stack-dotnet`
- `$stack-react`
- `$stack-nestjs`

See [`docs/efficient-prompting.md`](docs/efficient-prompting.md) for more prompt templates.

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
