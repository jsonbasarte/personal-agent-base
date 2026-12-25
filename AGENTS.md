# Repository Instructions

This repository contains a reusable personal agent base that can be installed into many different project types.

When editing this repo:

- Keep the core agents stack-agnostic and safe for use across many repositories.
- Put language and framework rules in stack-specific skills instead of hard-coding them into the core agents.
- Keep prompts practical, evidence-based, and implementation-focused instead of generic or motivational.
- Avoid project-specific assumptions such as a single cloud provider, ORM, database, test framework, or UI library.
- Prefer minimal, production-ready guidance over elaborate process.
- Update the install scripts when adding, removing, or renaming reusable files or skill packs.
- Preserve the rule that agents should load only relevant context for the task.
- Keep `agents/` as the single source for prompts. Files in `adapters/` stay thin: tool-specific metadata plus a pointer to the shared prompt.
- Keep verify gate logic in `hooks/verify-gate.sh`. Hook adapters only translate input and output. Run `tests/verify-gate.test.sh` and `tests/install.test.sh` after changing hooks or installers.
