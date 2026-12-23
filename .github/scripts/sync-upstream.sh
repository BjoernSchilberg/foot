#!/usr/bin/env bash
# Keep this repository in sync with foot upstream (Codeberg).
#
# 1. Mirror upstream's master branch (as branch "upstream") and all tags.
# 2. If upstream has a release tag newer than the newest release merged
#    into $BASE, merge it into a new branch "update/<tag>" and push it.
#    The calling workflow then builds, tests and opens a pull request.
# 3. If the merge conflicts, open an issue (once) and fail the run.
#
# Outputs (in $GITHUB_OUTPUT): branch, tag, current. Empty branch means
# there is nothing to do.
set -euo pipefail

UPSTREAM=${UPSTREAM:-https://codeberg.org/dnkl/foot.git}
BASE=${BASE:-master}
REMOTE=${REMOTE:-origin}

output() {
    echo "$1=$2" >>"${GITHUB_OUTPUT:-/dev/null}"
}

newest_release() {
    grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1
}

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

git fetch --quiet "$UPSTREAM" \
    "+refs/heads/master:refs/remotes/upstream/master" \
    "+refs/tags/*:refs/tags/*"
git fetch --quiet "$REMOTE" "+refs/heads/$BASE:refs/remotes/$REMOTE/$BASE"

git push --quiet "$REMOTE" "refs/remotes/upstream/master:refs/heads/upstream"
git push --quiet "$REMOTE" --tags

latest=$(git tag -l | newest_release)
current=$(git tag -l --merged "$REMOTE/$BASE" | newest_release)
echo "Newest upstream release: $latest; merged into $BASE: $current"

if [ "$latest" = "$current" ]; then
    echo "Up to date."
    exit 0
fi

branch="update/$latest"
if git ls-remote --exit-code --heads "$REMOTE" "$branch" >/dev/null; then
    # A pull request in any state (open, closed or merged) means this
    # release has been handled. Without one, an earlier run pushed the
    # branch but did not get to open the pull request (cancelled,
    # failed job, gh error): resume with testing and the pull request.
    prs=$(gh pr list --head "$branch" --state all --json number --jq 'length')
    if [ "$prs" != "0" ]; then
        echo "Branch $branch already has a pull request; nothing to do."
        exit 0
    fi
    echo "Branch $branch exists without a pull request; resuming."
    output branch "$branch"
    output tag "$latest"
    output current "$current"
    exit 0
fi

git checkout --quiet -B "$branch" "$REMOTE/$BASE"
if git merge --quiet --no-edit -m "Merge foot $latest" "$latest"; then
    git push --quiet "$REMOTE" "$branch"
    output branch "$branch"
    output tag "$latest"
    output current "$current"
    echo "Pushed $branch."
    exit 0
fi

conflicts=$(git diff --name-only --diff-filter=U)
git merge --abort

title="Merging foot $latest failed"
echo "$title. Conflicting files:"
echo "$conflicts"

existing=$(gh issue list --state open --search "\"$title\" in:title" \
    --json number --jq '.[0].number // empty')
if [ -z "$existing" ]; then
    gh issue create --title "$title" --body "$(cat <<EOF
The scheduled upstream sync could not merge foot $latest into \`$BASE\`
(currently based on $current).

Conflicting files:

\`\`\`
$conflicts
\`\`\`

Resolve locally:

\`\`\`sh
git fetch origin --tags
git switch -c $branch origin/$BASE
git merge $latest
# fix conflicts, build, test
git push -u origin $branch
\`\`\`

Then open a pull request against \`$BASE\`.
EOF
)"
fi
exit 1
