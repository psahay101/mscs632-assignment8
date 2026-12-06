#!/usr/bin/env bash
# Runs every check for the family tree:
#   1. family.pl loads with no warnings;
#   2. the plunit tests in tests/test_family.pl pass;
#   3. the sample queries still print exactly expected_output.txt;
#   4. the pitfall demonstrations run.
# Run from anywhere:  tests/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

warnings=$(swipl -q -g halt family.pl 2>&1)
if [ -n "$warnings" ]; then echo "FAIL  family.pl printed warnings:"; echo "$warnings"; exit 1; fi
echo "PASS  family.pl loads with no warnings"

swipl -g run_tests -t halt tests/test_family.pl 2>&1 | tail -1
echo "PASS  plunit tests"

swipl sample_queries.pl | diff expected_output.txt -
echo "PASS  sample_queries.pl output matches expected_output.txt ($(grep -c '^?-' expected_output.txt) queries)"

swipl examples/pitfalls.pl > /dev/null
echo "PASS  examples/pitfalls.pl runs"
