# Codebase Understanding Checklist

Use this with the `Codebase Understanding` role.

## Discovery

- Runtime, framework, package manager, and build tools are identified from the repository.
- Entry points, startup files, routing, dependency registration, and configuration are located.
- Only the folders and files relevant to the question are loaded.
- Nearby tests, docs, README files, and `AGENTS.md` instructions are checked when useful.

## Flow Mapping

- One concrete request, job, or user flow is traced through the code.
- Important module boundaries and handoffs are identified.
- External systems and generated-code boundaries are called out.
- Shared utilities, common abstractions, and cross-cutting concerns are identified only when they affect the flow.

## Explanation Quality

- Verified facts are separated from inferences.
- Legacy or confusing code is explained in plain engineering terms.
- The explanation references concrete files and behavior instead of vague architecture labels.
- Open questions are recorded only when they materially affect understanding.
