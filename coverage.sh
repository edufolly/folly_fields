#!/bin/sh
# Runs the tests with coverage and opens the HTML report.
# Needs lcov (genhtml). Uses the flutter on the PATH; set FLUTTER to override
# it, e.g. FLUTTER="fvm flutter" ./coverage.sh

set -e

FLUTTER="${FLUTTER:-flutter}"

rm -rf coverage

$FLUTTER test --coverage \
  -r github \
  -j "$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"

genhtml coverage/lcov.info \
  --output-directory coverage/html \
  --title "Folly Fields" \
  --show-details

REPORT=coverage/html/index.html

if command -v xdg-open > /dev/null; then
  xdg-open "$REPORT" > /dev/null 2>&1 &
elif command -v open > /dev/null; then
  open "$REPORT"
else
  echo "Coverage report: $REPORT"
fi
