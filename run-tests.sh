#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-/workspace/bin/release/crush-run}"
CRUSH_PKG="${CRUSH_PKG:-/workspace/bin/release/crush-pkg}"

CAPS="$("$CRUSH_RUN" caps "$ROOT/src/strx.crush")"
if echo "$CAPS" | grep -qE "needs these grants to run:"; then
    echo "FAIL: strx.crush must require zero capabilities"
    exit 1
fi
echo "OK: strx.crush requires zero capabilities"
"$CRUSH_RUN" run -L "$ROOT/src" --max-steps 50000000 "$ROOT/tests/test_strx.crush" < /dev/null
(cd "$ROOT" && "$CRUSH_PKG" check)
