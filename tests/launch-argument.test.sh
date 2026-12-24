#!/bin/bash
# Tests de skills/forge/scripts/launch-argument.sh — lignes de commande simulées, plus une remontée réelle des
# processus sous Linux, depuis un faux claude jetable.
# Usage : bash tests/launch-argument.test.sh

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ARGUMENT_SCRIPT="$REPO_ROOT/skills/forge/scripts/launch-argument.sh"
. "$REPO_ROOT/tests/test-runner.sh"

# ── Bac à sable ───────────────────────────────────────────────────────────────

setup_sandbox() {
  SANDBOX=$(mktemp -d)
}

teardown_sandbox() {
  rm -rf "$SANDBOX"
}

argument_of() {
  bash "$ARGUMENT_SCRIPT" --command-line "$1"
}

# Sous Windows, l'ancêtre claude est un processus natif, qu'aucune copie de bash n'imite : essai réel à la main.
# test_function : cas en cours, variable de run_case (test-runner.sh).
skip_reason() {
  [ "$test_function" = test_reads_words_from_real_claude_ancestor ] && [ "$(uname -s)" != Linux ] && echo "Linux only"
}

# ── Assertions — chaque test tourne dans un sous-shell, un échec en sort ──────

assert_equals() {
  [ "$1" = "$2" ] && return 0
  printf '    expected: %s\n    actual:   %s\n' "$1" "$2"
  exit 1
}

# ── Mots après /forge ─────────────────────────────────────────────────────────

test_returns_ticket_after_forge() {
  assert_equals '{"argument":"PRJ-123"}' "$(argument_of 'claude /forge PRJ-123')"
}

test_reads_quoted_windows_program_path() {
  assert_equals '{"argument":"PRJ-123"}' "$(argument_of '"C:\Program Files\claude.exe" /forge PRJ-123')"
}

test_joins_words_of_a_goal() {
  assert_equals '{"argument":"refondre la page"}' "$(argument_of 'claude /forge refondre la page')"
}

test_keeps_quoted_goal_as_words() {
  assert_equals '{"argument":"refondre la page"}' "$(argument_of 'claude /forge "refondre la page"')"
}

test_ignores_options_before_and_after() {
  assert_equals '{"argument":"PRJ-123"}' "$(argument_of 'claude --model opus /forge PRJ-123 --verbose extra')"
}

test_escapes_quotes_in_json() {
  assert_equals '{"argument":"page \"contact\""}' "$(argument_of 'claude /forge page \"contact\"')"
}

test_returns_null_without_words_after_forge() {
  assert_equals '{"argument":null}' "$(argument_of 'claude /forge')"
}

test_returns_null_when_argument_was_already_quoted_with_forge() {
  assert_equals '{"argument":null}' "$(argument_of 'claude "/forge PRJ-123"')"
}

test_returns_null_for_another_command() {
  assert_equals '{"argument":null}' "$(argument_of 'claude /forge-clickup PRJ-123')"
}

test_returns_ticket_after_requested_command() {
  assert_equals '{"argument":"PRJ-123"}' \
    "$(bash "$ARGUMENT_SCRIPT" --command forge-clickup --command-line 'claude /forge-clickup PRJ-123')"
}

test_ignores_forge_when_another_command_is_requested() {
  assert_equals '{"argument":null}' \
    "$(bash "$ARGUMENT_SCRIPT" --command forge-clickup --command-line 'claude /forge PRJ-123')"
}

test_returns_null_for_empty_command_line() {
  assert_equals '{"argument":null}' "$(argument_of '')"
}

test_rejects_unknown_argument() {
  local output
  output=$(bash "$ARGUMENT_SCRIPT" --nope 2>/dev/null)
  assert_equals 1 $?
  assert_equals "" "$output"
}

# ── Remontée réelle des processus ─────────────────────────────────────────────

# Faux claude : copie de bash qui lance le script comme le ferait l'outil Bash. Les mots suivant -c sont ses arguments.
test_reads_words_from_real_claude_ancestor() {
  cp "$(command -v bash)" "$SANDBOX/claude"
  assert_equals '{"argument":"PRJ-123"}' \
    "$("$SANDBOX/claude" -c "bash '$ARGUMENT_SCRIPT'; true" /forge PRJ-123)"
}

# ── Exécution ─────────────────────────────────────────────────────────────────

run_test test_returns_ticket_after_forge "rend le ticket placé après /forge"
run_test test_reads_quoted_windows_program_path "lit un chemin de programme Windows entre guillemets"
run_test test_joins_words_of_a_goal "rend tous les mots d'un objectif sans guillemets"
run_test test_keeps_quoted_goal_as_words "rend un objectif entre guillemets"
run_test test_ignores_options_before_and_after "écarte les options placées avant et après"
run_test test_escapes_quotes_in_json "échappe les guillemets dans le JSON"
run_test test_returns_null_without_words_after_forge "rend null quand rien ne suit /forge"
run_test test_returns_null_when_argument_was_already_quoted_with_forge "rend null quand l'argument a déjà été transmis"
run_test test_returns_null_for_another_command "rend null pour une autre commande"
run_test test_returns_ticket_after_requested_command "rend le ticket placé après la commande demandée"
run_test test_ignores_forge_when_another_command_is_requested "ignore /forge quand une autre commande est demandée"
run_test test_returns_null_for_empty_command_line "rend null sans ligne de commande"
run_test test_rejects_unknown_argument "refuse un argument inconnu"
run_test test_reads_words_from_real_claude_ancestor "remonte au processus claude réel (Linux)"

report_results
