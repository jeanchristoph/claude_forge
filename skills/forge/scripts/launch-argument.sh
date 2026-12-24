#!/bin/bash
# Mots placés après /forge au lancement de Claude Code : « claude /forge PRJ-123 » sans guillemets ne transmet que
# « /forge », le reste n'existe plus que dans la ligne de commande du processus claude.
#   Lecture seule : remonte des processus parents jusqu'au premier processus claude, jamais au-delà
#   Mots retenus : de /forge à la première option (--model…) ; « /forge PRJ-123 » cité → déjà transmis, rien à rendre
#   Ligne illisible ou sans /forge → argument null : le skill continue sans argument
# Usage : launch-argument.sh [--command <nom>] [--command-line <texte>]
#   --command : commande cherchée, sans barre oblique (défaut : forge ; forge-clickup l'appelle avec son nom)
#   --command-line : texte lu à la place du processus claude, pour les tests
# Sortie : 0 {"argument":"<mots>"|null} · 1 usage, sans JSON

set -u

source "$(dirname "${BASH_SOURCE[0]}")/json.sh"

readonly EXIT_USAGE=1
readonly MAX_ANCESTORS=15

COMMAND="forge"
COMMAND_LINE=""
HAS_COMMAND_LINE=""
WORDS=()

fail_usage() {
  echo "launch-argument: $1" >&2
  echo "usage: launch-argument.sh [--command <name>] [--command-line <text>]" >&2
  exit $EXIT_USAGE
}

parse_arguments() {
  while [ $# -gt 0 ]; do
    case $1 in
      --command) [ $# -ge 2 ] || fail_usage "$1 needs a value"; COMMAND=$2; shift 2 ;;
      --command-line) [ $# -ge 2 ] || fail_usage "$1 needs a value"; COMMAND_LINE=$2; HAS_COMMAND_LINE=1; shift 2 ;;
      *) fail_usage "unknown argument $1" ;;
    esac
  done
}

# ── Lecture du processus claude ───────────────────────────────────────────────

# Exécutable claude, ou node / bun qui lance le script claude.
is_claude_process() {
  local program=${1##*[/\\]}
  case $program in
    claude|claude.exe) return 0 ;;
    node|node.exe|bun|bun.exe) [[ ${2:-} == *claude* ]] ;;
    *) return 1 ;;
  esac
}

# Identifiant Windows du premier bash de la chaîne, dans REPLY : lancé par un autre bash, un processus a pour parent
# Windows un intermédiaire déjà terminé, d'où la remontée se perdrait.
first_bash_windows_pid() {
  local pid=$$ parent
  while read -r parent 2>/dev/null < "/proc/$pid/ppid" && [ "$parent" -gt 1 ]; do pid=$parent; done
  REPLY=""
  read -r REPLY 2>/dev/null < "/proc/$pid/winpid"
}

# Un seul appel PowerShell : le parcours des parents se fait dans une photo unique des processus.
read_windows_command_line() {
  local windows_pid
  first_bash_windows_pid
  windows_pid=$REPLY
  [ -n "$windows_pid" ] || return 0
  COMMAND_LINE=$(powershell.exe -NoProfile -NonInteractive -Command "
    [Console]::OutputEncoding = New-Object Text.UTF8Encoding \$false
    \$processes = @{}
    Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId,Name,CommandLine |
      ForEach-Object { \$processes[[int]\$_.ProcessId] = \$_ }
    \$id = $windows_pid
    for (\$i = 0; \$i -lt $MAX_ANCESTORS -and \$processes.ContainsKey(\$id); \$i++) {
      \$process = \$processes[\$id]
      \$isNode = \$process.Name -match '^(node|bun)\.exe\$' -and \$process.CommandLine -like '*claude*'
      if (\$process.Name -eq 'claude.exe' -or \$isNode) { [Console]::Write(\$process.CommandLine); break }
      \$id = [int]\$process.ParentProcessId
    }" 2>/dev/null </dev/null)
  split_command_line
}

# Linux : arguments séparés par un octet nul, aucun découpage à deviner.
read_linux_words() {
  local pid=$PPID count word key value
  for ((count = 0; count < MAX_ANCESTORS && pid > 1; count++)); do
    WORDS=()
    while IFS= read -r -d '' word; do WORDS+=("$word"); done 2>/dev/null < "/proc/$pid/cmdline"
    is_claude_process "${WORDS[0]:-}" "${WORDS[1]:-}" && return 0
    value=0
    while read -r key value; do [ "$key" = "PPid:" ] && break; done 2>/dev/null < "/proc/$pid/status"
    pid=${value:-0}
  done
  WORDS=()
}

# macOS : ps rend les arguments séparés par des espaces, guillemets perdus.
read_ps_command_line() {
  local pid=$PPID count
  for ((count = 0; count < MAX_ANCESTORS && pid > 1; count++)); do
    COMMAND_LINE=$(ps -ww -o args= -p "$pid" 2>/dev/null)
    split_command_line
    is_claude_process "${WORDS[0]:-}" "${WORDS[1]:-}" && return 0
    pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
    pid=${pid:-0}
  done
  WORDS=()
}

# COMMAND_LINE découpée dans WORDS : un groupe entre guillemets doubles reste un seul mot.
split_command_line() {
  local character word="" has_word="" is_quoted="" index
  WORDS=()
  for ((index = 0; index < ${#COMMAND_LINE}; index++)); do
    character=${COMMAND_LINE:index:1}
    case $character in
      '\') if [ "${COMMAND_LINE:index+1:1}" = '"' ]; then word+='"'; index=$((index + 1)); else word+=$character; fi
           has_word=1 ;;
      '"') if [ -n "$is_quoted" ]; then is_quoted=""; else is_quoted=1; fi; has_word=1 ;;
      ' '|$'\t'|$'\r'|$'\n')
        if [ -n "$is_quoted" ]; then word+=$character
        elif [ -n "$has_word" ]; then WORDS+=("$word"); word=""; has_word=""; fi ;;
      *) word+=$character; has_word=1 ;;
    esac
  done
  [ -n "$has_word" ] && WORDS+=("$word")
  return 0
}

load_words() {
  if [ -n "$HAS_COMMAND_LINE" ]; then split_command_line; return; fi
  case $(uname -s) in
    MINGW*|MSYS*|CYGWIN*) read_windows_command_line ;;
    Linux) read_linux_words ;;
    *) read_ps_command_line ;;
  esac
}

# ── Mots après la commande ─────────────────────────────────────────────────────────

# Mots de WORDS placés après /<COMMAND>, joints par une espace, dans REPLY.
words_after_command() {
  local word is_after_command=""
  REPLY=""
  for word in ${WORDS[@]+"${WORDS[@]}"}; do
    if [ -z "$is_after_command" ]; then
      [ "$word" = "/$COMMAND" ] && is_after_command=1
      continue
    fi
    [[ $word == -* ]] && break
    REPLY+="${REPLY:+ }$word"
  done
}

main() {
  parse_arguments "$@"
  load_words
  words_after_command
  if [ -z "$REPLY" ]; then printf '{"argument":null}\n'; return; fi
  json_escape "$REPLY"
  printf '{"argument":%s}\n' "$REPLY"
}

main "$@"
