#!/bin/bash

set -euo pipefail

cd "${0%/*}/../packages/authpass_cloud_backend"
dart pub get --enforce-lockfile

mkdir -p coverage
raw=$(mktemp -d coverage/raw.XXXXXXXX)
trap 'rm -rf -- "$raw"' EXIT

# Keep partial coverage for diagnosis without letting a formatter hide a failure.
status=0
dart test --coverage "$raw" || status=$?
dart run coverage:format_coverage -i "$raw" -l --report-on lib --report-on test \
  --base-directory ../.. > coverage/lcov.info
test -s coverage/lcov.info
exit "$status"
