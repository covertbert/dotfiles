# Repository instructions

## `sync` means file sync, not Git

`sync` refers to the `dotfiles sync` command in `bin/dotfiles`, which copies files between this repository and the system. Variants: `sync` (interactive per item), `sync --to system` (alias `deploy`), `sync --to repo` (alias `backfill`).

It does not commit or push. Repository edits reach the system only after `dotfiles sync --to system` (or `dotfiles deploy`) runs, so a deploy is required before shell changes take effect.

`dotfiles sync --auto` compares each differing item with its committed version (HEAD) and syncs toward the side that changed. If both repo and system changed, the item is reported as a conflict, skipped, and the command exits non-zero.

Git operations are separate and only run when explicitly requested ("commit", "push", "MR", "sync to git").

Follow the `git-workflow` skill for branch, commit message, and push steps.
