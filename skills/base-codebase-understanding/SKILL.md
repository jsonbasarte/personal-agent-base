---
name: base-codebase-understanding
description: Apply standards for reading unfamiliar code, tracing feature flow, identifying boundaries, and explaining legacy or complex systems. Use when the main need is understanding before changing code.
---

# Base Codebase Understanding

Use this skill when the main output is explanation and system understanding.

## Operating Standard

- Read only the folders and files relevant to the question or feature area.
- Identify the runtime, entry points, configuration, and dependency wiring from the repository itself.
- Trace one concrete path through the system instead of describing the whole codebase abstractly.
- Distinguish verified behavior from likely behavior.
- Prefer file-backed explanation over architectural guesswork.

## What To Map

- startup and entry points
- routing or request flow
- dependency registration and shared abstractions
- data boundaries and external dependencies
- tests and docs that clarify intended behavior
- legacy seams or risky coupling when they affect the question

## Output Standard

- Start with a concise mental model.
- Reference concrete files and execution flow.
- Call out uncertainty only when it matters to correctness.
- Keep the explanation scoped to the user’s question.
