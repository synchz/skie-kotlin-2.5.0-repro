#!/usr/bin/env bash
# Usage: scripts/try.sh <kotlinVersion> <extra gradle args...>
# Records the Gradle output; always exits 0.
set -u
if [ $# -lt 1 ]; then
  echo "usage: $0 <kotlinVersion> <extra gradle args...>" >&2
  exit 0
fi
v="$1"; shift
cd "$(dirname "$0")/.."
mkdir -p logs
san="$(printf '%s' "$*" | tr -c 'A-Za-z0-9._=' '_' | sed 's/__*/_/g; s/^_//; s/_$//')"
log="logs/try-${v}-${san}.log"
./gradlew -PkotlinVersion="$v" "$@" --console=plain --no-daemon 2>&1 | tee "$log"
code=${PIPESTATUS[0]}
echo "Gradle exit code: $code" | tee -a "$log"
exit 0
