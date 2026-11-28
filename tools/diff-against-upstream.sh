#!/usr/bin/env bash
#
# diff-against-upstream.sh -- say how the copy differs from the authors' files.
#
#   bash tools/diff-against-upstream.sh           one line per file of src/ and tests/
#   bash tools/diff-against-upstream.sh -u        the same, then a unified diff of each changed file
#
# upstream/ holds the authors' files as imported; src/ and tests/ hold the
# copy this repository edits. Each file of the copy is "same" as its original,
# "changed", or "new" (no original of that name); a Scheme file of upstream/
# with no file of its name in the copy is "absent" (the authors' init files,
# which were not copied, are left out). A report, not a check: it exits 0
# whatever it finds. Run from anywhere; it works from the repository
# root. tasks/reference/changes-from-upstream.md gives the reason for each
# change.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

show_diffs=0
[ "${1:-}" = "-u" ] && show_diffs=1

same=0
changed=()
new=0
for file in src/* tests/*; do
    [ -f "$file" ] || continue
    original="upstream/$(basename "$file")"
    if [ ! -f "$original" ]; then
        printf 'new      %s\n' "$file"
        new=$((new + 1))
    elif cmp -s "$file" "$original"; then
        printf 'same     %s\n' "$file"
        same=$((same + 1))
    else
        printf 'changed  %s\n' "$file"
        changed+=("$file")
    fi
done
absent=0
for original in upstream/*.scm; do
    name="$(basename "$original")"
    case "$name" in *-init.scm) continue ;; *) ;; esac
    if [ ! -f "src/$name" ] && [ ! -f "tests/$name" ]; then
        printf 'absent   %s\n' "$original"
        absent=$((absent + 1))
    fi
done
echo "$same same, ${#changed[@]} changed, $new new, $absent absent"

if [ "$show_diffs" -eq 1 ]; then
    for file in "${changed[@]}"; do
        diff -u "upstream/$(basename "$file")" "$file"
    done
fi
exit 0
