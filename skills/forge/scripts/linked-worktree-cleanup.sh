#!/bin/bash
# Retrait du worktree d'une branche liée une fois cette branche poussée, fusionnée ou non.
#   Appelé par la livraison relayée (commands/engrave.md), après chaque run réussi d'un projet lié, et par la clôture
#   de la branche parente (commands/closure.md).
#   Retire seulement si : worktree distinct du dossier principal du projet lié, working tree propre, branche poussée
#   (origin/<branche> égale à la branche locale, après fetch) — par git worktree remove, jamais --force.
#   Sinon le worktree est gardé, la raison dans le JSON. La branche n'est jamais supprimée.
#   Aucun worktree pour la branche → status absent : rien à retirer.
# Usage : linked-worktree-cleanup.sh --linked <dossier du projet lié> --branch <branche liée>
# Sortie : 0 JSON écrit sur une ligne, {"worktree":<chemin|null>,"status":"removed|kept|absent","reason":<raison|null>}
#          · 1 usage, sans JSON

set -u

source "$(dirname "${BASH_SOURCE[0]}")/json.sh"

readonly EXIT_USAGE=1
readonly STATUS_REMOVED="removed"
readonly STATUS_KEPT="kept"
readonly STATUS_ABSENT="absent"
readonly REASON_NOT_PUSHED="not pushed"
readonly REASON_UNCOMMITTED="uncommitted changes"
readonly REASON_MAIN_WORKING_TREE="main working tree"
readonly REASON_GIT_ERROR="git error"
readonly REMOTE="origin"

LINKED=""
BRANCH=""
WORKTREE=""
MAIN_WORKTREE=""

# ── Arguments ─────────────────────────────────────────────────────────────────

fail_usage() {
  echo "linked-worktree-cleanup: $1" >&2
  echo "usage: linked-worktree-cleanup.sh --linked <dir> --branch <branch>" >&2
  exit $EXIT_USAGE
}

parse_arguments() {
  while [ $# -gt 0 ]; do
    case $1 in
      --linked) [ $# -ge 2 ] || fail_usage "$1 needs a value"; LINKED=$2; shift 2 ;;
      --branch) [ $# -ge 2 ] || fail_usage "$1 needs a value"; BRANCH=$2; shift 2 ;;
      *)        fail_usage "unknown argument $1" ;;
    esac
  done
  [ -n "$LINKED" ] || fail_usage "--linked is required"
  [ -n "$BRANCH" ] || fail_usage "--branch is required"
  [ -d "$LINKED" ] || fail_usage "not a directory: $LINKED"
}

# ── Rendu ─────────────────────────────────────────────────────────────────────

# Usage : report <status> [reason] — chemin du worktree repris de WORKTREE, null si vide.
report() {
  local worktree="null" reason="null"
  [ -n "$WORKTREE" ] && worktree=$(json_string "$WORKTREE")
  [ $# -ge 2 ] && reason=$(json_string "$2")
  printf '{"worktree":%s,"status":%s,"reason":%s}\n' "$worktree" "$(json_string "$1")" "$reason"
  exit 0
}

# ── Lecture git ───────────────────────────────────────────────────────────────

# WORKTREE = worktree qui extrait refs/heads/<BRANCH>, MAIN_WORKTREE = premier de la liste (dossier principal).
locate_worktrees() {
  local listing line current=""
  listing=$(git -C "$LINKED" worktree list --porcelain 2>/dev/null) || return 1
  while IFS= read -r line; do
    case $line in
      "worktree "*) current=${line#worktree }; [ -z "$MAIN_WORKTREE" ] && MAIN_WORKTREE=$current ;;
      "branch refs/heads/$BRANCH") WORKTREE=$current ;;
    esac
  done <<< "$listing"
}

is_main_working_tree() {
  [ "$WORKTREE" = "$MAIN_WORKTREE" ] || [ "$WORKTREE" -ef "$MAIN_WORKTREE" ] || [ "$WORKTREE" -ef "$LINKED" ]
}

# Sortie 0 propre · 1 modifié · 2 erreur git.
working_tree_state() {
  local changes
  changes=$(git -C "$WORKTREE" status --porcelain 2>/dev/null) || return 2
  [ -z "$changes" ]
}

# Branche poussée : origin/<BRANCH> pointe sur le même commit que la branche locale, après un fetch
# (un échec réseau n'empêche pas de lire la référence distante connue). Sans remote → non poussée.
is_branch_pushed() {
  local local_commit remote_commit
  git -C "$LINKED" remote get-url "$REMOTE" > /dev/null 2>&1 || return 1
  git -C "$LINKED" fetch --quiet "$REMOTE" > /dev/null 2>&1
  local_commit=$(git -C "$LINKED" rev-parse --verify --quiet "refs/heads/$BRANCH") || return 1
  remote_commit=$(git -C "$LINKED" rev-parse --verify --quiet "refs/remotes/$REMOTE/$BRANCH") || return 1
  [ "$local_commit" = "$remote_commit" ]
}

# ── Décision ──────────────────────────────────────────────────────────────────

main() {
  local state
  parse_arguments "$@"
  locate_worktrees || report "$STATUS_KEPT" "$REASON_GIT_ERROR"
  [ -n "$WORKTREE" ] || report "$STATUS_ABSENT"
  is_main_working_tree && report "$STATUS_KEPT" "$REASON_MAIN_WORKING_TREE"
  working_tree_state; state=$?
  [ $state -eq 2 ] && report "$STATUS_KEPT" "$REASON_GIT_ERROR"
  [ $state -eq 1 ] && report "$STATUS_KEPT" "$REASON_UNCOMMITTED"
  is_branch_pushed || report "$STATUS_KEPT" "$REASON_NOT_PUSHED"
  git -C "$LINKED" worktree remove "$WORKTREE" > /dev/null 2>&1 || report "$STATUS_KEPT" "$REASON_GIT_ERROR"
  report "$STATUS_REMOVED"
}

main "$@"
