#!/bin/bash
# Tests de skills/forge/scripts/linked-worktree-cleanup.sh — chaque test tourne dans des dépôts jetables, jamais le dépôt courant.
# Usage : bash tests/linked-worktree-cleanup.test.sh

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CLEANUP_SCRIPT="$REPO_ROOT/skills/forge/scripts/linked-worktree-cleanup.sh"
LINKED_BRANCH="export-csv"
. "$REPO_ROOT/tests/test-runner.sh"

# ── Bac à sable ───────────────────────────────────────────────────────────────

setup_sandbox() {
  SANDBOX=$(mktemp -d)
  LINKED="$SANDBOX/my-api"
  WORKTREE="$SANDBOX/my-api.worktrees/$LINKED_BRANCH"
  git init -q "$LINKED"
  git -C "$LINKED" config core.autocrlf false
  git -C "$LINKED" config user.email test@example.com
  git -C "$LINKED" config user.name test
  git -C "$LINKED" symbolic-ref HEAD refs/heads/master
  commit_in "$LINKED" readme.md "initial"
  git -C "$LINKED" worktree add -q -b "$LINKED_BRANCH" "$WORKTREE" master 2>/dev/null
  commit_in "$WORKTREE" export.csv "export"
}

teardown_sandbox() {
  rm -rf "$SANDBOX"
}

# Usage : commit_in <dossier> <fichier> <message>
commit_in() {
  printf '%s\n' "$3" > "$1/$2"
  git -C "$1" add "$2"
  git -C "$1" -c user.email=test@example.com -c user.name=test commit -q -m "$3"
}

add_remote() {
  REMOTE_REPO="$SANDBOX/remote.git"
  git init -q --bare "$REMOTE_REPO"
  git -C "$LINKED" remote add origin "$REMOTE_REPO"
}

push_branch() {
  git -C "$LINKED" push -q origin master "$LINKED_BRANCH" 2>/dev/null
}

cleanup() {
  bash "$CLEANUP_SCRIPT" --linked "$LINKED" --branch "${1:-$LINKED_BRANCH}"
}

# Champ texte d'un JSON sur une ligne, vide si null.
field() {
  local pattern="\"$1\":\"([^\"]*)\""
  [[ $2 =~ $pattern ]] && printf '%s' "${BASH_REMATCH[1]}"
}

# ── Assertions — chaque test tourne dans un sous-shell, un échec en sort ──────

assert_equals() {
  [ "$1" = "$2" ] && return 0
  printf '    expected: %q\n    actual:   %q\n' "$1" "$2"
  exit 1
}

assert_worktree_present() {
  [ -d "$WORKTREE" ] || { echo "    worktree removed"; exit 1; }
}

# ── Retrait ───────────────────────────────────────────────────────────────────

test_removes_pushed_and_clean_worktree_without_merge() {
  local output
  add_remote
  push_branch
  output=$(cleanup)
  assert_equals removed "$(field status "$output")"
  [ -d "$WORKTREE" ] && { echo "    worktree still present"; exit 1; }
  git -C "$LINKED" merge-base --is-ancestor "refs/heads/$LINKED_BRANCH" refs/heads/master && { echo "    branch merged"; exit 1; }
  git -C "$LINKED" show-ref --verify --quiet "refs/heads/$LINKED_BRANCH" || { echo "    branch deleted"; exit 1; }
}

test_removes_pushed_worktree_once_merged() {
  local output
  add_remote
  git -C "$LINKED" merge -q --no-ff -m "merge" "$LINKED_BRANCH"
  push_branch
  output=$(cleanup)
  assert_equals removed "$(field status "$output")"
}

test_reads_the_remote_after_a_fetch() {
  local output
  add_remote
  git -C "$LINKED" push -q origin master "$LINKED_BRANCH" 2>/dev/null
  git -C "$LINKED" update-ref -d "refs/remotes/origin/$LINKED_BRANCH"
  output=$(cleanup)
  assert_equals removed "$(field status "$output")"
}

# ── Worktree gardé ────────────────────────────────────────────────────────────

test_keeps_worktree_without_remote() {
  local output
  output=$(cleanup)
  assert_equals kept "$(field status "$output")"
  assert_equals "not pushed" "$(field reason "$output")"
  assert_worktree_present
}

test_keeps_worktree_of_a_branch_never_pushed() {
  local output
  add_remote
  git -C "$LINKED" push -q origin master 2>/dev/null
  output=$(cleanup)
  assert_equals "not pushed" "$(field reason "$output")"
  assert_worktree_present
}

test_keeps_worktree_with_commits_not_pushed() {
  local output
  add_remote
  push_branch
  commit_in "$WORKTREE" later.csv "later"
  output=$(cleanup)
  assert_equals "not pushed" "$(field reason "$output")"
  assert_worktree_present
}

test_keeps_worktree_with_uncommitted_changes() {
  local output
  add_remote
  push_branch
  printf 'draft
' > "$WORKTREE/draft.md"
  output=$(cleanup)
  assert_equals kept "$(field status "$output")"
  assert_equals "uncommitted changes" "$(field reason "$output")"
  assert_worktree_present
}

test_never_removes_main_working_tree() {
  local output
  add_remote
  push_branch
  git -C "$LINKED" worktree remove "$WORKTREE"
  git -C "$LINKED" checkout -q "$LINKED_BRANCH"
  output=$(cleanup)
  assert_equals kept "$(field status "$output")"
  assert_equals "main working tree" "$(field reason "$output")"
  [ -d "$LINKED/.git" ] || { echo "    linked project damaged"; exit 1; }
}

test_reports_absent_without_worktree_for_branch() {
  local output
  git -C "$LINKED" worktree remove "$WORKTREE"
  output=$(cleanup)
  assert_equals '{"worktree":null,"status":"absent","reason":null}' "$output"
}

# ── Arguments ─────────────────────────────────────────────────────────────────

test_rejects_missing_branch() {
  local output
  output=$(bash "$CLEANUP_SCRIPT" --linked "$LINKED" 2>/dev/null)
  assert_equals 1 $?
  assert_equals "" "$output"
}

# ── Exécution ─────────────────────────────────────────────────────────────────

run_test test_removes_pushed_and_clean_worktree_without_merge "retire le worktree d'une branche poussée au working tree propre, sans fusion, branche gardée"
run_test test_removes_pushed_worktree_once_merged "retire le worktree d'une branche poussée et fusionnée"
run_test test_reads_the_remote_after_a_fetch "lit la branche distante après un fetch"
run_test test_keeps_worktree_without_remote "garde le worktree d'un projet lié sans remote"
run_test test_keeps_worktree_of_a_branch_never_pushed "garde le worktree d'une branche jamais poussée"
run_test test_keeps_worktree_with_commits_not_pushed "garde le worktree d'une branche aux commits non poussés"
run_test test_keeps_worktree_with_uncommitted_changes "garde un worktree aux modifications non commitées"
run_test test_never_removes_main_working_tree "ne retire jamais le dossier principal du projet lié"
run_test test_reports_absent_without_worktree_for_branch "rend absent quand aucun worktree n'extrait la branche"
run_test test_rejects_missing_branch "refuse un appel sans branche"

report_results
