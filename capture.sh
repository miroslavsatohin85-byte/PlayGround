#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to omgithub-runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR outside the project source}"

# Do not let evidence contaminate the source tree or the built static directory.
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
CAPTURE_DIR="$(/usr/bin/time -p realpath "$CAPTURE_DIR")"
case "$CAPTURE_DIR/" in
  "$PROJECT_DIR/"*) echo 'CAPTURE_DIR must be outside the project.' >&2; exit 1 ;;
esac
export CAPTURE_DIR
export CAPTURE_READY_SELECTOR='canvas'
export CAPTURE_STRICT=1
cd "$PROJECT_DIR"

# The runtime opens CAPTURE_URL as-is, waits for the canvas/fonts, saves both PNGs,
# and closes the browser it launched. It reserves status 75 for transient browser/network failures.
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
