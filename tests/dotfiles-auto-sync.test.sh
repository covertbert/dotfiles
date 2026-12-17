#!/usr/bin/env bash
# Tests for `dotfiles sync --auto`: three-way sync against HEAD, conflict reporting.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
PASS_COUNT=0

cleanup() {
	rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

fail() {
	echo "FAIL: $*" >&2
	exit 1
}

pass() {
	PASS_COUNT=$((PASS_COUNT + 1))
	echo "ok ${PASS_COUNT} - $*"
}

REPO="${TEST_ROOT}/repo"
HOME_DIR="${TEST_ROOT}/home"
mkdir -p "${REPO}/bin" "${REPO}/lib" "${REPO}/config/git" "${REPO}/config/terminal"
mkdir -p "${HOME_DIR}/.config"
cp "${ROOT_DIR}/bin/dotfiles" "${REPO}/bin/dotfiles"
cp "${ROOT_DIR}/lib/"*.sh "${REPO}/lib/"

printf '[user]\n\tname = Base\n' >"${REPO}/config/git/.gitconfig"
printf 'base = 1\n' >"${REPO}/config/terminal/starship.toml"
printf 'hyper = 1\n' >"${REPO}/config/terminal/.hyper.js"
cp "${REPO}/config/git/.gitconfig" "${HOME_DIR}/.gitconfig"
cp "${REPO}/config/terminal/starship.toml" "${HOME_DIR}/.config/starship.toml"
cp "${REPO}/config/terminal/.hyper.js" "${HOME_DIR}/.hyper.js"

git -C "$REPO" init -q -b main
git -C "$REPO" add config
git -C "$REPO" -c user.email=t@t -c user.name=t commit -qm "chore: seed"

run_sync() {
	env HOME="$HOME_DIR" PI_CODING_AGENT_DIR="${HOME_DIR}/.pi/agent" \
		MCP_CONFIG_FILE="${HOME_DIR}/.config/mcp/mcp.json" \
		bash "${REPO}/bin/dotfiles" sync --auto --yes 2>&1
}

# 1. System-only change backfills the repo.
printf '[user]\n\tname = System\n' >"${HOME_DIR}/.gitconfig"
out="$(run_sync)" || fail "case 1 exited non-zero: ${out}"
[[ "$(cat "${REPO}/config/git/.gitconfig")" == *"System"* ]] || fail "case 1 did not backfill repo"
git -C "$REPO" add config && git -C "$REPO" -c user.email=t@t -c user.name=t commit -qm "chore: sync"
pass "system-only change backfills repo"

# 2. Repo-only change (uncommitted) deploys to system.
printf 'repo = 1\n' >"${REPO}/config/terminal/starship.toml"
out="$(run_sync)" || fail "case 2 exited non-zero: ${out}"
[[ "$(cat "${HOME_DIR}/.config/starship.toml")" == "repo = 1" ]] || fail "case 2 did not deploy to system"
git -C "$REPO" add config && git -C "$REPO" -c user.email=t@t -c user.name=t commit -qm "chore: sync"
pass "repo-only change deploys to system"

# 3. Conflict: both sides changed differently. Nothing is written, exit is 1.
printf 'repo-mine = 1\n' >"${REPO}/config/terminal/.hyper.js"
printf 'system-mine = 1\n' >"${HOME_DIR}/.hyper.js"
set +e
out="$(run_sync)"
rc=$?
set -e
((rc == 1)) || fail "case 3 expected exit 1, got ${rc}: ${out}"
[[ "$out" == *"Conflict"* ]] || fail "case 3 did not report conflict: ${out}"
[[ "$(cat "${REPO}/config/terminal/.hyper.js")" == "repo-mine = 1" ]] || fail "case 3 overwrote repo"
[[ "$(cat "${HOME_DIR}/.hyper.js")" == "system-mine = 1" ]] || fail "case 3 overwrote system"
git -C "$REPO" checkout -q -- config/terminal/.hyper.js
pass "conflict is reported and neither side is overwritten"

# 4. Nothing differs: exit 0.
cp "${REPO}/config/terminal/.hyper.js" "${HOME_DIR}/.hyper.js"
out="$(run_sync)" || fail "case 4 exited non-zero: ${out}"
[[ "$out" == *"Nothing to sync."* ]] || fail "case 4 reported changes: ${out}"
pass "in-sync tree reports nothing to sync"

echo "All ${PASS_COUNT} tests passed."
