#!/usr/bin/env bash
# Friendly one-command starter. Run this from the Raspberry Pi desktop.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
exec python3 "$ROOT/modules/launcher/launcher.py" "$@"
