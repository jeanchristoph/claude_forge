#!/usr/bin/env bash
# Replays forge's own output for the README demo, with chosen timings.
# Regenerate the GIF with: vhs docs/demo.tape   (see docs/README.md for prerequisites)
#
# Every line printed below follows the skill's own templates (skills/forge/phases/, skills/forge/commands/).
# Never embellish: a reconstructed demo is fine, a demo showing behaviour the
# tool does not have is not.

set -u

BLUE=$'\033[38;5;39m'
GREY=$'\033[38;5;245m'
GREEN=$'\033[38;5;114m'
YELLOW=$'\033[38;5;221m'
BOLD=$'\033[1m'
OFF=$'\033[0m'

prompt() {
  printf '\n%s>%s ' "$BLUE" "$OFF"
  local text="$1" i
  for (( i = 0; i < ${#text}; i++ )); do
    printf '%s' "${text:i:1}"
    sleep 0.07
  done
  printf '\n\n'
  sleep 0.6
}

line() { printf '%s\n' "$1"; sleep 0.16; }
pause() { sleep "$1"; }
done_() { printf '%sDONE%s' "$GREEN" "$OFF"; }

clear
pause 0.8

# ── Reprise ───────────────────────────────────────────────────────────────────

prompt "/forge"

line "${GREY}•${OFF} Bash(status.sh --root .)"
line "  ${GREY}└ {\"branch\":\"csv-export\",\"state\":\"active\",\"tasks\":{\"done\":1,\"open\":2}}${OFF}"
line "${GREY}•${OFF} Read(.forge/branch/csv-export/plan.md)"
line ""
pause 0.8
line "${BOLD}csv-export${OFF} · active · 1/3 tasks"
line ""
line "${BOLD}Last session:${OFF} T1 done — export format fixed; T2 delegated to ../my-api @ export-csv."
pause 0.5
line ""
line "  ${GREY}Task                        Effort  Files  Estimated  Actual          Status${OFF}"
line "  ${GREY}──────────────────────────  ──────  ─────  ─────────  ──────────────  ──────${OFF}"
line "  T1 — CSV export format      S       2      ≈ 4 min    ≈ 3.1 min agent ${GREEN}[x]${OFF}"
line "  T2 — Export endpoint        M       4      ≈ 9 min    —               [ ]"
line "  T3 — Download button        S       2      ≈ 4 min    —               [ ]"
line ""
pause 1.8

# ── Retour du délégué : gravure automatique ───────────────────────────────────

line "${GREY}•${OFF} Agent(forge delegate · ../my-api @ export-csv)"
line "  ${GREY}└ FORGE_DONE — done: T1 ← parent T2 · actual ≈ 7.8 min${OFF}"
line ""
pause 1.0
line "T2 delegated to ../my-api — ${GREEN}done${OFF}. Every task done: engraved at once, no question."
line ""
line "${BOLD}../my-api${OFF}"
line ""
line "  ${GREY}#  Branch      Operation  Result  Detail${OFF}"
line "  ${GREY}─  ──────────  ─────────  ──────  ──────────────────────────────────${OFF}"
line "  1  export-csv  add        $(done_)"
line "  2  export-csv  commit     $(done_)    7be04d1 \"Add the CSV export endpoint\""
line "  3  export-csv  push       $(done_)    origin: new branch"
line ""
pause 2.2

# ── Gravure du parent : merges, worktree lié retiré ───────────────────────────

prompt "engrave dev master"

line "  ${GREY}#  Branch      Operation         Result  Detail${OFF}"
line "  ${GREY}─  ──────────  ────────────────  ──────  ─────────────────────────────${OFF}"
line "  1  csv-export  add               $(done_)"
line "  2  csv-export  commit            $(done_)    a3f9c12 \"CSV export: format, endpoint\""
line "  3  csv-export  push              $(done_)    origin: 9e1b2c4..a3f9c12"
line "  4  dev         checkout          $(done_)"
line "  5  dev         merge csv-export  $(done_)    fast-forward"
line "  6  dev         push              $(done_)    origin: 7d0e3a1..a3f9c12"
line "  7  master      checkout          $(done_)"
line "  8  master      merge csv-export  $(done_)    merge commit 5c21e8f"
line "  9  master      push              $(done_)    origin: 41b7d09..5c21e8f"
line "  10 csv-export  checkout          $(done_)"
line ""
line "${GREY}Estimated ≈ 8 files · ≈ 17 min (9-35) · actual 8 files · 14.2 min${OFF}"
line ""
pause 1.0
line "${BOLD}../my-api${OFF}: nothing to engrave."
line "worktree: ${YELLOW}removed${OFF}"
pause 3.5
