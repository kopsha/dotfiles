#!/usr/bin/env bash
set -eu

cd "$(dirname "$0")"
export GIT_CONFIG_GLOBAL="$PWD/.gitconfig"
export GIT_CONFIG_NOSYSTEM=1
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT

cd "$test_dir"
git init -q --bare -b stable/main origin.git
git init -q -b stable/main repo
cd repo
git remote add origin ../origin.git
echo base > file
git add file
git commit -qm base
git push -qu origin stable/main

expect_failure() {
    echo "Testing $1"
    shift
    local before
    before=$(git branch --format='%(HEAD) %(refname) %(objectname)')
    if git open-branch "$@"; then
        echo "Unexpected success" >&2
        exit 1
    fi
    test "$(git branch --format='%(HEAD) %(refname) %(objectname)')" = "$before"
}

# Leave the local default branch one commit behind so an early pull is visible.
git switch -qc update
git commit -qm update --allow-empty
git push -q origin HEAD:refs/heads/stable/main
expect_failure "non-default branch" topic
git switch -q --detach
expect_failure "detached HEAD" topic
git switch -q stable/main

expect_failure "missing name"
expect_failure "empty name" ""
expect_failure "extra argument" topic HEAD
expect_failure "embedded start point" "topic HEAD~1"
expect_failure "invalid name" "bad..name"
expect_failure "previous checkout shorthand" "@{-1}"

echo change >> file
expect_failure "unstaged changes" topic
git add file
expect_failure "staged changes" topic
git restore --staged --worktree file
touch untracked
expect_failure "untracked file" topic
rm untracked

git remote rename origin offline
expect_failure "missing origin" topic
git remote rename offline origin
git -C ../origin.git symbolic-ref HEAD refs/heads/missing
expect_failure "unresolved remote HEAD" topic
git -C ../origin.git symbolic-ref HEAD refs/heads/stable/main
git branch --unset-upstream stable/main
expect_failure "failed pull" topic
git branch --set-upstream-to=origin/stable/main stable/main

echo "Testing creation at the updated default branch tip"
git open-branch feature/topic
test "$(git branch --show-current)" = feature/topic
test "$(git rev-parse stable/main)" = "$(git rev-parse update)"
test "$(git rev-parse HEAD)" = "$(git rev-parse update)"
