#!/usr/bin/env bash
# Usage: scripts/check.sh <kotlinVersion> <expect: pass|fail> <gradle task...>
set -u
cd "$(dirname "$0")/.."

if [ "$#" -lt 3 ]; then
  echo "Usage: $0 <kotlinVersion> <pass|fail> <gradle task...>" >&2
  exit 2
fi

version="$1"
expect="$2"
shift 2

case "$expect" in
  pass|fail) ;;
  *) echo "expect must be 'pass' or 'fail', got '$expect'" >&2; exit 2 ;;
esac

mkdir -p logs
task_name="$(printf '%s' "$1" | sed 's/[^A-Za-z0-9._-]/_/g')"
log="logs/${version}-${task_name}.log"

./gradlew -PkotlinVersion="$version" "$@" --console=plain --no-daemon 2>&1 | tee "$log"
code="${PIPESTATUS[0]}"
echo "Gradle exit code: $code"

expected_line="Error: SKIE 0.10.16 does not support Kotlin ${version}."  # substring; the log line is prefixed with "> "

if [ "$expect" = "pass" ]; then
  if [ "$code" -eq 0 ]; then
    echo "ASSERTION OK: expected pass, exit code 0"
    exit 0
  fi
  echo "ASSERTION FAILED: expected pass but exit code was $code"
  exit 1
fi

if [ "$code" -eq 0 ]; then
  echo "ASSERTION FAILED: expected failure but exit code was 0"
  exit 1
fi
if grep -Fq "$expected_line" "$log"; then
  echo "ASSERTION OK: expected failure with message: $expected_line"
  exit 0
fi
echo "ASSERTION FAILED: log does not contain message: $expected_line"
exit 1
