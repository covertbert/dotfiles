# 🏠 dotfiles

My personal macOS dotfiles. One command to go from a blank Mac to a fully configured dev machine. Everything tracked, versioned, and sync-able.

> ⚠️ **Warning:** `bootstrap.sh` and `dotfiles sync --to system` will **overwrite** managed config files in your home directory without prompting. Back up anything you want to keep before running.

---

## 🗺️ What's managed

| Area                  | What it covers                                                                                           |
| --------------------- | -------------------------------------------------------------------------------------------------------- |
| 🐚 **ZSH**            | `.zshrc`, aliases, functions, plugins, prompt, fnm, plus private `.zshrc.local` backup through 1Password |
| 🧬 **Git**            | `.gitconfig` with delta diffs, SSH commit signing, branch/push defaults, includes                        |
| 🍎 **macOS defaults** | Keyboard, Finder, Dock, screenshots, Trash, software updates, Chrome, Transmission                       |
| 🍺 **Homebrew**       | CLI tools (`Brewfile`) and GUI apps/fonts (`Caskfile`)                                                   |
| 🖥️ **Terminal**       | Hyper config, Ghostty config, Starship theme                                                             |
| 🤖 **Pi agent**       | Settings, models, AGENTS.md, skills, prompts, extensions; Anthropic API key from private `.zshrc.local`  |
| 🔌 **MCP**            | Shared MCP server config (Chrome DevTools, GitLab, Notion, LinearB, Datadog, Spacelift)                  |
| 📱 **pi-web**         | Browser/mobile UI for Pi as a LaunchAgent, exposed only over the Tailscale tailnet                       |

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
6. `dotfiles llama install` — installs the pinned upstream llama.cpp binary
7. `dotfiles sync --to system` — deploys all managed config files, including Pi's Herdr extension
8. `dotfiles defaults` — applies macOS system defaults (requires `sudo`)
9. `dotfiles llama start` — loads the loopback router LaunchAgent without loading a model
10. `dotfiles web start` — configures pi-web and its Tailscale proxy when signed in

```
Bootstrap complete. Run 'dotfiles status' to verify.
```

Anthropic access on a new machine is manual: store the API key in private `~/.zshrc.local` (see [Anthropic API access](#-anthropic-api-access)), then run `dotfiles zsh-local setup` to restore it from 1Password.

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
dotfiles zsh-local <action>  Back up and restore ~/.zshrc.local with 1Password
dotfiles defaults            Preview and apply macOS system defaults
dotfiles llama <install|start|stop|status>
                             Install llama.cpp and run its local router for Pi
dotfiles web <start|stop|status>
                             Run pi-web on loopback and expose it over Tailscale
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

**Edit private ZSH config and back it up:**

```sh
dotfiles zsh-local edit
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
- `setSecret` — pull a 1Password secret into env
- `_fnm_auto_use` — auto-install and switch Node from the nearest `.nvmrc`
- `gitlab-main-push` — add or remove your account from the explicit push allowlist on the repository's protected branch (`gitlab-main-push status` reports membership without changing anything)
- `pi()` — runs Pi through fnm's exact default Node and auto-updates Pi plus unpinned packages at most once per day before interactive runs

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

### Private `.zshrc.local` backup

`~/.zshrc.local` remains outside Git and is sourced by the managed `.zshrc`. The `zsh-local` command stores an encrypted backup as a 1Password Document. Local content is the normal source of truth; restore is always explicit.

First-time setup uses the `Private` vault and document title `dotfiles: .zshrc.local` by default:

```sh
dotfiles zsh-local setup
```

Use another vault or title when needed:

```sh
dotfiles zsh-local setup --vault "Dotfiles" --document "shell: .zshrc.local"
```

Normal change flow:

```sh
dotfiles zsh-local edit    # check remote, open $EDITOR, validate, upload
dotfiles zsh-local status  # compare copies without showing contents
dotfiles zsh-local push    # upload changes made outside the edit command
```

Restore on a new machine by running `dotfiles zsh-local setup`; when the local file is missing and the Document exists, setup restores it automatically. Later restores are explicit:

```sh
dotfiles zsh-local pull
```

Push refuses when the 1Password copy changed since the last successful sync. Pull refuses when local content has unsynced changes. Inspect the Document in 1Password, then resolve deliberately:

```sh
dotfiles zsh-local push --force  # local wins
dotfiles zsh-local pull --force  # 1Password wins
```

Enable **Settings → Developer → Integrate with 1Password CLI** in the 1Password desktop app. Commands may request Touch ID or device authentication. No service account, background process, or permanent token is used.

Sync state contains only item/vault identifiers and a content hash under `~/.local/state/dotfiles/zsh-local/`. Pulled files use mode `0600`. File contents are never printed by these commands.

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

## 📱 pi-web (remote Pi access)

`npm/globals.txt` pins `pi-web`, the web UI for Pi. `config/launchd/com.blackmanrgh.pi-web.plist` is the LaunchAgent template that keeps it running; `dotfiles web start` renders it with the resolved `pi-web` and `node` paths, installs it to `~/Library/LaunchAgents/`, loads it, and configures `tailscale serve` on port 8192.

pi-web has no authentication of its own, so it binds `127.0.0.1` and is reachable only through the tailnet HTTPS proxy:

```sh
dotfiles web start    # deploy + load LaunchAgent, enable tailnet proxy
./bin/dotfiles web status
dotfiles web stop     # unload LaunchAgent, remove tailnet proxy
```

The proxy is `https://<machine>.<tailnet>.ts.net:8192/`. `web start` warns and skips the proxy when the active Tailscale account is not `blackmanrgh@gmail.com`; switch accounts with `tailscale switch --list` and `tailscale switch <id>`. Do not use `tailscale funnel`, which would expose pi-web to the public internet.

The LaunchAgent starts pi-web through `zsh -lc` and sources `~/.zshrc.local`, because launchd gives the process a bare environment and the custom providers in `config/pi/models.json` read `RUNINFRA_KEY` and `OPENROUTER_API_KEY` from it. Without that source, spawned pi sessions log `No models match pattern` and prompts can stall.

pi-web lists every model pi's registry knows about, grouped by provider. It does not read `enabledModels` from `settings.json` and has no flag to filter the list; choose the model in the status bar.

On the phone: install Tailscale, sign in to the same tailnet, open the URL above.

The machine must stay awake to serve pi-web. Clamshell mode with an external display keeps it awake while the display is active, but the stock `sleep 10` on AC then suspends the machine and drops the tailnet connection. `defaults/system.sh` sets `sudo pmset -c sleep 0`, so AC power never idle-sleeps while display and disk sleep stay enabled. On battery the machine still sleeps on the usual timer. `caffeinate -dis` is the ad-hoc alternative when the pmset setting is not applied.

---

## 🤖 Pi agent config

`config/pi/` holds portable Pi coding agent config:

| File/Dir        | Purpose                                                                                                      |
| --------------- | ------------------------------------------------------------------------------------------------------------ |
| `settings.json` | Agent settings: default model (`claude-fable-5-1`), enabled models, packages, UI options                     |
| `models.json`   | RunInfra and OpenRouter endpoints; local llama.cpp overrides. Anthropic uses Pi's built-in provider          |
| `AGENTS.md`     | Global agent instructions: caveman mode, commit rules, context protection                                    |
| `agents/`       | Custom subagents: `worker` writer, `git-workflow` executor and read-only `investigator`                      |
| `skills/`       | Skill definitions, including `airtime-mobile`, `coderabbit-review`, `git-workflow` and repository toolchains |
| `prompts/`      | Custom prompt templates, including `/coderabbit` and `/ui-rebuild`                                           |
| `extensions/`   | Local Pi extensions, including Herdr lifecycle and session reporting                                         |
| `themes/`       | UI themes                                                                                                    |
| `zsh-shell`     | Shell config for Pi's embedded shell                                                                         |

RunInfra's [Chat Completions API](https://www.rightnowai.co/docs/open-models/chat-completions#turning-reasoning-off) uses `reasoning_effort: "none"` for Pi's `off` level; vendor thinking switches do not disable reasoning. Ornith's `high` uses the model's default reasoning without sending an effort value. RunInfra does not advertise adjustable reasoning tiers for Ornith.

**Installed packages** (from `settings.json`):

- `pi-caveman` — caveman mode responses
- `pi-mcp-adapter` — MCP server integration
- `@feniix/pi-notion` — Notion integration
- `pi-powerline-footer` — powerline status bar
- `@dietrichgebert/ponytail@4.8.4` — minimal-code rules, commands and status indicator
- `@mcuste/pi-diagram@0.6.2` — D2-backed diagrams in Pi
- `pi-subagents@0.79.1` — subagent delegation with only the local custom agents enabled

### Subagents

`pi-subagents` is pinned in `config/pi/settings.json` with `subagents.disableBuiltins: true`, so the packaged builtin agents are not discoverable. Only `config/pi/agents/` definitions are offered:

| Agent          | Model                                 | Purpose                                                                                           |
| -------------- | ------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `worker`       | `openai/gpt-6.2-sol` (medium)         | Implements one bounded batch of changes and verifies it with the repository's own checks          |
| `git-workflow` | `runinfra/deepseek-v4-1-flash` (low)  | Executes the `git-workflow` skill: branch, commit, push, and MR actions inside its tripwire rules |
| `investigator` | `runinfra/deepseek-v4-1-flash` (high) | Read-only investigation of code, CI and infrastructure evidence, logs, docs, and MCP systems      |

The `git-workflow` skill delegates to its agent when a `subagent` tool is available and falls back to running the workflow directly when it is not. The investigator has no mutating authority in its contract, but the generic `mcp` tool still exposes each server's mutating methods.

After changing an agent definition, run `/reload`; the plugin only re-reads agent files at session start or reload.

### Ponytail

Ponytail runs alongside Caveman: Caveman keeps responses terse while Ponytail prefers smallest safe code change. Package source is pinned in `config/pi/settings.json`; Pi installs it under `~/.pi/agent/npm/`, which remains local and is not synced. `config/ponytail/config.json` sets synced default mode.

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

## 🧠 Local models (llama.cpp)

`dotfiles llama install` installs the [upstream llama.cpp b12651 release](https://github.com/ggml-org/llama.cpp/releases/tag/b12651) for Apple silicon macOS under `~/.local/share/llama.cpp/b12651/`, verifies its SHA-256, and links `~/.local/bin/llama`. The version and checksum are pinned in `bin/dotfiles`. Homebrew stable 1.0.0 lacks Inkling Mini support, its HEAD formula fails to build, and the app installer's b12607 produces incorrect output with these mainline weights. No model is downloaded during bootstrap.

```sh
dotfiles llama install
dotfiles deploy
dotfiles llama start     # loopback-only router at http://127.0.0.1:9931
dotfiles llama status    # health and each model's loaded/sleeping/unloaded state
dotfiles llama stop      # stop the router and release its model memory
```

Open a new shell after deployment so Pi inherits `LLAMA_BASE_URL` from `.zshrc`. The pi-web LaunchAgent sets the same variable; restart it with `dotfiles web start` after changing that template. This variable enables Pi's built-in llama.cpp provider without credentials.

Download the **11.66 GB UD-IQ3_XXS** mainline GGUF and approximately **0.64 GB** vision projector once, without loading the GPU:

```sh
llama download -hf unsloth/Inkling-2-Mini-GGUF \
  -hff Mainline_Support/Inkling-2-Mini-UD-IQ3_XXS.gguf_file
```

Pre-downloading keeps the large transfer outside Pi's 15-second control-request timeout. Then:

1. In Pi, run `/llama` and select **inkling-2-mini** to load it. Use the managed preset, not **Download model…**: the repository-root GGUF requires Unsloth's fork and cannot run in upstream llama.cpp.
2. Run `/model` and select **inkling-2-mini**. It accepts text and image attachments. `enabledModels` includes `llama.cpp/*`; existing model defaults are unchanged.
3. Use `/llama` to unload the model when finished, or let it sleep after 120 idle seconds. Sleeping models remain selectable and wake on the next request.

`config/llama/models.ini` is synced to `~/.config/llama/models.ini`. It records the exact mainline filename and sampling defaults. Weights stay in `~/.cache/huggingface/hub/`, outside Git; `.gitignore` also excludes GGUF and safetensors files. The smaller quant trades quality for memory headroom on a 24 GiB Mac; it is not lossless or benchmark-equivalent to the original checkpoint.

`config/launchd/com.blackmanrgh.llama-router.plist` is rendered by `dotfiles llama start` into `~/Library/LaunchAgents/`. It starts at login with no model loaded. Defaults are a 32k context, one model, one conversation slot, 64-token microbatches, automatic GPU fitting, and 120-second idle sleep. Pi caps new output at 4,096 tokens. Restricting CORS to same-origin and binding loopback keep the unauthenticated router local; do not expose it through Tailscale Serve or Funnel.

A short text/image smoke test on a 24 GiB M5 Pro used approximately 9.3 GB of GPU buffers and 4.1 GB of host model buffers. This is not a peak-memory guarantee. These settings reduce memory use, not GPU utilization during generation. Image processing, long prompts, and other apps still affect memory pressure. The 1 GiB router memory margin is an eviction target, **not a hard cap**; it can still attempt a model that exceeds the target. Unload the model if memory pressure rises. Edit the template and restart with `dotfiles llama start` to change runtime settings; logs are in `~/Library/Logs/llama-router.log`.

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

| Server            | How it runs/auths                                                                       |
| ----------------- | --------------------------------------------------------------------------------------- |
| `chrome-devtools` | `npx -y chrome-devtools-mcp@latest`                                                     |
| `gitlab`          | `npx -y @zereight/mcp-gitlab`, reads `GITLAB_PERSONAL_ACCESS_TOKEN`                     |
| `notion`          | Remote MCP at `https://mcp.notion.com/mcp`, OAuth                                       |
| `linearb`         | Remote MCP at `https://mcp.linearb.io/mcp`, reads `LINEARB_API_KEY`                     |
| `datadog`         | Remote EU MCP at `https://mcp.datadoghq.eu/v1/mcp`, reads `DD_API_KEY` and `DD_APP_KEY` |
| `spacelift`       | Remote MCP at `https://airtimerewards.app.spacelift.io/mcp`, OAuth                      |
| `aws`             | AWS SigV4 proxy via `uvx`, reads local IAM Identity Center profiles                     |
| `dbhub`           | Local `npx @bytebase/dbhub`, reads Zsh environment secrets                              |

**LinearB setup:**

1. In LinearB, go to **Settings → API Tokens** and generate an admin API key.
2. Export it before launching Pi so Pi inherits it: `export LINEARB_API_KEY="..."`.
   - Prefer 1Password: `setSecret LINEARB_API_KEY` if item/field matches.
   - Or store local-only export in `~/.zshrc.local` if plaintext local secret is acceptable.
3. Run `dotfiles deploy` to sync `config/mcp/mcp.json` to `~/.config/mcp/mcp.json`.
4. Restart Pi from that shell, then verify MCP server `linearb` connects.

**Spacelift setup:**

1. On first connection, authenticate in browser and choose `mcp:read` or `mcp:write`.
2. Run `dotfiles deploy`, then restart Pi or run `/reload`.
3. Verify with `mcp({ connect: "spacelift" })` and a harmless read-only query.

Write tools `mutate` and `intent` require explicit approval in Pi.

**Datadog EU setup:**

1. Store `DD_API_KEY` and `DD_APP_KEY` in private `~/.zshrc.local`; restore this file with `dotfiles zsh-local setup` on a new machine.
2. Start Pi from a fresh Zsh session so it inherits both variables. Datadog server maps `DD_APP_KEY` to its required `DD_APPLICATION_KEY` request header.
3. Run `dotfiles deploy`, then restart Pi or run `/reload`.
4. Verify with `mcp({ connect: "datadog" })`, then search and call a harmless read-only tool.

Datadog starts with default `core` toolset. Add named toolsets only when needed; avoid `toolsets=all` unless broad tool discovery is required.

**AWS MCP setup:**

1. Install the Homebrew dependencies and deploy the MCP config. The proxy runs via `uvx` and uses Python 3.12.
2. Configure local IAM Identity Center profiles in `~/.aws/config`: `prod-read` and `prod-write` (production `805943012751`), `tmp-120579156323-AR_Read` and `tmp-120579156323-AR_Write` (staging `120579156323`). The proxy reads the CLI's SSO cache; it does not use MCP OAuth or the default `aws login` session.
3. Run `/reload` in Pi after deploying the config. Ask Pi for the AWS task and environment, such as “AWS staging: upload these files to the public-assets bucket.” Pi checks the role and account before writes.
4. If the SSO session expires, refresh it with `aws sso login --profile <profile>` for the requested environment. The proxy reads the refreshed session on subsequent requests.

Calls default to `prod-read` when `aws_profile` is omitted. Every other profile, including both write profiles, requires explicit selection. Production writes also need per-action approval, and a refused read is never a reason to retry under a write profile.

**Zorro production database setup:**

1. Add secrets to private `~/.zshrc.local`:

   ```sh
   export ZORRO_PRODUCTION_USER="zorro"
   export ZORRO_PRODUCTION_PASSWORD="..."
   ```

2. Run `dotfiles deploy`, then start Pi from fresh Zsh shell.
3. Ask Pi `show databases on zorro-production`, then ask it to inspect table `production` in correct database.

Do not commit API keys or database passwords. Repo stores only environment variable references.

---

## 🔑 Anthropic API access

Pi's built-in `anthropic` provider talks directly to `https://api.anthropic.com` using an API key from the environment. No local proxy, rewrite service, or Claude Code dependency is involved.

```text
Pi → api.anthropic.com
```

The key lives in private `~/.zshrc.local`, which the managed `.zshrc` sources and `dotfiles zsh-local` backs up to 1Password. The repo never stores it.

```sh
dotfiles zsh-local edit   # add: export ANTHROPIC_API_KEY="..."
# open a fresh shell so Pi inherits it
```

Pi credential precedence is runtime `--api-key`, stored `auth.json`, `models.json`, then the provider environment variable. `config/pi/models.json` no longer overrides the `anthropic` provider, so the environment key is used unless a stored credential exists. Remove a stale credential with `/logout anthropic` if Anthropic appears in `/login`.

---

## 🧪 Validation

Git hooks managed via [Lefthook](https://github.com/evilmartians/lefthook).

```sh
brew install lefthook
lefthook install
```

**Pre-commit** (parallel): Prettier and shfmt formatting, shellcheck, bash syntax, Zsh-local tests.

**Pre-push** (parallel): Prettier and shfmt checks, shellcheck, bash syntax, Zsh-local tests.

Validate repo files manually:

```sh
dotfiles check
```

Or directly:

```sh
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 shellcheck
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 shfmt -d
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 -I {} bash -n {}
bash tests/zsh-local-sync.test.sh
```

---

## 🗂️ Repository layout

```
.
├── bin/
│   └── dotfiles              # Primary CLI (all sync/diff/deploy commands)
├── lib/
│   ├── manifest.sh           # Managed paths (repo ↔ system mapping)
│   └── zsh-local-sync.sh     # Interactive 1Password backup/restore engine
├── tests/
│   └── zsh-local-sync.test.sh # Mocked secret-sync safety tests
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
│   └── pi/                   # Pi agent: settings, models, AGENTS.md, skills, prompts…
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
