#!/usr/bin/env bash
# Pull each Git repository directly under a directory and summarize the results.

usage() {
    printf 'Usage: %s [--discard-changes] [root-directory]\n' "${0##*/}"
    printf 'Pull each immediate child Git repository (default: current directory).\n'
    printf 'On failure, stash changes and retry; --discard-changes discards them instead.\n'
}

root=.
root_set=false
discard=false
while (( $# )); do
    case $1 in
        -h|--help) usage; exit 0 ;;
        --discard-changes) discard=true ;;
        --)
            shift
            if (( $# != 1 )) || $root_set; then usage >&2; exit 2; fi
            root=$1
            root_set=true
            break
            ;;
        -* ) usage >&2; exit 2 ;;
        *)
            if $root_set; then usage >&2; exit 2; fi
            root=$1
            root_set=true
            ;;
    esac
    shift
done

if [[ ! -d $root ]] || ! root=$(cd -- "$root" && pwd -P); then
    printf 'Error: root directory does not exist or is inaccessible.\n' >&2
    exit 2
fi

if ! command -v git >/dev/null 2>&1; then
    printf 'Error: git is not installed or not on PATH.\n' >&2
    exit 2
fi

pulled=()
skipped=()
failed=()
stash_attempts=()
discard_attempts=()

retry_pull() {
    local dir=$1 before after current pull_ok=true

    if $discard; then
        discard_attempts+=("$dir")
        printf 'Discarding tracked and untracked changes in %s, then retrying.\n' "$dir"
        git -C "$dir" reset --hard HEAD &&
            git -C "$dir" clean -fd &&
            git -C "$dir" pull
        return $?
    fi

    stash_attempts+=("$dir")
    printf 'Stashing changes in %s, then retrying.\n' "$dir"
    before=$(git -C "$dir" rev-parse -q --verify refs/stash 2>/dev/null || true)
    if ! git -C "$dir" stash push --include-untracked -m "Get-PullFromGH automatic stash"; then
        printf 'Could not stash changes in %s; skipping retry.\n' "$dir" >&2
        return 1
    fi
    after=$(git -C "$dir" rev-parse -q --verify refs/stash 2>/dev/null || true)

    git -C "$dir" pull || pull_ok=false
    if [[ -n $after && $after != "$before" ]]; then
        if ! git -C "$dir" stash apply --index "$after"; then
            printf 'Could not restore stash %s in %s; it has been retained.\n' "$after" "$dir" >&2
            return 1
        fi
        current=$(git -C "$dir" rev-parse -q --verify refs/stash 2>/dev/null || true)
        if [[ $current == "$after" ]]; then
            if ! git -C "$dir" stash drop 'stash@{0}'; then
                printf 'Restored stash could not be dropped in %s.\n' "$dir" >&2
                return 1
            fi
        else
            printf 'Restored stash retained because the stash list changed in %s.\n' "$dir" >&2
        fi
    fi
    $pull_ok
}

for dir in "$root"/* "$root"/.[!.]* "$root"/..?*; do
    [[ -d $dir && ${dir##*/} != .git ]] || continue

    # Checking for a local .git prevents Git from finding a parent repository.
    if [[ ! -e $dir/.git ]] || [[ $(git -C "$dir" rev-parse --is-inside-work-tree 2>/dev/null) != true ]]; then
        printf '\nSkipping non-repository: %s\n' "$dir"
        skipped+=("$dir")
        continue
    fi

    printf '\nPulling: %s\n' "$dir"
    if git -C "$dir" pull || retry_pull "$dir"; then
        pulled+=("$dir")
    else
        failed+=("$dir")
    fi
done

printf '\nSummary: %d pulled, %d skipped, %d failed\n' \
    "${#pulled[@]}" "${#skipped[@]}" "${#failed[@]}"
for dir in "${pulled[@]}"; do printf '  Pulled:  %s\n' "$dir"; done
for dir in "${skipped[@]}"; do printf '  Skipped: %s\n' "$dir"; done
for dir in "${failed[@]}"; do printf '  Failed:  %s\n' "$dir"; done
for dir in "${stash_attempts[@]}"; do printf '  Stash recovery attempted:   %s\n' "$dir"; done
for dir in "${discard_attempts[@]}"; do printf '  Discard recovery attempted: %s\n' "$dir"; done

if (( ${#failed[@]} > 0 )); then
    exit 1
fi
