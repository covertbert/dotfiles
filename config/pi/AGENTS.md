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

### AWS MCP

AWS MCP uses the SigV4 proxy with IAM Identity Center profiles, not browser OAuth or the default `aws login` session.

- Select `aws_profile` explicitly: `prod-read` for production reads, `prod-write` for approved production writes, `tmp-120579156323-AR_Read` for staging reads, and `tmp-120579156323-AR_Write` for approved staging writes. Omitting the parameter uses `prod-read`.
- Before any write, run `sts:GetCallerIdentity` through AWS MCP with the same profile. Verify the expected account and role; staging is `120579156323`, production is `805943012751`. Tool discovery does not verify credentials.
- Production writes need the user's approval for that specific action, and the `prod-write` profile has to be selected explicitly. Never fall back to a write profile because a read call was denied.
- If AWS MCP reports expired SSO credentials, refresh the named profile once with `aws sso login --profile <profile>` after approval, then rerun the identity check. If it still fails, report the exact blocker rather than trying another login flow or profile.

## Workflow

- Small obvious fix: handle directly.
- Unknown code area: inspect files and symbols first, then continue directly unless risk or scope is high.
- Medium clear change: inspect relevant code, implement directly, validate.
- Broad/risky change: build a short plan first, then implement in one writer thread.
- Architecture-sensitive decision: pause and explain tradeoffs before editing.
- External uncertainty: check docs/APIs before deciding.
- Git branch/commit/push/MR prep: use `git-workflow` skill.
- Frontend UI build/rebuild/redesign/polish/UX work: load the `frontend-create` skill for distinctive, non-generic visual design. Preserve behavior/data flow by default. Use the `shadcn-ui` skill only when the project already uses shadcn/ui or the user asks for it. Validate responsive states and browser UX when possible.

## Rules

- Ask before broad fanout, background work, or expensive workflows.
- Keep one writer thread.
- Return relevant files, symbols, facts, risks, unknowns, validation suggestions, and next action.
- Do not return full transcripts, pasted files, broad explanations, repeated context, or speculative implementation unless assigned to implement.
