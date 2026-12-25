# Verify Gate

The verify gate stops an agent from finishing while your project check fails. It works in Codex, Claude Code, Gemini CLI, and Antigravity, and needs only Bash and standard Unix tools. Git is recommended.

## Turn It On

The installer adds the hooks, but the gate stays off until your project has a check.

1. Copy the example:

   ```bash
   cp .agents/verify.sh.example .agents/verify.sh
   ```

2. Replace its last lines with your own commands, such as `npm run lint && npm test`.
3. Run `bash .agents/verify.sh` yourself. It must pass on a clean checkout, or every task will be blocked by failures that were already there.
4. Approve the hooks in your tool. See [Setup And Trust](#setup-and-trust).

To turn the gate off, delete or rename `.agents/verify.sh`.

## How It Works

```mermaid
flowchart TD
    Prompt([User sends a prompt]) --> Record[Record a fingerprint of the project files]
    Record --> Work[Agent works]
    Work --> Finish{Files changed?}
    Finish -->|no| Allow([Finish])
    Finish -->|yes| Verify[Run .agents/verify.sh]
    Verify -->|passes| Allow
    Verify -->|fails| Limit{Already blocked twice?}
    Limit -->|no| Block[Block and send the output to the agent]
    Block --> Work
    Limit -->|yes| Warn([Finish with a warning])
```

- **Fingerprint:** a hash of all tracked and untracked files that Git does not ignore. Changes to ignored files, such as `.env`, are not noticed. Without Git, the check runs on every finish.
- **Retry limit:** two blocks per user prompt in every tool. After that the agent may finish, with a warning that the check is still failing. The count is the gate's own and does not depend on the tool's loop protection.
- **Interrupted turns:** changes from a turn you stopped are checked at the next finish.
- **Timeout:** the check is stopped after 540 seconds, which counts as a failure. The hook timeout in the tool settings is 600 seconds and must stay higher, because a tool ignores a hook that times out.
- **State:** stored in `.agents/hooks/state/`, which Git ignores. If it cannot be written, the gate warns and lets the agent finish, so it cannot loop.

## Files

| File | Purpose |
| --- | --- |
| `.agents/verify.sh` | Your project check. The installer never creates or changes it |
| `.agents/hooks/verify-gate.sh` | Shared logic: fingerprint, run the check, decide |
| `.agents/hooks/<tool>.sh` | Thin adapter that prints the result in the tool's format |

| Tool | Settings file | Prompt event | Finish event | Blocks with |
| --- | --- | --- | --- | --- |
| Claude Code | `.claude/settings.json` | `UserPromptSubmit` | `Stop` | `"decision": "block"` |
| Codex | `.codex/hooks.json` | `UserPromptSubmit` | `Stop` | `"decision": "block"` |
| Gemini CLI | `.gemini/settings.json` | `BeforeAgent` | `AfterAgent` | `"decision": "deny"` |
| Antigravity | `.agents/hooks.json` | `PreInvocation` | `Stop` | `"decision": "continue"` |

Antigravity has no event for a new prompt. `PreInvocation` fires before every model call, so the adapter records the fingerprint only at the first call of each prompt.

If a settings file already exists, the installer leaves it alone and prints what to merge. It also keeps hook scripts that differ from the current version and tells you, so check its output when you upgrade.

## Setup And Trust

Hooks run commands with your user permissions. Read them before you approve them.

### Claude Code

Status: **tested in a real session**

1. Start `claude` in the project and accept the workspace trust question.
2. Type `/hooks` to see the `UserPromptSubmit` and `Stop` hooks.

`claude -p` runs project hooks without asking for trust.

### Codex

Status: **tested in a real session**, with the hooks passed on the command line. Loading them from `.codex/hooks.json` and approving them with `/hooks` was not tested.

1. Start `codex` in the project and trust the project. Codex ignores `.codex/hooks.json` in untrusted projects.
2. Type `/hooks`, then review and trust both hooks. Codex skips them until you do.
3. Approve them again whenever the hook definition changes.

Start Codex inside the Git repository, with the files installed at the repository root.

### Gemini CLI

Status: **tested with sample input only**. The real CLI also ran the installed hooks correctly against a simulated model, but not with a Gemini account.

1. Start `gemini` in the project and trust the folder.
2. Type `/hooks panel` to see `verify-gate-prompt` and `verify-gate-finish`.

Gemini CLI warns again when a hook's name or command changes.

### Antigravity

Status: **tested with sample input only**

1. In the CLI, start `agy` in the project and accept the trust question. In the app, trust every folder in the project.
2. Type `/hooks` in the CLI to see `verify-gate`.

Antigravity has no way for this hook to show you a message, so the final warning goes to the hook log only. The last retry tells the agent to report the failure to you.

## Limits

- The gate is a safeguard, not a security boundary. An agent that can edit files can also edit `verify.sh` or the hooks. Review changes to them.
- The approval in Codex covers the hook definition. Later edits to the scripts it calls may not ask for approval again.
- Only the main agent is checked, not each subagent. In Claude Code, the check waits until background subagents finish.
- If a tool stops the hook or the hook crashes, the agent can finish without a check.
- On Windows, `bash` must be on the `PATH`, for example from Git for Windows. This was not tested.

## Tests

```bash
./tests/verify-gate.test.sh          # every adapter with sample input
./tests/verify-gate.test.sh claude   # one adapter
./tests/install.test.sh              # files installed for each --tools option
```

The tests need Python 3. `install.test.sh` also tests `install.ps1` when PowerShell is installed.
