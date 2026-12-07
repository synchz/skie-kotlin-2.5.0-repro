#!/usr/bin/env bash
# Asserts the outcomes recorded in logs/ by scripts/try.sh.
# Prints OK or FAILED per case; exits non-zero if any case fails.
set -u
cd "$(dirname "$0")/.."

fail=0

# check <log file> <expected string>...
check() {
  local log="$1"; shift
  local ok=1 s
  if [ ! -f "$log" ]; then
    echo "FAILED: $log (missing log file)"
    fail=1
    return
  fi
  for s in "$@"; do
    local flags=-qF
    case "$s" in "Gradle exit code: "*) flags=-qFx ;; esac
    if ! grep "$flags" -- "$s" "$log"; then
      echo "FAILED: $log (missing: $s)"
      ok=0
    fi
  done
  if [ "$ok" -eq 1 ]; then
    echo "OK: $log"
  else
    fail=1
  fi
}

check "logs/try-2.5.0-shared_tasks_all.log" \
  "Gradle exit code: 1" \
  "Error: SKIE 0.10.16 does not support Kotlin 2.5.0."

check "logs/try-2.5.0-shared_tasks_all_PuseSkie=false.log" \
  "Gradle exit code: 0" \
  "exportSwiftExportMetadataForIosArm64ApiElements"

check "logs/try-2.4.21-shared_tasks_all.log" \
  "Gradle exit code: 1" \
  "Unresolved reference 'export'"

exit "$fail"
