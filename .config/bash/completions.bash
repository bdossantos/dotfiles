# shellcheck shell=bash
# Tab completions: system-wide and mise-installed

# System bash completions
if [[ -r /etc/bash_completion ]]; then
  # shellcheck source=/dev/null
  source /etc/bash_completion
fi

if [[ -r /etc/profile.d/bash_completion.sh ]]; then
  # shellcheck source=/dev/null
  source /etc/profile.d/bash_completion.sh
fi

# bash-completion installed by mise (conda:bash-completion)
_bash_completion="${MISE_DATA_DIR:-${HOME}/.local/share/mise}/installs/conda-bash-completion/latest/share/bash-completion/bash_completion"
if [[ -r "$_bash_completion" ]] && ! declare -F _completion_loader &>/dev/null; then
  # shellcheck source=/dev/null
  source "$_bash_completion"
fi
unset _bash_completion

# consul completions
if command -v consul &>/dev/null; then
  complete -C consul consul
fi

# gh CLI completions (includes gh copilot)
if command -v gh &>/dev/null && ! complete -p gh &>/dev/null; then
  eval "$(gh completion -s bash)"
fi

# kubectl completions (also covers the k alias defined in .aliases)
if command -v kubectl &>/dev/null; then
  if ! declare -F __start_kubectl &>/dev/null; then
    # shellcheck source=/dev/null
    source <(kubectl completion bash)
  fi
  complete -o default -F __start_kubectl k
fi

# scw (Scaleway CLI) completions
if command -v scw &>/dev/null && ! complete -p scw &>/dev/null; then
  eval "$(scw autocomplete script shell=bash)"
fi

# terraform completions
if command -v terraform &>/dev/null; then
  complete -C terraform terraform
fi

# git completions (subcommands, branches, …): bash-completion does not ship
# them, take the first copy found (Xcode CLT, Homebrew, Linux packages)
if ! declare -F __git_main &>/dev/null; then
  for _git_completion in \
    /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash \
    /opt/homebrew/etc/bash_completion.d/git-completion.bash \
    /usr/local/etc/bash_completion.d/git-completion.bash \
    /usr/share/bash-completion/completions/git \
    /usr/share/doc/git/contrib/completion/git-completion.bash; do
    if [[ -r "$_git_completion" ]]; then
      # shellcheck source=/dev/null
      source "$_git_completion"
      break
    fi
  done
  unset _git_completion
fi

# fzf — fuzzy finder (key bindings + ** completion)
# Must come after every completion above: fzf wraps the completion already
# registered for a command (cd, git, ssh, …) and bash-completion would
# otherwise overwrite fzf's.
if command -v fzf &>/dev/null; then
  eval "$(fzf --bash)"
fi
