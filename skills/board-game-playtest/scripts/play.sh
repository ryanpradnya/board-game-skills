#!/bin/bash
# One player's hands and eyes. Run it from the seat folder: <run>/<table>/<seat>/
# Every seat gets its own browser. Commands that could show hidden game state
# (js, eval, storage, network, html) are left out on purpose.
set -uo pipefail

B="${BROWSE_BIN:-$HOME/.claude/skills/gstack/browse/dist/browse}"
SEAT_DIR="$PWD"
SEAT="$(basename "$SEAT_DIR")"
TABLE="$SEAT_DIR/../table.txt"
export BROWSE_STATE_FILE="$SEAT_DIR/.browser/browse.json"
# On a Mac, gstack turns the graphics card off, and a 3D game then shows its fallback. Players must see the real thing.
export GSTACK_DISABLE_GPU="${GSTACK_DISABLE_GPU:-off}"

die() { echo "play.sh: $*" >&2; exit 2; }
number() { [[ "$1" =~ ^[0-9]+$ ]] || die "not a whole number: $1"; }

# wait_for <regex> <seconds> <command...>: repeats the command until its output matches
wait_for() {
  local regex="$1" seconds="$2"; shift 2
  number "$seconds"
  local end=$((SECONDS + seconds)) out
  while :; do
    out="$("$@" 2>&1)"
    if grep -qiE -- "$regex" <<<"$out"; then grep -iE -- "$regex" <<<"$out" | head -5; return 0; fi
    [ "$SECONDS" -ge "$end" ] && { echo "NOT YET after ${seconds}s: $regex"; return 1; }
    sleep 2
  done
}

[ -f "$SEAT_DIR/.seat" ] || die "run this from a seat folder (no .seat file in $SEAT_DIR)"
mkdir -p "$SEAT_DIR/.browser" "$SEAT_DIR/shots"
cmd="${1:-help}"; shift || true

case "$cmd" in
  goto)
    [[ "${1:-}" =~ ^https?:// ]] || die "goto needs an http(s) address"
    "$B" goto "$1" ;;
  snapshot|text|click|fill|type|press|hover|select|scroll|wait|back|reload|url|viewport|device|tap|swipe|pinch|console|dialog-accept|dialog-dismiss)
    "$B" "$cmd" "$@" ;;
  shot)
    name="${1:-shot}"; [[ "$name" =~ ^[A-Za-z0-9_-]+$ ]] || die "shot name: letters, digits, - and _ only"
    "$B" screenshot --viewport "$SEAT_DIR/shots/$name.png" ;;
  click-at)
    number "${1:-}"; number "${2:-}"
    "$B" run-code "async (page) => { await page.mouse.move($1,$2); await page.mouse.click($1,$2) }" ;;
  drag)
    for n in "${1:-}" "${2:-}" "${3:-}" "${4:-}"; do number "$n"; done
    "$B" run-code "async (page) => { await page.mouse.move($1,$2); await page.mouse.down(); await page.mouse.move($3,$4,{steps:12}); await page.mouse.up() }" ;;
  wait-page)  wait_for "${1:?regex}" "${2:-90}" "$B" text ;;
  say)        echo "[$SEAT] $*" >>"$TABLE" ;;
  table)      cat "$TABLE" 2>/dev/null || echo "(nobody has said anything)" ;;
  wait-table) wait_for "${1:?regex}" "${2:-90}" cat "$TABLE" ;;
  stop)       "$B" stop ;;
  *) echo "commands: goto snapshot text click fill type press hover select scroll wait back reload url viewport device tap swipe pinch console dialog-accept dialog-dismiss | shot <name> | click-at X Y | drag X1 Y1 X2 Y2 | wait-page <regex> [s] | say <words> | table | wait-table <regex> [s] | stop" ;;
esac
