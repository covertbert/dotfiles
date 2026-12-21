# 🏠 dotfiles

My personal macOS dotfiles. One command to go from a blank Mac to a fully configured dev machine. Everything tracked, versioned, and sync-able.

> ⚠️ **Warning:** `bootstrap.sh` and `dotfiles sync --to system` will **overwrite** managed config files in your home directory without prompting. Back up anything you want to keep before running.

---

## 🗺️ What's managed

| Area                  | What it covers                                                                                      |
| --------------------- | --------------------------------------------------------------------------------------------------- |
| 🐚 **ZSH**            | `.zshrc`, aliases, functions, plugins, prompt, fnm, plus API keys loaded from 1Password per command |
| 🧬 **Git**            | `.gitconfig` with delta diffs, SSH commit signing, branch/push defaults, includes                   |
| 🍎 **macOS defaults** | Keyboard, Finder, Dock, screenshots, Trash, software updates, Chrome, Transmission                  |
| 🍺 **Homebrew**       | CLI tools (`Brewfile`) and GUI apps/fonts (`Caskfile`)                                              |
| 🖥️ **Terminal**       | Hyper config, Ghostty config, Starship theme                                                        |
| 🤖 **Pi agent**       | Settings, models, AGENTS.md, skills, prompts, extensions; API keys from 1Password at launch         |
| 🔌 **MCP**            | Shared MCP server config (Chrome DevTools, GitLab, Notion, LinearB, Datadog, Spacelift)             |

---

## 🚀 Quick start

```sh
git clone https://github.com/covertbert/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

Bootstrap runs in this order:

1. `dotfiles install` — creates `~/.local/bin/dotfiles` symlink
2. Homebrew setup — installs Homebrew if missing and loads its environment
3. `dotfiles installers` — installs zgen if missing
4. `dotfiles brew` — installs Homebrew packages, including fnm and Herdr, and casks
5. `dotfiles npm` — installs managed npm global packages
6. `dotfiles sync --to system` — deploys all managed config files, including Pi's Herdr extension
7. `dotfiles defaults` — applies macOS system defaults (requires `sudo`)

```
Bootstrap complete. Run 'dotfiles status' to verify.
```

API keys need the 1Password desktop app with **Settings → Developer → Integrate with 1Password CLI** enabled. See [Secrets](#secrets).

---

## 🎬 Screenshots

> 📸 _Screenshots and GIFs coming soon — no image assets in repo yet._
>
> **TODO:** Add terminal recordings for:
>
> - `dotfiles status` output
> - `dotfiles sync` interactive flow
> - Starship prompt in action
> - `dotfiles diff` with delta colours

---

## 🔁 Core mental model

Every managed config lives in two places: **repo** and **system**. The `dotfiles` CLI is the bridge.

```
repo (~/dotfiles/)  ←→  system (~/, ~/.config/, ~/.pi/agent/)
```

- **Deploy** (`repo → system`): push changes from repo to the live machine
- **Backfill** (`system → repo`): pull changes from the machine back into the repo
- **Status/diff**: see what's out of sync without touching anything

---

## 🧰 The `dotfiles` command

After bootstrap, `dotfiles` is available anywhere via `~/.local/bin/dotfiles`.

```
dotfiles status              Show which managed files differ
dotfiles diff                Detailed diff for every changed file
dotfiles sync                Interactive: choose direction per changed item
dotfiles sync --to system    Deploy all from repo → system
dotfiles sync --to repo      Backfill all from system → repo
dotfiles brew                Preview and run Homebrew bundle
dotfiles brew-cleanup        Uninstall Homebrew packages not listed in brew files
dotfiles npm                 Check and install managed npm globals
dotfiles defaults            Preview and apply macOS system defaults
dotfiles check               Validate shell config and tests
dotfiles install             (Re)create ~/.local/bin/dotfiles symlink
dotfiles installers          Install zgen if missing
```

Aliases: `deploy` = `sync --to system`, `backfill` = `sync --to repo`.

Add `--yes` to skip confirmation prompts on `sync --to`, `brew`, `brew-cleanup`, `npm`, and `defaults`.

### 📋 Typical workflows

**Check what's out of sync:**

```sh
dotfiles status
dotfiles diff
```

**Deploy repo changes to the machine:**

```sh
dotfiles deploy
# or choose per-file interactively:
dotfiles sync
```

**Pull machine changes back to repo:**

```sh
dotfiles backfill
```

**After editing Pi agent config in the app:**

```sh
dotfiles backfill
```

**Full re-bootstrap after pulling updates:**

```sh
git pull && ./bootstrap.sh
```

---

## 📦 Managed files

Defined in `lib/manifest.sh`. Everything in this table is tracked by `dotfiles sync`.

| Group  | Repo path                        | System path                                                          |
| ------ | -------------------------------- | -------------------------------------------------------------------- |
| config | `config/git/.gitconfig`          | `~/.gitconfig`                                                       |
| config | `config/git/themes.gitconfig`    | `~/themes.gitconfig`                                                 |
| config | `config/git/ignore`              | `~/.config/git/ignore`                                               |
| config | `config/terminal/starship.toml`  | `~/.config/starship.toml`                                            |
| config | `config/terminal/.hyper.js`      | `~/.hyper.js`                                                        |
| config | `config/terminal/config.ghostty` | `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` |
| config | `config/ponytail/config.json`    | `~/.config/ponytail/config.json`                                     |
| config | `config/zsh/.zshrc`              | `~/.zshrc`                                                           |
| config | `config/zsh/` (dir)              | `~/.config/zsh/`                                                     |
| pi     | `config/pi/AGENTS.md`            | `~/.pi/agent/AGENTS.md`                                              |
| pi     | `config/pi/settings.json`        | `~/.pi/agent/settings.json`                                          |
| pi     | `config/pi/models.json`          | `~/.pi/agent/models.json`                                            |
| pi     | `config/pi/zsh-shell`            | `~/.pi/agent/zsh-shell`                                              |
| pi     | `config/pi/agents/` (dir)        | `~/.pi/agent/agents/`                                                |
| pi     | `config/pi/skills/` (dir)        | `~/.pi/agent/skills/`                                                |
| pi     | `config/pi/extensions/` (dir)    | `~/.pi/agent/extensions/`                                            |
| pi     | `config/pi/themes/` (dir)        | `~/.pi/agent/themes/`                                                |
| pi     | `config/pi/prompts/` (dir)       | `~/.pi/agent/prompts/`                                               |
| mcp    | `config/mcp/mcp.json`            | `~/.config/mcp/mcp.json`                                             |
| t3     | `config/t3/settings.json`        | `~/.t3/userdata/settings.json`                                       |
| t3     | `config/t3/keybindings.json`     | `~/.t3/userdata/keybindings.json`                                    |

**Optional** (synced only if present):

| Repo path                    | System path                    |
| ---------------------------- | ------------------------------ |
| `config/pi/SYSTEM.md`        | `~/.pi/agent/SYSTEM.md`        |
| `config/pi/APPEND_SYSTEM.md` | `~/.pi/agent/APPEND_SYSTEM.md` |
| `config/pi/keybindings.json` | `~/.pi/agent/keybindings.json` |

---

## 🍺 Homebrew + npm globals

Packages are split across three files:

**`brew/Brewfile`** — Homebrew formulae (CLI and dev tooling)

Examples: `gh`, `git-delta`, `glab`, `fd`, `fzf`, `herdr`, `neovim`, `mysql-client`, `bottom`, `htop`, `yarn`, `opentofu`, `tflint`.

**`brew/Caskfile`** — Homebrew casks (GUI apps, CLI-distributed casks, fonts, runtimes)

Examples: `ghostty`, `docker-desktop`, `1password-cli`, `claude-code`, `codex`, `font-jetbrains-mono-nerd-font`, `temurin@11`.

**`npm/globals.txt`** — managed npm global packages

- `@earendil-works/pi-coding-agent`
- `agent-device@0.21.35`
- `corepack`
- `openclaw`

`dotfiles brew` checks what’s missing and runs `brew bundle` for both brew files.

`dotfiles brew-cleanup` previews and removes Homebrew formulae/casks not listed in `brew/Brewfile` or `brew/Caskfile`.

`dotfiles npm` treats `npm/globals.txt` as source of truth for fnm's resolved default Node. npm globals are isolated per Node installation, so a new Node patch starts with an empty global prefix. The command reports packages found under older fnm versions, checks both package metadata and expected global binaries, repairs missing or broken installs under the current default and never removes old runtimes.

After verifying no project needs an old runtime, clean it up explicitly:

```sh
fnm list
fnm uninstall <version>
```

---

## 🍎 macOS defaults

> ⚠️ **`dotfiles defaults` requests `sudo` and restarts Dock, Finder, and SystemUIServer.** Review `defaults/system.sh` before running if you want to keep existing preferences.

**`defaults/system.sh`** applies:

| Category         | What changes                                                                                                                                                  |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Keyboard         | Fast repeat rate, no smart quotes/dashes/autocorrect, full keyboard access (Tab in modals)                                                                    |
| Finder           | Show hidden files, show extensions, path bar, list view, home dir as default window, 30-day Trash cleanup                                                     |
| Dock             | Auto-hide, translucent hidden apps, no bounce, no recent apps, indicator lights, 59px tiles, empty dock via `dockutil`                                        |
| Menu bar         | Clock shows weekday and AM/PM, hides date                                                                                                                     |
| Screenshots      | PNG format, no shadow, saves to Desktop                                                                                                                       |
| Software updates | Auto check + background download enabled                                                                                                                      |
| General          | Dark appearance, always-visible scrollbars, font smoothing, no window animations, iCloud doesn't own new documents, no crash reporter or LSQuarantine dialogs |

**`defaults/chrome.sh`** — disables swipe navigation in Chrome.

**`defaults/transmission.sh`** — sets sensible Transmission download defaults (incomplete folder, auto-delete torrents).

---

## 🐚 ZSH setup

Config split across three files in `config/zsh/`:

**`.zshrc`** — main shell init:

- Tab completion with menu select
- History: 50k size, dedup, `EXTENDED_HISTORY`, incremental append
- `AUTO_CD`, `CHASE_LINKS`
- PATH: `~/.local/bin`, `/usr/local/sbin`, Homebrew MySQL client
- `$EDITOR` / `$VISUAL` → `nvim`
- fzf key bindings and fuzzy file search
- Sources `aliases.zsh` and `functions.zsh`
- zgen plugins: `zsh-syntax-highlighting`, `zsh-history-substring-search`, `zsh-autosuggestions`
- Starship prompt init
- 1Password completions
- fnm default runtime with recursive `.nvmrc` switching on shell startup and `cd`
- chruby

**`aliases.zsh`** — highlights:

- `vim` → `nvim`, `cat` → `bat`, `top` → `btm`
- `g`, `ga`, `gaa`, `gb`, `gcl`, `gcmsg`, `gd`, `gp`, `gl`, `gss`, `gsv`, `gco`, `glog`, `gloga`, `gpristine`
- `z` — reload ZSH config
- `fd` → `find`, `t` → `tail -f`, `sgrep` — recursive grep with context

**`functions.zsh`** — highlights:

- `rimraf` — nuke all `node_modules` dirs recursively
- `withsecrets` / `secret` — load API keys from 1Password; see [Secrets](#secrets)
- `_fnm_auto_use` — auto-install and switch Node from the nearest `.nvmrc`
- `gitlab-main-push` — add or remove your account from the explicit push allowlist on the repository's protected branch (`gitlab-main-push status` reports membership without changing anything)
- `pi()` — runs Pi through fnm's exact default Node with secrets from `withsecrets`, and auto-updates Pi plus unpinned packages at most once per day before interactive runs

### `gitlab-main-push`

Adds or removes the authenticated `glab` account in the current repository's GitLab protected-branch rule. It only touches your own explicit `user_id` push access entry; role, group, deploy-key, merge, unprotect, and force-push settings are left alone.

The branch is the project's default branch when it carries a protection rule, otherwise the only protected branch of the project, otherwise the branch named as the second argument.

```sh
gitlab-main-push           # toggle your explicit entry
gitlab-main-push status    # report membership, no writes
gitlab-main-push toggle dev  # target a named protected branch
```

Requires `glab` authenticated against the repository's GitLab host, `jq`, and an account allowed to edit the protection rule. Individual allowlist entries need GitLab Premium or Ultimate.

Limits: it reports allowlist membership, not effective permission — removing the entry does not block pushes when a matching role, group, or other rule still grants access. Only an exact branch rule is edited; wildcard and inherited protection is refused. When several branches are protected and none is the default branch, the branch must be passed explicitly. A failed PATCH can leave the outcome uncertain, so check `status` before retrying.

### Secrets

API keys live in one 1Password item, `dotfiles-env` in the `Private` vault, with one field per environment variable. The field label is the variable name, such as `OPENROUTER_API_KEY`. Add or change a key by editing the item in the 1Password app; nothing in this repository lists the keys.

Keys are not exported when the shell starts. They are loaded per command:

| Command                 | Effect                                                                                                                                                             |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `pi`                    | Starts Pi with every field exported into Pi's process. MCP servers that Pi starts inherit them. Pi management subcommands such as `pi update` run without secrets. |
| `withsecrets <command>` | Runs one command with every field exported into it. The interactive shell does not keep the values.                                                                |
| `secret <NAME>`         | Exports one field into the current shell until it exits, for ad hoc commands.                                                                                      |

Fields whose labels are not valid variable names are ignored, including the item's notes field. Override the location with `DOTFILES_SECRETS_VAULT` and `DOTFILES_SECRETS_ITEM`.

Each load reads 1Password through the CLI's desktop app integration, which asks for Touch ID when the terminal session is not yet authorised. A running process still holds its keys in its environment, where other processes running as the same user can read them. Loading per command limits how long and how widely keys are present, not exposure to malware that is already running.

Shell expansion happens before `withsecrets` runs, so `withsecrets curl -H "Authorization: Bearer $TOKEN"` sends an empty token. Wrap such commands in a shell: `withsecrets zsh -c 'curl -H "Authorization: Bearer $TOKEN" …'`.

---

## 🧬 Git config

`config/git/.gitconfig`:

- **Pager**: `git-delta` with `calochortus-lyallii` theme
- **Interactive**: delta for `add -p`
- **Merge**: `diff3` conflict style
- **Signing**: commits and annotated tags signed with SSH (`gpg.format = ssh`). `~/user.gitconfig` sets `user.signingkey` to `~/.ssh/id_ed25519_gitlab`, the key registered on GitLab with usage `auth_and_signing`. Signing needs no passphrase prompt and no pinentry
- **Per-remote key**: repositories with a `github.com` remote (SSH or HTTPS URL) sign with `~/.ssh/id_ed25519_github` instead, selected by `includeIf "hasconfig:remote.*.url:..."` rules that include `~/signing-github.gitconfig`. Every other remote, and repositories without a remote, use the GitLab key
- **Push**: `autoSetupRemote = true`, `default = current`
- **Includes**: `~/user.gitconfig` (personal name/email) and `~/themes.gitconfig`

`~/user.gitconfig` is created on first install **only if it doesn't exist** — edit it to set your name and email.

GPG configs (`gpg.conf`, `gpg-agent.conf`, `dirmngr.conf`) are deployed to `~/.gnupg/`. Key material is not managed: restore the public keyring and secret keys separately on a new machine. `gnupg`, `pinentry-mac`, and `ykman` come from the Brewfile. These remain for OpenPGP use outside git signing.

Local signature verification (`git log --show-signature`, `git verify-commit`) needs `gpg.ssh.allowedSignersFile`; it is not configured. GitLab and GitHub verify pushed signatures server-side against the registered signing keys, so each platform's key must be uploaded there (GitLab usage type `Authentication & signing`, GitHub key type `Signing Key`).

---

## 🤖 Pi agent config

`config/pi/` holds portable Pi coding agent config:

| File/Dir        | Purpose                                                                                                      |
| --------------- | ------------------------------------------------------------------------------------------------------------ |
| `settings.json` | Agent settings: enabled models, packages, UI options. The default model is machine-local; see below          |
| `models.json`   | Overrides for Pi's built-in models: strict tool schemas are off for DeepSeek on OpenRouter; see below        |
| `AGENTS.md`     | Global agent instructions: simplified technical English for replies and plans, Git workflow, context limits  |
| `agents/`       | Custom subagents: `worker` writer, `git-workflow` executor and read-only `investigator`                      |
| `skills/`       | Skill definitions, including `airtime-mobile`, `coderabbit-review`, `git-workflow` and repository toolchains |
| `prompts/`      | Custom prompt templates, including `/coderabbit` and `/ui-rebuild`                                           |
| `extensions/`   | Local Pi extensions, including Herdr lifecycle and session reporting                                         |
| `themes/`       | UI themes                                                                                                    |
| `zsh-shell`     | Shell config for Pi's embedded shell                                                                         |

Sync leaves `defaultProvider`, `defaultModel` and `defaultThinkingLevel` alone, because Pi rewrites them when you switch models. Set them with `/model` or in `~/.pi/agent/settings.json`.

Anthropic, OpenAI and OpenRouter models use Pi's built-in providers. OpenRouter reads `OPENROUTER_API_KEY` from the [secrets item](#secrets). `models.json` adds no providers or models; it only overrides metadata of built-in models.

`models.json` sets `supportsStrictMode: false` for `openrouter/deepseek/deepseek-v4.1-flash-1214`. Pi's model catalog enables strict tool schemas for this model, which makes Pi send `strict: true` on every tool. OpenRouter routes strict requests to the one upstream provider that accepts strict tool schemas (Particle AI, checked December 2026), and that provider rejects a strict request with more than 128 tools with `unsupported_strict_tool_schema`. T3 Code declares all of its tools to models on the `openai-completions` API, so a T3 thread on this model starts with about 116 tools and passes 128 once `tool_search` loads more. With the override the upstream provider does not enforce tool-argument schemas, and OpenRouter can route to any provider that serves the model.

**Installed packages** (from `settings.json`):

- `pi-mcp-adapter` — MCP server integration
- `@feniix/pi-notion` — Notion integration
- `pi-powerline-footer` — powerline status bar
- `@dietrichgebert/ponytail@4.8.4` — minimal-code rules, commands and status indicator
- `@mcuste/pi-diagram@0.6.2` — D2-backed diagrams in Pi
- `pi-subagents@0.79.1` — subagent delegation with only the local custom agents enabled

### Subagents

`pi-subagents` is pinned in `config/pi/settings.json` with `subagents.disableBuiltins: true`, so the packaged builtin agents are not discoverable. Only `config/pi/agents/` definitions are offered:

| Agent          | Model                                                 | Purpose                                                                                           |
| -------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `worker`       | `openai/gpt-6.2-sol` (medium)                         | Implements one bounded batch of changes and verifies it with the repository's own checks          |
| `git-workflow` | `openrouter/deepseek/deepseek-v4.1-flash-1214` (low)  | Executes the `git-workflow` skill: branch, commit, push, and MR actions inside its tripwire rules |
| `investigator` | `openrouter/deepseek/deepseek-v4.1-flash-1214` (high) | Read-only investigation of code, CI and infrastructure evidence, logs, docs, and MCP systems      |

The `git-workflow` skill delegates to its agent when a `subagent` tool is available and falls back to running the workflow directly when it is not. The investigator has no mutating authority in its contract, but the generic `mcp` tool still exposes each server's mutating methods.

After changing an agent definition, run `/reload`; the plugin only re-reads agent files at session start or reload.

### Ponytail

Ponytail instructs Pi to prefer the smallest safe code change. The package version is pinned in `config/pi/settings.json`. Pi installs it under `~/.pi/agent/npm/`, which dotfiles does not sync. `config/ponytail/config.json` sets the default mode.

```sh
/ponytail status
/ponytail lite|full|ultra
/ponytail-review
```

Update deliberately: change package version in `config/pi/settings.json`, deploy, then run `pi update --extensions`. `normal mode` disables Ponytail for current session.

### Mobile app verification

The `airtime-mobile` skill drives the Airtime Rewards app on a simulator or emulator. It holds only Airtime defaults: the login MSISDN `7425676899` and iOS as the platform when the request does not name one. Device mechanics stay with the official `agent-device` skills (`agent-device`, `ios-simulator`, `android-emulator`, `dogfood`), which are vendored unchanged from agent-device `v0.21.35` under `config/pi/skills/`. The CLI itself is a user-global npm package from `npm/globals.txt`, so it is available in every repository rather than installed per app.

```sh
dotfiles npm             # ensure the global agent-device binary
agent-device doctor      # verify Xcode, devices, and Metro
```

In `airtime-app`, ask for whatever the task needs: launch the app, reproduce a bug, check a flow, smoke test a change, or dogfood the app. Unqualified requests use an iOS Simulator; name Android to use the emulator.

```text
test these changes on the iOS simulator
```

The skill reads launch commands, the bundle identifier, schemes, test users, selectors, and cleanup helpers from the repository, because they change. It inspects a bounded diff only when asked to verify changes whose expected behaviour is otherwise unclear; a clean working tree is not a reason to stop. Airtime login needs no manual SIM or SMS step because staging returns the verification code the app expects.

Match the app's CI Xcode version, not merely the newest Xcode. The Airtime CI image is `macos-26-xcode-26`; building it with Xcode 27 fails on Pods that still declare iOS 12/13 deployment targets, and Xcode 27 also replaces `Simulator.app` with `DeviceHub.app`, which React Native CLI 0.85 still hardcodes. Install the matching runtime with `xcodebuild -downloadPlatform iOS` under the selected Xcode.

Failures are reported rather than worked around. Missing Xcode, no booted simulator, no Metro server, or an unavailable test account stop the run. Replay scripts, CI wiring, and the MCP server are deliberately deferred until the same exploratory flow proves worth repeating.

Update flow for a new agent-device release: bump the pin in `npm/globals.txt`, download the four skill directories and `LICENSE` from the matching upstream tag, diff them against the committed copies, then run `dotfiles npm` and `dotfiles deploy`.

**Private/local state** (not committed, excluded by `.gitignore`):

```
config/pi/sessions/
config/pi/auth/
config/pi/git/
config/pi/npm/
config/pi/**/*.local.json
config/pi/**/.env
```

## 🐑 Herdr + Pi

Herdr is terminal-native persistent workspace for coding agents. Homebrew installs `herdr`; managed Pi extension reports lifecycle state and session identity when Pi runs inside Herdr.

```sh
cd ~/Projects/project
herdr
# Start `pi` in a Herdr pane.
```

Verify integration after deployment:

```sh
herdr integration status
```

Update flow: when Herdr reports Pi integration outdated, run `herdr integration install pi`, copy generated `~/.pi/agent/extensions/herdr-agent-state.ts` into `config/pi/extensions/`, review and commit it, then deploy. Do not edit generated extension directly.

For remote host, bootstrap this dotfiles repo on host before attaching:

```sh
ssh workbox
cd ~/dotfiles && ./bootstrap.sh
cd ~/Projects/project && herdr
```

Then attach from another machine with `herdr --remote workbox`.

## 🔌 MCP config

`config/mcp/mcp.json` and `config/mcp/dbhub.toml` are source of truth for shared MCP servers, synced to `~/.config/mcp/`.

**Current servers:**

| Server            | How it runs/auths                                                                |
| ----------------- | -------------------------------------------------------------------------------- |
| `chrome-devtools` | `npx -y chrome-devtools-mcp@latest`                                              |
| `gitlab`          | Remote MCP at `https://gitlab.com/api/v4/mcp`, OAuth (`mcp` scope)               |
| `slack`           | Remote MCP at `https://mcp.slack.com/mcp`, OAuth with a pre-registered Slack app |
| `gitguardian`     | Remote US MCP at `https://mcp.gitguardian.com/mcp`, OAuth                        |
| `notion`          | Remote MCP at `https://mcp.notion.com/mcp`, OAuth                                |
| `linearb`         | Remote MCP at `https://mcp.linearb.io/mcp`, OAuth                                |
| `datadog`         | Remote EU MCP at `https://mcp.datadoghq.eu/v1/mcp`, OAuth                        |
| `spacelift`       | Remote MCP at `https://airtimerewards.app.spacelift.io/mcp`, OAuth               |
| `aws`             | AWS SigV4 proxy via `uvx`, reads local IAM Identity Center profiles              |
| `dbhub`           | Local `npx @bytebase/dbhub`, reads Zsh environment secrets                       |

**GitGuardian setup:**

1. Run `dotfiles deploy`, then restart Pi or run `/reload`.
2. Connect `gitguardian` and complete OAuth in the browser. Select the intended workspace and use read-only incident access when available.
3. Verify the account and workspace with the server's identity tool before investigating incidents.

Incident details may enter the model context. Avoid retrieving secret values unless needed. Mutating tools require approval; revoking a secret can disrupt services. The hosted MCP server is in beta.

**GitLab setup:**

1. Run `dotfiles deploy`, then restart Pi or run `/reload`.
2. Connect `gitlab` and complete OAuth in the browser. GitLab registers the client with dynamic client registration and requests the `mcp` scope.
3. Verify with a read-only tool, such as listing projects.

**Slack setup:**

The Slack MCP server does not support dynamic client registration. Pi needs an internal Slack app with its client ID and client secret.

1. Create an internal Slack app at <https://api.slack.com/apps> with the **Agents → Slack Model Context Protocol (MCP) Server** feature enabled.
2. Add the user scopes listed in `oauth.scope` of `config/mcp/mcp.json` under **OAuth & Permissions**, and add the redirect URL `http://localhost:3118/callback`.
3. Add the app's client ID and client secret to the `dotfiles-env` 1Password item as `SLACK_CLIENT_ID` and `SLACK_CLIENT_SECRET`. See [Secrets](#secrets).
4. Run `dotfiles deploy`, restart Pi, connect `slack`, and complete OAuth in the browser.

The default scope list is read-only. Add write scopes such as `chat:write` to both the Slack app and `oauth.scope` only when needed.

**LinearB setup:**

1. Run `dotfiles deploy`, then restart Pi or run `/reload`.
2. Connect `linearb` and complete OAuth in the browser. LinearB registers the client with dynamic client registration.
3. Verify with a read-only query such as listing merged pull requests.

**Spacelift setup:**

1. On first connection, authenticate in browser and choose `mcp:read` or `mcp:write`.
2. Run `dotfiles deploy`, then restart Pi or run `/reload`.
3. Verify with `mcp({ connect: "spacelift" })` and a harmless read-only query.

Write tools `mutate` and `intent` require explicit approval in Pi.

**Datadog EU setup:**

1. Run `dotfiles deploy`, then restart Pi or run `/reload`.
2. Connect `datadog` and complete OAuth in the browser. Datadog registers the client with dynamic client registration.
3. Verify with `mcp({ connect: "datadog" })`, then search and call a harmless read-only tool.

Datadog starts with default `core` toolset. Add named toolsets only when needed; avoid `toolsets=all` unless broad tool discovery is required.

**AWS MCP setup:**

1. Install the Homebrew dependencies and deploy the MCP config. The proxy runs via `uvx` and uses Python 3.12.
2. Configure local IAM Identity Center profiles in `~/.aws/config`: `prod-read`, `prod-write` and `prod-admin` (production `805943012751`), and `tmp-120579156323-AR_Read`, `tmp-120579156323-AR_Write` and `staging-admin` (staging `120579156323`). Admin profile fragments are in `config/aws/`; access requires the corresponding Identity Center assignment. The proxy reads the CLI's SSO cache; it does not use MCP OAuth or the default `aws login` session.
3. Run `/reload` in Pi after deploying the config. Ask Pi for the AWS task and environment, such as “AWS staging: upload these files to the public-assets bucket.” Pi checks the role and account before writes.
4. If the SSO session expires, refresh it with `aws sso login --profile <profile>` for the requested environment. The proxy reads the refreshed session on subsequent requests.

Calls default to `prod-read` when `aws_profile` is omitted. Every other profile, including both write profiles, requires explicit selection. Production writes also need per-action approval, and a refused read is never a reason to retry under a write profile.

**Zorro production database setup:**

1. Add `ZORRO_PRODUCTION_USER` and `ZORRO_PRODUCTION_PASSWORD` fields to the `dotfiles-env` 1Password item.
2. Run `dotfiles deploy`, then restart Pi.
3. Ask Pi `show databases on zorro-production`, then ask it to inspect table `production` in correct database.

Do not commit API keys or database passwords. Repo stores only environment variable references.

---

## 🖥️ T3 Code

T3 Code runs Pi as its agent provider, so models, auth, skills, instructions and MCP servers stay in Pi's config. T3 adds threads, worktrees, permission modes, diffs and its own injected Pi extension (`delegate_task`, `preview_*`, thread tools, `request_secret`).

**Synced files** (`config/t3/` → `~/.t3/userdata/`):

- `settings.json` — provider instances, environment variable entries, model defaults, `mcpServers` and skill settings. `dotfiles sync` merges it key-wise and never writes these volatile keys to the repo: `providerModelPreferences`, `providerDisplayNamesMigrated`, `githubStarPromptDismissed`, `projectSettingsFolded`.
- `keybindings.json` — T3 keybindings.

**Not synced:** `~/.t3/userdata/secrets/`, `statev2.sqlite`, `logs/`, `caches/`, `attachments/`, `model-manifest.json`, `shell-environment-cache.json`, `desktop-settings.json`, environment and anonymous ids, and `~/.t3/service.env`. Threads and history stay on the machine.

**Provider credentials:** T3 does not use the 1Password CLI provider. Enter the variables the Pi provider needs in **Environment → Variables** in T3's settings UI: `OPENROUTER_API_KEY`, `ANTHROPIC_API_KEY`, and the secret variables of enabled MCP servers such as `ZORRO_PRODUCTION_USER`, `ZORRO_PRODUCTION_PASSWORD`, `SLACK_CLIENT_ID` and `SLACK_CLIENT_SECRET`. T3 stores the values in its own secret store and writes redacted placeholders (`"valueRedacted": true`) to `settings.json`. If the build lacks that UI, put the variables in `~/.t3/service.env` (`chmod 600`, never committed) and restart the service.

Required entries mirror the variables used by `config/mcp/mcp.json` plus `OPENROUTER_API_KEY` and `ANTHROPIC_API_KEY`. Pi checks a stored `auth.json` credential before the provider environment variable, so the Anthropic key is not kept in `auth.json`; terminal Pi loads it from the `dotfiles-env` item through `withsecrets`, and T3 supplies it from its own secret store.

**MCP:** T3's **Settings → Tools** list reaches Claude, Codex, OpenCode and ACP agents, not Pi. Keep the servers in `config/mcp/mcp.json` and leave T3's list empty so there is one MCP config. Terminal `pi` keeps loading secrets through `withsecrets`.

**Before committing `settings.json`:** sensitive values must appear only as empty or redacted entries with `"valueRedacted": true`. T3 moves literal secrets to its own secret store on save, but a hand-typed value stays in the file until then.

---

## 🔑 Anthropic API access

Pi's built-in `anthropic` provider talks directly to `https://api.anthropic.com` using an API key from the environment. No local proxy, rewrite service, or Claude Code dependency is involved.

```text
Pi → api.anthropic.com
```

The key is the `ANTHROPIC_API_KEY` field of the `dotfiles-env` 1Password item, which `pi` loads at launch. See [Secrets](#secrets). The repo never stores it.

Pi credential precedence is runtime `--api-key`, stored `auth.json`, `models.json`, then the provider environment variable. `config/pi/models.json` no longer overrides the `anthropic` provider, so the environment key is used unless a stored credential exists. Remove a stale credential with `/logout anthropic` if Anthropic appears in `/login`.

---

## 🧪 Validation

Git hooks managed via [Lefthook](https://github.com/evilmartians/lefthook).

```sh
brew install lefthook
lefthook install
```

**Pre-commit** (parallel): Prettier and shfmt formatting, shellcheck, bash syntax.

**Pre-push** (parallel): Prettier and shfmt checks, shellcheck, bash syntax.

Validate repo files manually:

```sh
dotfiles check
```

Or directly:

```sh
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 shellcheck
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 shfmt -d
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 -I {} bash -n {}
```

---

## 🗂️ Repository layout

```
.
├── bin/
│   └── dotfiles              # Primary CLI (all sync/diff/deploy commands)
├── lib/
│   └── manifest.sh           # Managed paths (repo ↔ system mapping)
├── tests/
│   └── *.test.sh / *.test.ts  # Shell and Pi extension tests
├── bootstrap.sh              # Full install through macOS defaults application
├── brew/
│   ├── Brewfile              # Homebrew formulae
│   └── Caskfile              # Homebrew casks
├── npm/
│   └── globals.txt           # Managed npm global packages
├── config/
│   ├── git/                  # .gitconfig, themes.gitconfig, user.gitconfig template
│   ├── mcp/                  # Shared MCP server config
│   ├── terminal/             # starship.toml, .hyper.js, config.ghostty
│   ├── zsh/                  # .zshrc, aliases.zsh, functions.zsh
│   ├── pi/                   # Pi agent: settings, models, AGENTS.md, skills, prompts…
│   └── t3/                   # T3 Code settings and keybindings
├── .nvmrc                    # Node runtime used by repo tooling
└── defaults/
    ├── system.sh             # macOS defaults: keyboard, Finder, Dock, screenshots
    ├── chrome.sh             # Chrome-specific defaults
    └── transmission.sh       # Transmission download defaults
```

---

## ⚙️ Prerequisites

- macOS
- Git (via Xcode CLT: `xcode-select --install`)
- Internet access (Homebrew and fnm installed automatically if missing)
