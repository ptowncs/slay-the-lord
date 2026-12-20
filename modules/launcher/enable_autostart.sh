#!/usr/bin/env bash
# Register this repository with the current user's labwc desktop autostart.
# Run as the normal desktop user, NOT with sudo:
#   bash modules/launcher/enable_autostart.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
START_SCRIPT="$ROOT/start_game.sh"
if [[ ! -f "$START_SCRIPT" ]]; then
    echo "Cannot find start_game.sh in project root: $ROOT" >&2
    exit 1
fi

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
AUTOSTART_DIR="$CONFIG_HOME/labwc"
AUTOSTART_FILE="$AUTOSTART_DIR/autostart"
LOG_DIR="$STATE_HOME"
LOG_FILE="$LOG_DIR/slay-the-lord.log"

mkdir -p "$AUTOSTART_DIR" "$LOG_DIR"
touch "$AUTOSTART_FILE"

# Remove the old one-line entry created during the earlier advanced_cs setup,
# as well as any block installed by this script. Preserve other labwc entries.
TMP_FILE="$(mktemp "$AUTOSTART_FILE.XXXXXX")"
awk '
    /^# SLAY_THE_LORD_AUTOSTART$/ { skip_next = 1; next }
    skip_next { skip_next = 0; next }
    /^# BEGIN SLAY_THE_LORD_AUTOSTART$/ { in_block = 1; next }
    /^# END SLAY_THE_LORD_AUTOSTART$/ { in_block = 0; next }
    !in_block { print }
' "$AUTOSTART_FILE" > "$TMP_FILE"

# Bash %q quoting produces a shell-safe path, including paths containing spaces.
printf -v ROOT_Q '%q' "$ROOT"
printf -v START_Q '%q' "$START_SCRIPT"
printf -v LOG_Q '%q' "$LOG_FILE"
{
    cat "$TMP_FILE"
    printf '\n# BEGIN SLAY_THE_LORD_AUTOSTART\n'
    printf '(cd %s && /usr/bin/env bash %s --no-buttons >> %s 2>&1) &\n' "$ROOT_Q" "$START_Q" "$LOG_Q"
    printf '# END SLAY_THE_LORD_AUTOSTART\n'
} > "$AUTOSTART_FILE"
rm -f "$TMP_FILE"
chmod +x "$AUTOSTART_FILE"

printf 'Slay the Lord autostart configured.\n'
printf 'Project: %s\n' "$ROOT"
printf 'Autostart: %s\n' "$AUTOSTART_FILE"
printf 'Log: %s\n' "$LOG_FILE"
printf 'This takes effect at the next graphical desktop login/reboot.\n'
printf 'GPIO controls are intentionally disabled in this known-working startup ( --no-buttons ).\n'
