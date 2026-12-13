# vim: set ft=zsh tw=88 nu ai et ts=2 sw=2:
#------------------------------------------------------------------------------
# Author: 00riddle00 (Tomas Giedraitis)
# Date:   2026-12-14 01:00:41 EET
# Path:   ~/.config/zsh/fzf-key-bindings-customized.zsh
# URL:    https://github.com/00riddle00/dotfiles
#------------------------------------------------------------------------------

# This is a customized version of the fzf key binding ALT-C for zsh. It
# overwrites the function with the same name in /usr/share/fzf/key-bindings.zsh
# Only the line containing "BUFFER="c ..." was added.

# ALT-C - cd into the selected directory
fzf-cd-widget() {
  setopt localoptions pipefail no_aliases 2> /dev/null
  local dir
  dir="$(
    FZF_DEFAULT_COMMAND=${FZF_ALT_C_COMMAND:-} \
      FZF_DEFAULT_OPTS=$(__fzf_defaults "--reverse --walker=dir,follow,hidden --scheme=path" "${FZF_ALT_C_OPTS-} +m") \
      FZF_DEFAULT_OPTS_FILE='' $(__fzfcmd) < /dev/tty
  )"
  if [[ -z ${dir} ]]; then
    zle redisplay
    return 0
  fi
  zle push-line # Clear buffer. Auto-restored on next prompt.
  BUFFER="c ${(q)dir:a}"
  zle accept-line
  local ret=${?}
  unset dir # ensure this doesn't end up appearing in prompt expansion
  zle reset-prompt
  return ${ret}
}
if [[ ${FZF_ALT_C_COMMAND-x} != "" ]]; then
  zle -N fzf-cd-widget
  bindkey -M emacs '\ec' fzf-cd-widget
  bindkey -M vicmd '\ec' fzf-cd-widget
  bindkey -M viins '\ec' fzf-cd-widget
fi

# This is a customized version of the fzf key binding CTRL-R for zsh. It
# overwrites the function with the same name in /usr/share/fzf/key-bindings.zsh
# Only the line containing "fc -R" was added.

# CTRL-R - Paste the selected command from history into the command line
fzf-history-widget() {
  fc -R # Reload the history from the file to ensure the latest history is available
  local selected
  setopt localoptions noglobsubst noposixbuiltins pipefail no_aliases noglob nobash_rematch 2> /dev/null
  # Ensure the module is loaded if not already, and the required features, such
  # as the associative 'history' array, which maps event numbers to full history
  # lines, are set. Also, make sure Perl is installed for multi-line output.
  if zmodload -F zsh/parameter p:{commands,history} 2> /dev/null && ((${+commands[perl]})); then
    selected="$(printf '%s\t%s\000' "${(kv)history[@]}" \
      | perl -0 -ne 'if (!$seen{(/^\s*[0-9]+\**\t(.*)/s, $1)}++) { s/\n/\n\t/g; print; }' \
      | FZF_DEFAULT_OPTS=$(__fzf_defaults "" "-n2..,.. --scheme=history --bind=ctrl-r:toggle-sort --wrap-sign '\t↳ ' --highlight-line ${FZF_CTRL_R_OPTS-} --query=${(qqq)LBUFFER} +m --read0") \
      FZF_DEFAULT_OPTS_FILE='' $(__fzfcmd))"
  else
    selected="$(fc -rl 1 | awk '{ cmd=$0; sub(/^[ \t]*[0-9]+\**[ \t]+/, "", cmd); if (!seen[cmd]++) print $0 }' \
      | FZF_DEFAULT_OPTS=$(__fzf_defaults "" "-n2..,.. --scheme=history --bind=ctrl-r:toggle-sort --wrap-sign '\t↳ ' --highlight-line ${FZF_CTRL_R_OPTS-} --query=${(qqq)LBUFFER} +m") \
      FZF_DEFAULT_OPTS_FILE='' $(__fzfcmd))"
  fi
  local ret=${?}
  if [[ -n "${selected}" ]]; then
    if [[ $(awk '{print $1; exit}' <<< "${selected}") =~ ^[1-9][0-9]* ]]; then
      zle vi-fetch-history -n "${MATCH}"
    else # selected is a custom query, not from history
      LBUFFER="${selected}"
    fi
  fi
  zle reset-prompt
  return ${ret}
}
