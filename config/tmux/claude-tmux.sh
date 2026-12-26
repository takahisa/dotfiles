#!/usr/bin/env bash
#
# Shell functions for using Claude Code in tmux popups (see tmux.conf).
#
#   claude-tmux.sh open                     Open Claude Code for the current directory.
#   claude-tmux.sh select                   Select a running session with fzf and show it.
#   claude-tmux.sh status                   Update the states shown in the status bar.
#   claude-tmux.sh list                     Print running sessions (used by select).
#   claude-tmux.sh preview <id> <pane>      Print the recent conversation (used by select).
#
# Requires: tmux, fzf, jq, claude

set -u

self="${BASH_SOURCE[0]}"
projects_dir="${CLAUDE_CONFIG_DIR:-${HOME}/.claude}/projects"
tab=$'\t'

# Dracula, with the background of the terminal
fzf_colors="fg:-1,bg:-1,hl:#bd93f9,fg+:-1,bg+:#44475a,hl+:#ff79c6,gutter:-1"
fzf_colors+=",prompt:#50fa7b,pointer:#ff79c6,info:#6272a4,border:#6272a4,footer:#6272a4,ghost:#6272a4"

# tmux.conf stores "<session name> <client name>" of the caller here,
# because display-popup does not expand formats in its command.
caller="$(tmux show-options -gqv @claude_caller)"
caller_session="${caller%% *}"
caller_client="${caller#* }"

# Return 1 and print the missing commands if any of the given commands is missing.
check_commands() {
  local name missing=""
  for name in "$@"; do
    type "${name}" >/dev/null 2>&1 || missing+=" ${name}"
  done
  [[ -z "${missing}" ]] && return
  printf 'コマンドが見つかりません:%s\n' "${missing}"
  return 1
}

wait_key() {
  read -rsn 1 -p "何かキーを押すと閉じます。"
}

# Remember the client behind the popup. We need it to jump to a normal pane.
remember_outer_client() {
  case "${caller_session}" in
    claude-*) ;;
    *) tmux set-option -g @claude_outer_client "${caller_client}" ;;
  esac
}

transcript_path() {
  local file
  for file in "${projects_dir}"/*/"$1.jsonl"; do
    [[ -r "${file}" ]] && printf '%s\n' "${file}" && return
  done
  return 1
}

# Output: <title> TAB <last prompt>
# The transcript format is not a public API, so ignore anything unexpected.
summary() {
  local file
  file="$(transcript_path "$1")" || return 0
  grep -E '"type":"(custom-title|ai-title|last-prompt)"' "${file}" | tail -n 50 |
    jq -Rrn '
      reduce (inputs | fromjson? | objects) as $e ({};
        if   $e.type == "custom-title" then .custom = $e.customTitle
        elif $e.type == "ai-title"     then .ai = $e.aiTitle
        elif $e.type == "last-prompt"  then .prompt = $e.lastPrompt
        else . end)
      | [.custom // .ai // "", .prompt // ""]
      | map(tostring | gsub("\\s+"; " ") | .[0:200]) | join("\t")'
}

# Keep only the last two directories, like the starship prompt.
short_path() {
  local path="${1/#"${HOME}"/~}"
  if [[ "${path}" == */*/*/* ]]; then
    local parent="${path%/*}"
    path="…/${parent##*/}/${path##*/}"
  fi
  printf '%s' "${path}"
}

# Print the Claude Code sessions that run in this tmux server.
# Output: <session id> TAB <pane id> TAB <status> TAB <directory> TAB <name>
running_sessions() {
  local sessions rows panes pid id status cwd name tty pane
  sessions="$(claude agents --json)" || return 1
  rows="$(
    jq -r '.[] | [.pid, .sessionId, .status // "-", .cwd, .name // "-"] | map(tostring | gsub("\\s"; " ")) | join("\t")' <<<"${sessions}"
  )" || return 1
  [[ -n "${rows}" ]] || return 0
  panes="$(tmux list-panes -a -F '#{pane_tty} #{pane_id}')"
  while IFS="${tab}" read -r pid id status cwd name; do
    # Find the pane by terminal. Skip sessions that run outside this tmux server.
    tty="$(ps -o tty= -p "${pid}" | tr -d ' ')"
    pane="$(awk -v tty="/dev/${tty}" '$1 == tty { print $2; exit }' <<<"${panes}")"
    [[ -n "${pane}" ]] || continue
    printf '%s\t%s\t%s\t%s\t%s\n' "${id}" "${pane}" "${status}" "${cwd}" "${name}"
  done <<<"${rows}"
}

# Output: <session id> TAB <pane id> TAB <title line> US <detail line>
# select_session turns US (\037) into a line break inside one fzf item.
list_sessions() {
  local id pane status cwd name title prompt icon label
  running_sessions |
    while IFS="${tab}" read -r id pane status cwd name; do
      case "${status}" in
        busy) icon=$'\e[31m●\e[0m' label="実行中" ;;
        idle) icon=$'\e[32m○\e[0m' label="待機中" ;;
        *) icon=$'\e[31m◆\e[0m' label="${status}" ;;
      esac
      title="$(summary "${id}")"
      prompt="${title#*"${tab}"}"
      title="${title%%"${tab}"*}"
      printf '%s\t%s\t%s \e[1m%s\e[0m\037  \e[2m%s\e[0m \e[36m%s\e[0m \e[2m%s\e[0m\n' \
        "${id}" "${pane}" "${icon}" "${title:-${name}}" "${label}" "$(short_path "${cwd}")" "${prompt}"
    done
}

# Show the recent conversation. Fall back to the current screen of the pane.
preview() {
  local file text=""
  if file="$(transcript_path "$1")"; then
    text="$(tail -c 1000000 "${file}" | jq -Rr '
      fromjson? | objects
      | select(.type == "user" or .type == "assistant")
      | select((.isMeta or .isSidechain) | not)
      | .type as $type
      | .message.content
      | if type == "string" then {type: "text", text: .} else .[]? end
      | if .type == "text" and (.text | test("^\\s*<[a-z-]+>") | not) then
          (if $type == "user" then "\n\u001b[1;32mあなた:\u001b[0m " else "\n\u001b[1;35mClaude:\u001b[0m " end) + .text
        elif .type == "tool_use" then
          "\u001b[2m  [\(.name)] \(.input.description? // "")\u001b[0m"
        else empty end' 2>/dev/null | tail -n 200)"
  fi
  if [[ -n "${text}" ]]; then
    printf '%s\n' "${text}"
  else
    # $(...) removes the empty lines at the bottom of the screen.
    printf '%s\n' "$(tmux capture-pane -ep -t "$2")"
  fi
}

# Save the state of each pane in the pane option @claude_state (busy, idle or
# other), and print the number of popup sessions for status-right.
update_status() {
  local sessions pane session old new busy=0 idle=0 other=0 text=""
  # On failure, continue with no sessions to clear the old states, and show "!".
  if ! check_commands claude jq >/dev/null || ! sessions="$(running_sessions 2>/dev/null)"; then
    sessions=""
    text="#[fg=red]!  "
  fi
  while read -r pane session old; do
    new="$(awk -F '\t' -v pane="${pane}" '$2 == pane { print $3; exit }' <<<"${sessions}")"
    case "${new}" in
      "" | busy | idle) ;;
      *) new="other" ;;
    esac
    if [[ "${new}" != "${old}" ]]; then
      if [[ -n "${new}" ]]; then
        tmux set-option -p -t "${pane}" @claude_state "${new}"
      else
        tmux set-option -pu -t "${pane}" @claude_state
      fi
    fi
    case "${session}/${new}" in
      claude-*/busy) busy=$((busy + 1)) ;;
      claude-*/idle) idle=$((idle + 1)) ;;
      claude-*/other) other=$((other + 1)) ;;
    esac
  done < <(tmux list-panes -a -F '#{pane_id} #{s/ /_/:session_name} #{@claude_state}')

  ((other > 0)) && text+="#[fg=red]◆ ${other}  "
  ((busy > 0)) && text+="#[fg=red]● ${busy}  "
  ((idle > 0)) && text+="#[fg=green]○ ${idle}  "
  printf '%s\n' "${text}"
}

open_session() {
  local name
  check_commands claude || {
    wait_key; return
  }
  remember_outer_client
  name="claude-$(pwd | cksum | cut -d ' ' -f 1)"
  # If Claude Code fails, keep the error on the screen until Enter is pressed.
  tmux new-session -A -s "${name}" "claude || read" \; set-option -t "${name}" status off
}

select_session() {
  local list selected pane session
  check_commands claude fzf jq || {
    wait_key; return
  }
  remember_outer_client

  if ! list="$(
    set -o pipefail
    list_sessions
  )"; then
    echo "セッションの一覧を取得できませんでした。"
    wait_key
    return
  fi
  if [[ -z "${list}" ]]; then
    echo "起動中の Claude Code セッションはありません。"
    wait_key
    return
  fi

  selected="$(
    tr '\n\037' '\0\n' <<<"${list}" |
      fzf --read0 --ansi --delimiter='\t' --with-nth=3.. \
        --layout=reverse --padding=1,2 --gap --gap-line=' ' --highlight-line --no-scrollbar \
        --info=inline-right --prompt='❯ ' --pointer='▌' --gutter=' ' --ghost='タイトル、場所、指示で絞り込み' \
        --footer='Enter 開く  Shift-↑↓ スクロール  Ctrl-/ 会話  Esc 閉じる' \
        --footer-border=none --bind='ctrl-/:toggle-preview' \
        --preview="$(printf '%q' "${self}") preview {1} {2}" \
        --preview-window='right,58%,border-left,wrap,follow,<60(down,60%,border-top,wrap,follow)' \
        --color="${fzf_colors}"
  )" || return 0
  pane="$(head -n 1 <<<"${selected}" | cut -f 2)"
  session="$(tmux display-message -p -t "${pane}" '#{session_name}')"

  case "${session}/${caller_session}" in
    # From a Claude Code popup to another one: reuse the popup.
    claude-*/claude-*) tmux switch-client -c "${caller_client}" -t "=${session}" ;;
    claude-*) tmux attach-session -t "=${session}" ;;
    # A normal pane: go there, and close the Claude Code popup if we are in one.
    */claude-*)
      tmux switch-client -c "$(tmux show-options -gqv @claude_outer_client)" -t "${pane}"
      tmux detach-client -t "${caller_client}"
      ;;
    *) tmux switch-client -c "${caller_client}" -t "${pane}" ;;
  esac
}

case "${1:-}" in
  open) open_session ;;
  select) select_session ;;
  list) list_sessions ;;
  preview) preview "$2" "$3" ;;
  status) update_status ;;
  *)
    echo "usage: ${0##*/} open | select | status | list | preview <id> <pane>" >&2
    exit 1
    ;;
esac
