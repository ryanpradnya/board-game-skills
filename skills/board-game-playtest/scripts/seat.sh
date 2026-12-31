#!/bin/bash
# Starts one blind player and returns when that player is done.
# usage: bash seat.sh <table-folder> <seat-name> <assignment>
# The player runs in safe mode in its own folder: no project instructions, no memory,
# no skills, and no command except play.sh. PLAYTEST_MODEL picks the model.
set -euo pipefail

[ $# -eq 3 ] || { echo "usage: bash seat.sh <table-folder> <seat-name> <assignment>" >&2; exit 2; }
SKILL="$(cd "$(dirname "$0")/.." && pwd)"
PLAY="$SKILL/scripts/play.sh"
SEAT_DIR="$1/$2"

[ ! -e "$SEAT_DIR/.seat" ] || { echo "seat.sh: $SEAT_DIR was used before. A player is blind only once: take a new folder." >&2; exit 2; }
mkdir -p "$SEAT_DIR"; cd "$SEAT_DIR"; touch .seat
trap 'bash "$PLAY" stop >/dev/null 2>&1 || true' EXIT

brief="$(sed "s|{PLAY}|bash $PLAY|g" "$SKILL/player.md")"
claude -p "$brief

## Your assignment

You are seat $2.
$3" \
  --model "${PLAYTEST_MODEL:-sonnet}" --safe-mode --permission-mode dontAsk \
  --tools "Bash,Read,Write,Edit" \
  --allowedTools "Bash(bash $PLAY *)" "Read(./**)" "Edit(./**)" \
  >result.md 2>errors.log </dev/null
cat result.md
