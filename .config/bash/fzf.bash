# shellcheck shell=bash
# fzf — fuzzy finder shell integration (key bindings, ** completion, previews)
#
# Must be sourced after completions.bash: fzf wraps the completion already
# registered for each command (cd, git, ssh, …), and bash-completion would
# otherwise overwrite fzf's wrappers.

if command -v fzf &>/dev/null; then
  # Use fd for **<TAB> path and directory completion (respects .gitignore and
  # excludes .git), falling back to find on hosts without fd.
  _fzf_compgen_path() {
    if command -v fd &>/dev/null; then
      fd --hidden --follow --exclude .git . "$1"
    else
      find -L "$1" -mindepth 1 \
        \( -path '*/.git' -o -path '*/node_modules' \) -prune \
        -o -print 2>/dev/null
    fi
  }

  _fzf_compgen_dir() {
    if command -v fd &>/dev/null; then
      fd --type d --hidden --follow --exclude .git . "$1"
    else
      find -L "$1" -mindepth 1 \
        \( -path '*/.git' -o -path '*/node_modules' \) -prune \
        -o -type d -print 2>/dev/null
    fi
  }

  # Context-aware previews for **<TAB> completion
  _fzf_comprun() {
    local cmd=$1
    shift

    case "$cmd" in
      cd)
        fzf --preview 'eza --tree --color=always --level=2 -- {} 2>/dev/null || tree -C -L 2 {} 2>/dev/null || ls -la -- {}' \
          --preview-window='right:50%:border-left' "$@"
        ;;
      export | unset)
        fzf --preview "eval 'echo \$'{}" \
          --preview-window='down:3:wrap' "$@"
        ;;
      ssh)
        fzf --preview 'ssh -G {} 2>/dev/null | head -n 40' \
          --preview-window='right:50%:border-left' "$@"
        ;;
      kill)
        # Preserve fzf's built-in process preview
        fzf "$@"
        ;;
      *)
        fzf --preview 'if [ -d {} ]; then eza --tree --color=always --level=2 -- {} 2>/dev/null || tree -C -L 2 {} 2>/dev/null || ls -la -- {}; elif [ -f {} ]; then bat --style=numbers,changes --color=always --line-range=:500 -- {} 2>/dev/null || head -n 100 -- {}; fi' \
          --preview-window='right:50%:border-left' "$@"
        ;;
    esac
  }

  # Load fzf's built-in key bindings (Ctrl-T, Ctrl-R, Alt-C) and ** completion
  eval "$(fzf --bash)"

  # Register **<TAB> path completion for modern tools not in fzf's default list
  # (critical for eza because ls/l/la/lt alias to eza under progcomp_alias)
  if declare -F _fzf_setup_completion &>/dev/null; then
    _fzf_setup_completion path eza rg fd
  fi

  # Ghostty keeps macos-option-as-alt = false for AZERTY symbols, and vi mode
  # with keyseq-timeout=20 makes Esc+c unreachable. Expose fzf's directory-jump
  # widget (\ec) on Ctrl-O instead (also unbound in Zellij normal mode).
  # On macOS, the tty driver defaults discard=^O and swallows Ctrl-O before
  # readline sees it, so undefine discard when stdin is a terminal.
  if [[ $- == *i* ]]; then
    [[ -t 0 ]] && stty discard undef 2>/dev/null
    if [[ -n "${FZF_ALT_C_COMMAND-x}" ]]; then
      bind -m emacs-standard '"\C-o": "\ec"'
      bind -m vi-command '"\C-o": "\C-z\ec\C-z"'
      bind -m vi-insert '"\C-o": "\C-z\ec\C-z"'
    fi
  fi
fi
