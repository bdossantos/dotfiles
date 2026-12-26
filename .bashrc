# shellcheck shell=bash
# shellcheck disable=SC1090,SC1091
# ~/.bashrc — thin loader; all logic lives in ~/.config/bash/*.bash

# Ensure local user-installed tools are available in non-login shells too.
if [[ ":${PATH}:" != *":${HOME}/.local/bin:"* ]]; then
  export PATH="${HOME}/.local/bin:${PATH}"
fi

_bash_config="${HOME}/.config/bash"

# 1. Shell options (shopt, set -o vi, …)
[[ -r "${_bash_config}/options.bash" ]] && source "${_bash_config}/options.bash"

# 2. Tool integrations — mise, zoxide, direnv, gcloud, nomad; must
#    precede prompt.bash (so mise-managed starship is on PATH) and history.bash
[[ -r "${_bash_config}/tools.bash" ]] && source "${_bash_config}/tools.bash"

# 3. Terminal title — smart OSC 2 pane/window titles inside Zellij and over SSH;
#    must precede prompt.bash so starship preserves PROMPT_COMMAND and (on
#    bash < 4.4) wraps the DEBUG trap instead of clobbering it
[[ -r "${_bash_config}/title.bash" ]] && source "${_bash_config}/title.bash"

# 4. Prompt — Ghostty integration + starship (sets PROMPT_COMMAND)
[[ -r "${_bash_config}/prompt.bash" ]] && source "${_bash_config}/prompt.bash"

# 5. History — prepends 'history -a' to PROMPT_COMMAND; must run after all
#    other PROMPT_COMMAND setters (mise, direnv, starship, …)
[[ -r "${_bash_config}/history.bash" ]] && source "${_bash_config}/history.bash"

# 6. Tab completions (system, mise, git)
[[ -r "${_bash_config}/completions.bash" ]] && source "${_bash_config}/completions.bash"

# 7. fzf — key bindings, ** completion, previews and Ctrl-O directory jump;
#    must run after completions.bash so fzf wraps every registered completion
[[ -r "${_bash_config}/fzf.bash" ]] && source "${_bash_config}/fzf.bash"

# 8. SSH agent — auto-start / attach
[[ -r "${_bash_config}/ssh_agent.bash" ]] && source "${_bash_config}/ssh_agent.bash"

# Aliases and shell functions
if [[ -f "${HOME}/.aliases" ]]; then
  source "${HOME}/.aliases"
fi

# ~/.extra — machine-local settings not committed to the repo
if [[ -f "${HOME}/.extra" ]]; then
  source "${HOME}/.extra"
fi

# 9. Zellij — auto-attach / start a session; must stay last, it takes over the
#    terminal (interactive local shells only, see the module)
[[ -r "${_bash_config}/zellij.bash" ]] && source "${_bash_config}/zellij.bash"

unset _bash_config
