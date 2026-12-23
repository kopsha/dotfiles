#!/usr/bin/env bash
set -eu

cd "$(dirname "$0")"
export GIT_CONFIG_GLOBAL="$PWD/git/.gitconfig"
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
    local before
    before=$(git rev-parse refs/heads/topic)
    if git close-branch; then
        echo "Unexpected success for $1" >&2
        exit 1
    fi
    test "$(git branch --show-current)" = "$2"
    test "$(git rev-parse refs/heads/topic)" = "$before"
}

git branch topic
expect_failure "default branch" stable/main
git switch -q --detach
expect_failure "detached HEAD" ""
git switch -q topic

echo edit >> file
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
git branch -m stable/main renamed
expect_failure "failed switch" topic
git branch -m renamed stable/main
git branch --unset-upstream stable/main
expect_failure "failed pull" stable/main
git branch --set-upstream-to=origin/stable/main stable/main

git switch -q topic
git commit -qm change --allow-empty
git push -qu origin topic
expect_failure "pushed but unmerged topic" stable/main

echo "Testing successful fast-forward and deletion"
git switch -q topic
tip=$(git rev-parse HEAD)
git push -q origin HEAD:refs/heads/stable/main
git close-branch
test "$(git branch --show-current)" = stable/main
test "$(git rev-parse HEAD)" = "$tip"
if git show-ref --verify --quiet refs/heads/topic; then
    echo "Merged topic still exists" >&2
    exit 1
fi

git switch -qc topic
echo change >> file
git commit -qam "topic change"
git push -qu origin topic
git switch -q stable/main
git merge --squash -q topic
git commit -qm "squashed change"
git push -q origin stable/main
git switch -q topic
expect_failure "squash-merged topic" stable/main
