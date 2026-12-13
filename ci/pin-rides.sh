#!/bin/bash
# pin-rides.sh BASE HEAD: fails if a non-merge commit in BASE..HEAD moves only the flexkernels pointer, which moves in
# the commit that needs the new kernel or the next; FlexKernels CI's own pin commits, subject
# `chore(flexkernels): pin FlexKernels <sha7>` with sha7 the new pointer's, pass. BASE off HEAD's history (a new branch,
# a force push): main's merge base, so a force push to main itself checks an empty range
base=$1
if ! git merge-base --is-ancestor "$base" "$2" 2>/dev/null; then base=$(git merge-base origin/main "$2"); fi
status=0
for c in $(git rev-list --no-merges "$base..$2"); do
    [ "$(git diff-tree --root -r --no-commit-id --name-only "$c")" = flexkernels ] || continue
    pin=$(git rev-parse "$c:flexkernels")
    [ "$(git log -1 --format=%s "$c")" = "chore(flexkernels): pin FlexKernels ${pin::7}" ] && continue
    echo "$c moves the flexkernels pointer alone" >&2; status=1
done
exit $status
