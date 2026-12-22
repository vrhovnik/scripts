#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
script="$script_dir/Get-PullFromGH.sh"
temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT

export HOME="$temp_dir/home" GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0
mkdir -p "$HOME" "$temp_dir/repos/plain folder" "$temp_dir/seed"
root="$temp_dir/repos"

git init -q --bare "$temp_dir/remote.git"
git -C "$temp_dir/seed" init -q -b main
git -C "$temp_dir/seed" config user.name "Test User"
git -C "$temp_dir/seed" config user.email "test@example.com"
printf 'initial\n' > "$temp_dir/seed/file"
git -C "$temp_dir/seed" add file
git -C "$temp_dir/seed" commit -qm initial
git -C "$temp_dir/seed" remote add origin "$temp_dir/remote.git"
git -C "$temp_dir/seed" push -q -u origin main
git -C "$temp_dir/remote.git" symbolic-ref HEAD refs/heads/main
git clone -q "$temp_dir/remote.git" "$root/repo with spaces"
git -C "$root/repo with spaces" worktree add -q -b feature "$root/.linked-worktree" origin/main
git -C "$root/.linked-worktree" config branch.feature.remote origin
git -C "$root/.linked-worktree" config branch.feature.merge refs/heads/main
git -C "$root" init -q
git -C "$root" init -q "failed repo"

printf 'updated\n' > "$temp_dir/seed/file"
git -C "$temp_dir/seed" commit -qam update
git -C "$temp_dir/seed" push -q

set +e
output=$(bash "$script" "$root" 2>&1)
status=$?
set -e
[[ $status -eq 1 ]]
[[ $output == *'Summary: 2 pulled, 1 skipped, 1 failed'* ]]
[[ $output == *"Skipped: $root/plain folder"* ]]
[[ $output == *"Failed:  $root/failed repo"* ]]
[[ $(<"$root/repo with spaces/file") == updated ]]
[[ $(<"$root/.linked-worktree/file") == updated ]]

# Exercise a failed pull that can be retried after stashing staged and untracked changes.
seq 1 12 > "$temp_dir/seed/file"
git -C "$temp_dir/seed" commit -qam prepare
git -C "$temp_dir/seed" push -q
mkdir "$temp_dir/retry"
git clone -q "$temp_dir/remote.git" "$temp_dir/retry/repo"
retry_repo="$temp_dir/retry/repo"
printf 'older stash\n' > "$retry_repo/old-untracked"
git -C "$retry_repo" stash push -qu -m older
old_stash=$(git -C "$retry_repo" rev-parse refs/stash)
{ seq 1 11; printf 'local\n'; } > "$retry_repo/file"
git -C "$retry_repo" add file
printf 'untracked\n' > "$retry_repo/untracked"
{ printf 'upstream\n'; seq 2 12; } > "$temp_dir/seed/file"
git -C "$temp_dir/seed" commit -qam upstream
git -C "$temp_dir/seed" push -q
output=$(bash "$script" "$temp_dir/retry" 2>&1)
[[ $output == *'Stashing changes'* ]]
[[ $output == *'Summary: 1 pulled, 0 skipped, 0 failed'* ]]
[[ $output == *"Stash recovery attempted:   $retry_repo"* ]]
[[ $(head -n 1 "$retry_repo/file") == upstream ]]
[[ $(tail -n 1 "$retry_repo/file") == local ]]
[[ $(<"$retry_repo/untracked") == untracked ]]
[[ $(git -C "$retry_repo" diff --cached --name-only) == file ]]
[[ $(git -C "$retry_repo" rev-parse refs/stash) == "$old_stash" ]]

# The explicit discard switch resets tracked changes and removes untracked files.
mkdir "$temp_dir/discard"
git clone -q "$temp_dir/remote.git" "$temp_dir/discard/repo"
discard_repo="$temp_dir/discard/repo"
printf 'local change\n' > "$discard_repo/file"
printf 'untracked\n' > "$discard_repo/untracked"
printf 'new upstream\n' > "$temp_dir/seed/file"
git -C "$temp_dir/seed" commit -qam "new upstream"
git -C "$temp_dir/seed" push -q
output=$(bash "$script" --discard-changes "$temp_dir/discard" 2>&1)
[[ $output == *'Discarding tracked and untracked changes'* ]]
[[ $output == *'Summary: 1 pulled, 0 skipped, 0 failed'* ]]
[[ $output == *"Discard recovery attempted: $discard_repo"* ]]
[[ $(<"$discard_repo/file") == 'new upstream' ]]
[[ ! -e $discard_repo/untracked ]]

# A retry that still fails must restore the local changes and report failure.
mkdir "$temp_dir/no-remote"
git -C "$temp_dir/no-remote" init -q repo
no_remote="$temp_dir/no-remote/repo"
git -C "$no_remote" config user.name "Test User"
git -C "$no_remote" config user.email "test@example.com"
printf 'original\n' > "$no_remote/file"
git -C "$no_remote" add file
git -C "$no_remote" commit -qm initial
printf 'local\n' > "$no_remote/file"
printf 'untracked\n' > "$no_remote/untracked"
set +e
output=$(bash "$script" "$temp_dir/no-remote" 2>&1)
status=$?
set -e
[[ $status -eq 1 ]]
[[ $output == *'Summary: 0 pulled, 0 skipped, 1 failed'* ]]
[[ $(<"$no_remote/file") == local ]]
[[ $(<"$no_remote/untracked") == untracked ]]

# A conflicting stash restoration must retain the stash and report failure.
mkdir "$temp_dir/conflict"
git clone -q "$temp_dir/remote.git" "$temp_dir/conflict/repo"
conflict_repo="$temp_dir/conflict/repo"
printf 'local conflict\n' > "$conflict_repo/file"
printf 'remote conflict\n' > "$temp_dir/seed/file"
git -C "$temp_dir/seed" commit -qam conflict
git -C "$temp_dir/seed" push -q
set +e
output=$(bash "$script" "$temp_dir/conflict" 2>&1)
status=$?
set -e
[[ $status -eq 1 ]]
[[ $output == *'Could not restore stash'* ]]
[[ $output == *'Summary: 0 pulled, 0 skipped, 1 failed'* ]]
git -C "$conflict_repo" rev-parse -q --verify refs/stash >/dev/null

mkdir "$temp_dir/empty"
output=$(cd "$temp_dir/empty" && bash "$script")
[[ $output == *'Summary: 0 pulled, 0 skipped, 0 failed'* ]]
if bash "$script" "$temp_dir/missing" >/dev/null 2>&1; then
    printf 'Expected an invalid root to fail.\n' >&2
    exit 1
fi
if bash "$script" "$root" extra >/dev/null 2>&1; then
    printf 'Expected extra arguments to fail.\n' >&2
    exit 1
fi

printf 'Get-PullFromGH.sh tests passed.\n'
