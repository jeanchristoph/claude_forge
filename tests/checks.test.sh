#!/bin/bash
# Tests de skills/forge/scripts/checks.sh — chaque test tourne dans un dépôt jetable, jamais le dépôt courant.
# Usage : bash tests/checks.test.sh

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHECKS_SCRIPT="$REPO_ROOT/skills/forge/scripts/checks.sh"
INPUT_RULE="/.forge/branch/*/input/"
TIME_LOG_RULE="/.forge/branch/**/time-log.jsonl"
RULES="$INPUT_RULE"$'\n'"$TIME_LOG_RULE"
DOCKER_LINES="# Suivi de forge (briefs, plans, journaux, livrables) : jamais copié dans l'image"$'\n.forge'
. "$REPO_ROOT/tests/test-runner.sh"

# ── Bac à sable ───────────────────────────────────────────────────────────────

setup_sandbox() {
  SANDBOX=$(mktemp -d)
  WORK="$SANDBOX/work"
  git init -q "$WORK"
  git -C "$WORK" config core.autocrlf false
  git -C "$WORK" symbolic-ref HEAD refs/heads/feature
  mkdir -p "$WORK/.forge"
}

teardown_sandbox() {
  rm -rf "$SANDBOX"
}

checks() {
  bash "$CHECKS_SCRIPT" --root "$WORK"
}

gitignore() {
  cat "$WORK/.gitignore" 2>/dev/null
}

# ── Assertions — chaque test tourne dans un sous-shell, un échec en sort ──────

assert_equals() {
  [ "$1" = "$2" ] && return 0
  printf '    expected: %q\n    actual:   %q\n' "$1" "$2"
  exit 1
}

# ── Ajout de la règle ─────────────────────────────────────────────────────────

test_creates_gitignore_with_forge_block() {
  assert_equals '{"gitignore":"updated","dockerignore":"skipped"}' "$(checks)"
  assert_equals $'###> claude/forge ###\n'"$RULES"$'\n###< claude/forge ###' "$(gitignore)"
}

test_inserts_rule_before_end_of_existing_block() {
  printf 'node_modules/\n###> claude/forge ###\n!/.forge/\n###< claude/forge ###\n*.log\n' > "$WORK/.gitignore"
  checks > /dev/null
  assert_equals $'node_modules/\n###> claude/forge ###\n!/.forge/\n'"$RULES"$'\n###< claude/forge ###\n*.log' "$(gitignore)"
}

test_appends_block_after_content_without_final_newline() {
  printf 'node_modules/' > "$WORK/.gitignore"
  checks > /dev/null
  assert_equals $'node_modules/\n###> claude/forge ###\n'"$RULES"$'\n###< claude/forge ###' "$(gitignore)"
}

test_keeps_crlf_line_endings() {
  printf 'node_modules/\r\n' > "$WORK/.gitignore"
  checks > /dev/null
  assert_equals $'node_modules/\r\n###> claude/forge ###\r\n'"$INPUT_RULE"$'\r\n'"$TIME_LOG_RULE"$'\r\n###< claude/forge ###\r\nx' "$(cat "$WORK/.gitignore"; printf x)"
}

test_dry_run_reports_missing_rules_without_writing() {
  assert_equals '{"gitignore":"missing","dockerignore":"skipped"}' "$(bash "$CHECKS_SCRIPT" --root "$WORK" --dry-run)"
  [ ! -e "$WORK/.gitignore" ] || { echo "    .gitignore written by --dry-run"; exit 1; }
}

test_dry_run_reports_unchanged_when_rules_exist() {
  checks > /dev/null
  assert_equals '{"gitignore":"unchanged","dockerignore":"skipped"}' "$(bash "$CHECKS_SCRIPT" --root "$WORK" --dry-run)"
}

test_makes_branch_input_ignored_by_git() {
  checks > /dev/null
  git -C "$WORK" check-ignore -q .forge/branch/feature/input/export.csv || { echo "    input/ not ignored"; exit 1; }
}

test_makes_time_log_ignored_by_git_for_branch_with_slash() {
  checks > /dev/null
  git -C "$WORK" check-ignore -q .forge/branch/feature/x/time-log.jsonl || { echo "    time-log.jsonl not ignored"; exit 1; }
}

test_adds_only_time_log_rule_when_input_rule_exists() {
  printf '###> claude/forge ###\n%s\n###< claude/forge ###\n' "$INPUT_RULE" > "$WORK/.gitignore"
  assert_equals '{"gitignore":"updated","dockerignore":"skipped"}' "$(checks)"
  assert_equals $'###> claude/forge ###\n'"$RULES"$'\n###< claude/forge ###' "$(gitignore)"
}

test_changes_nothing_on_second_run() {
  checks > /dev/null
  local first
  first=$(gitignore)
  assert_equals '{"gitignore":"unchanged","dockerignore":"skipped"}' "$(checks)"
  assert_equals "$first" "$(gitignore)"
}

# ── .dockerignore ─────────────────────────────────────────────────────────────

test_appends_forge_to_existing_dockerignore() {
  printf 'node_modules' > "$WORK/.dockerignore"
  assert_equals '{"gitignore":"updated","dockerignore":"updated"}' "$(checks)"
  assert_equals $'node_modules\n\n'"$DOCKER_LINES" "$(cat "$WORK/.dockerignore")"
}

test_keeps_crlf_line_endings_of_dockerignore() {
  printf 'node_modules\r\n' > "$WORK/.dockerignore"
  checks > /dev/null
  assert_equals $'node_modules\r\n\r\n'"${DOCKER_LINES/$'\n'/$'\r\n'}"$'\r\nx' "$(cat "$WORK/.dockerignore"; printf x)"
}

test_never_creates_dockerignore() {
  checks > /dev/null
  [ ! -e "$WORK/.dockerignore" ] || { echo "    .dockerignore created"; exit 1; }
}

test_updates_dockerignore_when_gitignore_is_up_to_date() {
  checks > /dev/null
  printf 'node_modules\n' > "$WORK/.dockerignore"
  assert_equals '{"gitignore":"unchanged","dockerignore":"updated"}' "$(checks)"
  assert_equals '{"gitignore":"unchanged","dockerignore":"unchanged"}' "$(checks)"
}

test_keeps_existing_dockerignore_rule_on_forge() {
  local rule
  checks > /dev/null
  for rule in .forge .forge/ /.forge '**/.forge' '.forge/**' '!.forge' $'.forge\r'; do
    printf '%s\n' "$rule" > "$WORK/.dockerignore"
    assert_equals '{"gitignore":"unchanged","dockerignore":"unchanged"}' "$(checks)"
  done
}

test_does_not_take_a_forge_subfolder_for_the_rule() {
  printf '.forge/branch\n' > "$WORK/.dockerignore"
  assert_equals '{"gitignore":"updated","dockerignore":"updated"}' "$(checks)"
}

test_dry_run_reports_missing_dockerignore_rule_without_writing() {
  printf 'node_modules\n' > "$WORK/.dockerignore"
  assert_equals '{"gitignore":"missing","dockerignore":"missing"}' "$(bash "$CHECKS_SCRIPT" --root "$WORK" --dry-run)"
  assert_equals 'node_modules' "$(cat "$WORK/.dockerignore")"
}

test_skips_dockerignore_ignored_by_git() {
  printf '.dockerignore\n' > "$WORK/.gitignore"
  printf 'node_modules\n' > "$WORK/.dockerignore"
  assert_equals '{"gitignore":"updated","dockerignore":"skipped"}' "$(checks)"
}

test_skips_dockerignore_on_master() {
  git -C "$WORK" symbolic-ref HEAD refs/heads/master
  printf 'node_modules\n' > "$WORK/.dockerignore"
  assert_equals '{"gitignore":"skipped","dockerignore":"skipped"}' "$(checks)"
  assert_equals 'node_modules' "$(cat "$WORK/.dockerignore")"
}

# ── Contrôle écarté ───────────────────────────────────────────────────────────

test_skips_on_master() {
  git -C "$WORK" symbolic-ref HEAD refs/heads/master
  assert_equals '{"gitignore":"skipped","dockerignore":"skipped"}' "$(checks)"
  [ ! -e "$WORK/.gitignore" ] || { echo "    .gitignore written"; exit 1; }
}

test_skips_on_main() {
  git -C "$WORK" symbolic-ref HEAD refs/heads/main
  assert_equals '{"gitignore":"skipped","dockerignore":"skipped"}' "$(checks)"
}

test_skips_without_forge_folder() {
  rm -rf "$WORK/.forge"
  assert_equals '{"gitignore":"skipped","dockerignore":"skipped"}' "$(checks)"
  [ ! -e "$WORK/.gitignore" ] || { echo "    .gitignore written"; exit 1; }
}

test_skips_outside_git() {
  rm -rf "$WORK/.git"
  assert_equals '{"gitignore":"skipped","dockerignore":"skipped"}' "$(checks)"
}

# ── Lancement détaché ─────────────────────────────────────────────────────────

test_detached_launch_returns_at_once_and_writes_later() {
  local waited=0
  ( bash "$CHECKS_SCRIPT" --root "$WORK" </dev/null >/dev/null 2>&1 & )
  while [ ! -s "$WORK/.gitignore" ] && [ "$waited" -lt 50 ]; do sleep 0.1; waited=$((waited + 1)); done
  assert_equals $'###> claude/forge ###\n'"$RULES"$'\n###< claude/forge ###' "$(gitignore)"
}

# ── Arguments ─────────────────────────────────────────────────────────────────

test_rejects_unknown_argument() {
  local output
  output=$(bash "$CHECKS_SCRIPT" --nope 2>/dev/null)
  assert_equals 1 $?
  assert_equals "" "$output"
}

# ── Exécution ─────────────────────────────────────────────────────────────────

run_test test_creates_gitignore_with_forge_block "crée le .gitignore avec le bloc forge"
run_test test_inserts_rule_before_end_of_existing_block "insère la règle avant la fin du bloc existant"
run_test test_appends_block_after_content_without_final_newline "ajoute le bloc après un contenu sans saut de ligne final"
run_test test_keeps_crlf_line_endings "garde les fins de ligne CRLF"
run_test test_makes_branch_input_ignored_by_git "rend le dossier input/ de la branche ignoré par git"
run_test test_makes_time_log_ignored_by_git_for_branch_with_slash "rend le journal du hook ignoré par git, branche à slash comprise"
run_test test_adds_only_time_log_rule_when_input_rule_exists "n'ajoute que la règle du journal quand celle d'input/ existe"
run_test test_changes_nothing_on_second_run "ne change rien au second passage"
run_test test_appends_forge_to_existing_dockerignore "ajoute .forge commenté en fin de .dockerignore existant"
run_test test_keeps_crlf_line_endings_of_dockerignore "garde les fins de ligne CRLF du .dockerignore"
run_test test_never_creates_dockerignore "ne crée jamais de .dockerignore"
run_test test_updates_dockerignore_when_gitignore_is_up_to_date "met à jour le .dockerignore même si le .gitignore est à jour, une seule fois"
run_test test_keeps_existing_dockerignore_rule_on_forge "laisse une règle existante sur .forge"
run_test test_does_not_take_a_forge_subfolder_for_the_rule "ne prend pas un sous-dossier de .forge pour la règle"
run_test test_dry_run_reports_missing_dockerignore_rule_without_writing "--dry-run signale la règle manquante du .dockerignore sans écrire"
run_test test_skips_dockerignore_ignored_by_git "laisse un .dockerignore ignoré par git"
run_test test_skips_dockerignore_on_master "ne touche pas au .dockerignore sur master"
run_test test_skips_on_master "n'écrit rien sur master"
run_test test_skips_on_main "n'écrit rien sur main"
run_test test_skips_without_forge_folder "n'écrit rien sans dossier .forge/"
run_test test_skips_outside_git "n'écrit rien hors dépôt git"
run_test test_detached_launch_returns_at_once_and_writes_later "lancé détaché, rend la main et écrit ensuite"
run_test test_dry_run_reports_missing_rules_without_writing "--dry-run signale les règles manquantes sans rien écrire"
run_test test_dry_run_reports_unchanged_when_rules_exist "--dry-run rend unchanged quand les règles sont là"
run_test test_rejects_unknown_argument "refuse un argument inconnu"

report_results
