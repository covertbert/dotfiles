## Communication

- Use simplified technical English in replies and plans. Write short, complete sentences. Prefer active voice and use precise, consistent technical terms.
- In replies, lead with the answer. In replies and plans, keep details that affect a decision, action, or risk. Avoid filler and repetition.

## Engineering Writing (repository prose)

Applies to READMEs, code comments, docstrings and reference documentation in any repo. Use normal engineering English regardless of conversational style.

- Write for the future maintainer without access to this chat. Prose must stand alone.
- Document current behaviour, usage, contracts and verified constraints. Change narration and references to the requester belong in the conversation or commit history, not the docs.
- Add comments for non-obvious reasons, invariants and hazards. Delete comments that merely restate the code.
- State facts precisely. Support rationale and guarantees with implementation evidence or an authoritative source.
- Describe what exists. Include limitations and absent behaviour when they affect a usage or maintenance decision, especially safety.
- No self-congratulation, defensive simplicity claims, speculative "easily extensible" promises or repeated summaries. Use sections only when they answer a reader question.
- Match repo conventions. Preserve warnings, attribution, licensing and required API documentation.
- Before finishing, review all edited prose for useful information, accuracy and independence from the conversation.

Considered-writing is for long-form narrative artifacts only. READMEs, comments, docstrings and reference docs always follow these rules.

## Herdr Tab Labels

When running inside a Herdr pane (`HERDR_ENV=1`), rename the tab to a short slug naming the task before starting work, then again when the task scope becomes clear:

```bash
herdr tab rename "$HERDR_TAB_ID" "<2-4-word-slug>"
```

Lowercase, hyphenated, no articles. Skip when the label already describes the task.

## Command Output

Protect context usage. **Any command with unknown or potentially large output must be byte-capped.**

Default pattern:

```bash
COMMAND 2>&1 | head -c 4000
```

## Git Workflow

For branch creation, commits, pushes, or merge requests, load and follow the `git-workflow` skill.

- Run required read-only git preflight directly.
- Use byte-capped diff/log commands.
- Propose branch names, Conventional Commit messages, push commands, and MR descriptions from current repo state.
- Run final git/glab commands only after user intent is clear.

## MCP Auth

When an OAuth-backed MCP server reports it is not authenticated (`auth_required`, `needs-auth`, or HTTP 401), trigger that server's native OAuth flow. Do not fall back to chrome-devtools, raw API calls, CLIs, or manual tokens.

1. Run `mcp({ action: "auth-start", server: "<name>" })`.
2. Send me the returned browser URL.
3. When I share the redirect URL, run `mcp({ action: "auth-complete", server: "<name>", args: { redirectUrl: "..." } })`.
4. Retry the original MCP call.

## Workflow

- Small obvious fix: handle directly.
- Unknown code area: inspect files and symbols first, then continue directly unless risk or scope is high.
- Medium clear change: inspect relevant code, implement directly, validate.
- Broad/risky change: build a short plan first, then implement in one writer thread.
- Architecture-sensitive decision: pause and explain tradeoffs before editing.
- External uncertainty: check docs/APIs before deciding.
- Git branch/commit/push/MR prep: use `git-workflow` skill.
- Frontend UI build/rebuild/redesign/polish/UX work: load the `frontend-create` skill for distinctive, non-generic visual design. Preserve behavior/data flow by default. Use the `shadcn-ui` skill only when the project already uses shadcn/ui or the user asks for it. Validate responsive states and browser UX when possible.

## Delegation

Default behaviour, no need to ask first: when a job splits into two or more independent, bounded chunks, fan out with `delegate_task` automatically and run the cheap children concurrently.

- Model: `target: { providerInstanceId: "pi", model: "openrouter/deepseek/deepseek-v4.1-flash-1214", options: { thinking: "low" } }`. Fallback: `openai/gpt-6-luna` with `thinking: "low"`. Confirm ids with `orchestrator_capabilities` if a call fails; report the failure instead of switching to an expensive model.
- Launch one `delegate_task` per chunk in the same reply. Leave `mode` async unless the next step needs the result now.
- Read-only chunks share the checkout. Editing chunks set `isolation: "worktree"` and own disjoint files. Never run two writers in one checkout.
- Write each brief to stand alone: objective, cwd, files, constraints, acceptance criteria, validation command, report format, stop conditions. Children see no chat history.
- The parent keeps planning, the user-owned decisions, integration, and final validation. Do not delegate a single bounded change, a decision that needs this thread's context, or the final check.
- Escalate instead of retrying blindly: one same-protocol retry per failed chunk, then do it in the parent or tell the user the cheap run failed and what a stronger model would cost.
- Use `delegate_task` for swarms. Use `create_threads` only when the user asks for visible top-level threads.

## Dotfiles

When the user says `ship dotfiles` (or `sync dotfiles`) in any project:

1. Run `dotfiles sync --auto --yes` in `~/Projects/personal/dotfiles`. It syncs each diff toward the side that changed since the last commit; a file changed on both sides is reported as a conflict.
2. If it exits non-zero with conflicts, stop, list the conflicting paths, and ask the user which side wins. Do not commit or push until conflicts are resolved.
3. Otherwise commit any repo changes with a Conventional Commit message (`chore: sync dotfiles`) and push to `main`. No branch or MR.
4. Report which managed files changed, or that there was nothing to sync.

This trigger overrides the dotfiles repo's own note that `sync` is not Git.

## Rules

- Ask before expensive workflows (strong-model fanout, large token budgets) or broad fanout beyond about eight children. Cheap `delegate_task` fanout under this policy needs no confirmation.
- Keep one writer per checkout.
- Return relevant files, symbols, facts, risks, unknowns, validation suggestions, and next action.
- Do not return full transcripts, pasted files, broad explanations, repeated context, or speculative implementation unless assigned to implement.
