#!/usr/bin/env bash
#
# test.sh -- run all of the book's code under one Scheme system and report.
#
#   bash entrypoint/test.sh [chez|gambit]        (default: chez)
#
# Which tree it runs is the init files' choice, from the environment variable
# EOPL_TREE: the copy in src/ and tests/ (the default), or the authors' files
# as imported with EOPL_TREE=upstream.
#
# Each group runs in a process of its own (<system>/run-group.scm), so a group
# that stops with an error does not take the others with it. Three kinds of
# group:
#
#   test...     a group of all-tests.scm: chapter files plus their
#               tests in the book's test harness. The book's driver ends by
#               printing "no bugs found" whatever happened, so the verdict
#               comes from the harness's own lines: the group passes when its
#               process exits 0, the harness compared at least one answer
#               ("correct" or "incorrect" on a line of its own), and it
#               printed no "incorrect" line.
#   output      a group whose answers the harness cannot judge: it passes
#               when its whole output is the recorded one, <group>.txt in the
#               tree's folder of expected output (the same under both
#               systems). test7-6: the logic-programming examples of section
#               7.6 print their answers and the book gives nothing to compare
#               them with. test3-9: the statement language prints its results
#               and its run returns #t whatever was printed.
#   check...    a group of tests/added-groups.scm: checks this repository
#               wrote, as Scheme expressions (tests/check.scm). They print the
#               harness's lines and are judged like a test... group. The
#               copy only.
#   load:FILE   in the authors' tree, a file all-tests.scm does not cover
#               (chapters 1 and 2, and 8-5.scm, whose entries run and test-all
#               compare nothing). It passes when it loads without an error.
#               2-3-4.scm is loaded after 2-3-2.scm, whose list-find-position
#               it uses. The copy has check... groups for these files.
#
# The report has one line per group. "tests" counts the tests the harness
# started; "compared" those whose answer it compared with the expected one;
# "skipped" those the suite marks not to run; "errors" those, among the
# compared, whose expected answer is only that some error is reported.
#
# Run from the repository root (the Makefile does). Logs: $TEST_LOG_DIR, one
# file per group (default: a fresh temporary directory, named at the end).
set -uo pipefail

system="${1:-chez}"
# run_group GROUP: run one group under the chosen system, output on stdout.
case "$system" in
    chez)
        run_group() { scheme --script chez/run-group.scm "$1"; }
        ;;
    gambit)
        # gsi takes further arguments as files to load, so the group travels in
        # the environment.
        run_group() { EOPL_GROUP="$1" gsi gambit/run-group.scm; }
        ;;
    *)
        echo "usage: test.sh [chez|gambit]" >&2
        exit 2
        ;;
esac

# The groups of all-tests.scm's do-all-tests, in its order. The files it leaves
# out (chapters 1 and 2, 8-5.scm) are only loaded in the authors' tree; the copy
# has checks of them, with the other groups of tests/added-groups.scm.
harness_groups=(
    test3-5 test3-6-1 test3-6-2 test3-6-3 test3-7 test3-8-1 test3-8-2 test3-8-3 test3-9
    test4-2 test4-3 test4-4
    test5-1 test5-2 test5-3 test5-4
    test6
    test7-1 test7-2a test7-2b test7-3 test7-4 test7-5 test7-6
    test8-4 test8-4danvy test8-5print test8-5set
)
if [ "${EOPL_TREE:-copy}" = upstream ]; then
    groups=(
        load:1.scm
        load:2-2-1.scm load:2-2-2.scm load:2-3-2.scm load:2-3-3.scm load:2-3-2.scm,2-3-4.scm load:2-4.scm
        load:2-unify.scm
        "${harness_groups[@]}"
        load:8-5.scm
    )
else
    groups=(
        check-harness check-define-datatype
        check-1 check-2-2 check-2-3 check-2-3-4 check-2-4
        "${harness_groups[@]}"
        check-fresh-type-4-3 check-fresh-type-4-4 check-7-3 check-7-6 check-8-5
    )
fi
# Recorded output, per tree: the copy's changes can change what a group prints.
if [ "${EOPL_TREE:-copy}" = upstream ]; then
    expected_output=expected-output/upstream
else
    expected_output=expected-output/copy
fi

log_dir="${TEST_LOG_DIR:-$(mktemp -d)}"
mkdir -p "$log_dir"

status=0
total=0
total_compared=0
total_skipped=0
total_errors=0
printf '%-28s %5s %8s %7s %6s %9s  %s\n' group tests compared skipped errors incorrect result
for group in "${groups[@]}"; do
    log="$log_dir/${group//[:,]/_}.log"
    run_group "$group" >"$log" 2>&1 </dev/null
    exit_code=$?
    tests="$(grep -c '^test: ' "$log")"
    incorrect="$(grep -c '^incorrect$' "$log")"
    compared="$(grep -c -e '^correct$' -e '^incorrect$' "$log")"
    skipped="$(grep -c '^test skipped$' "$log")"
    errors="$(grep -c '^correct outcome: error$' "$log")"
    total=$((total + tests))
    total_compared=$((total_compared + compared))
    total_skipped=$((total_skipped + skipped))
    total_errors=$((total_errors + errors))
    if [ "$exit_code" -ne 0 ]; then
        result="FAIL (stopped with an error, exit $exit_code)"
    elif [ "${group#load:}" != "$group" ]; then
        result="pass (loads)"
    elif [ -f "$expected_output/$group.txt" ]; then
        if cmp -s "$log" "$expected_output/$group.txt"; then
            result="pass (output as recorded)"
        else
            result="FAIL (output differs from $expected_output/$group.txt)"
        fi
    elif [ "$compared" -eq 0 ]; then
        result="FAIL (compared no answer)"
    elif [ "$incorrect" -ne 0 ]; then
        result="FAIL"
    else
        result="pass"
    fi
    case "$result" in FAIL*) status=1 ;; *) ;; esac
    printf '%-28s %5s %8s %7s %6s %9s  %s\n' \
        "$group" "$tests" "$compared" "$skipped" "$errors" "$incorrect" "$result"
done
echo "$system, ${EOPL_TREE:-copy} tree: $total tests in ${#groups[@]} groups:" \
    "$total_compared compared ($total_errors of them expect only an error), $total_skipped skipped;" \
    "logs in $log_dir"
exit $status
