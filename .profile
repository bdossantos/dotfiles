# shellcheck shell=bash
# Where `mise bootstrap packages` installs brew-cask apps, and the user-owned
# prefix where it records them (the default, /opt/homebrew, needs sudo)
export MISE_BREW_CASK_OPT_APPDIR="${HOME}/Applications"
export MISE_SYSTEM_BREW_PREFIX="${HOME}/.local/share/mise-casks"

# PATH
export PATH="$HOME/.local/share/mise/shims:$MISE_SYSTEM_BREW_PREFIX/bin:$HOME/.local/bin:$HOME/bin:/usr/local/bin:/usr/local/sbin:$PATH"

# XDG_CONFIG_DIR
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"

# Default locale: prefer en_US.UTF-8 when available, otherwise fall back to
# C.UTF-8 / C. Leave LC_ALL unset so per-category overrides work and minimal
# Linux hosts are not forced to an uninstalled locale.
if command -v locale >/dev/null 2>&1; then
  _available_locales="$(locale -a 2>/dev/null)"
  if printf '%s\n' "${_available_locales}" | grep -qiE '^en_US\.utf-?8$'; then
    export LANG='en_US.UTF-8'
  elif printf '%s\n' "${_available_locales}" | grep -qiE '^C\.utf-?8$'; then
    export LANG='C.UTF-8'
  else
    export LANG='C'
  fi
  unset _available_locales
else
  export LANG='C.UTF-8'
fi

# default editor
export EDITOR='vim'
export VISUAL='vim'

if command -v nvim &>/dev/null; then
  export EDITOR='nvim'
  export VISUAL='nvim'
fi

# history
export HISTFILE="${HOME}/.bash_history"
export HISTSIZE=32768
export HISTFILESIZE=$HISTSIZE
export HISTCONTROL='ignoreboth:erasedups'
export HISTIGNORE='ls:cd:cd -:pwd:exit:date:*--help:vault*:*VAULT_TOKEN*:*NOMAD_TOKEN*:*CONSUL_HTTP_TOKEN*'
export HISTTIMEFORMAT='%h/%d -- %H:%M:%S '

# pager
export PAGER='less'

# Set the default Less options.
# # Mouse-wheel scrolling has been disabled by -X (disable screen clearing).
# # Remove -X and -F (exit if the content fits on one screen) to enable it.
export LESS='-F -g -i -M -R -S -w -X -z-4'

# Set the Less input preprocessor.
# Try both `lesspipe` and `lesspipe.sh` as either might exist on a system.
if less_pipe=$(command -v lesspipe); then
  eval "$($less_pipe)"
elif less_pipe=$(command -v lesspipe.sh); then
  eval "$($less_pipe)"
fi

# Don't clear the screen after quitting a manual page
# Use bat for syntax-highlighted man pages when available, otherwise fall back
if command -v bat >/dev/null 2>&1; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
else
  export MANPAGER='less -X'
fi

# color scheme
# Keep the terminal's own TERM value (e.g. `xterm-ghostty`) when its terminfo
# entry is available, unless it is plain 8-color `xterm`. Leave `dumb`
# untouched for non-interactive/dumb terminals. Otherwise fall back to
# `xterm-256color`, then `xterm`, to avoid "unknown terminal type" errors
# from ncurses-based tools (less, git log, rg, etc.) on hosts lacking the
# terminal's terminfo entry.
if [ "${TERM}" != 'dumb' ]; then
  if [ -z "${TERM}" ] || [ "${TERM}" = 'xterm' ] || ! infocmp "${TERM}" >/dev/null 2>&1; then
    if infocmp xterm-256color >/dev/null 2>&1; then
      export TERM='xterm-256color'
    else
      export TERM='xterm'
    fi
  fi

  # Enable BSD/macOS CLI colors
  export CLICOLOR=1

  # Advertise 24-bit truecolor for modern terminals (skip Apple Terminal.app)
  if [ -z "${COLORTERM}" ] && [ "${TERM_PROGRAM}" != 'Apple_Terminal' ]; then
    case "${TERM}" in
      *-256color | xterm-ghostty | xterm-kitty | alacritty | wezterm)
        export COLORTERM='truecolor'
        ;;
    esac
  fi
fi
export BAT_THEME='Dracula'

# ripgrep — global configuration file (rg does not read one automatically)
if [ -r "${XDG_CONFIG_HOME}/ripgrep/config" ]; then
  export RIPGREP_CONFIG_PATH="${XDG_CONFIG_HOME}/ripgrep/config"
fi

# enable cheat syntax highlighting
export CHEATCOLORS=true

# speed up building ruby
export RUBY_CONFIGURE_OPTS='--disable-install-rdoc --disable-install-ri'

# ruby build cache path
export RUBY_BUILD_CACHE_PATH="${HOME}/.rubies/cache"

# Allow bundler to use all the cores for parallel installation
export BUNDLE_JOBS=4

# Go
export GOPATH="${HOME}/Code/go"
export PATH="$PATH:$GOPATH/bin"

# MySQL prompt
export MYSQL_PS1='(\D) \u@\h [\d] > '

# fzf — default sources (prefer fd so Ctrl-T / Alt-C / ** respect .gitignore
# and exclude .git; fall back to rg for files when fd is unavailable)
if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND='fd --strip-cwd-prefix --hidden --follow --exclude .git'
  export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
elif command -v rg >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="rg --files --hidden --follow --glob '!.git'"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# fzf — global UI and Dracula theme (keep file-specific --preview out of
# FZF_DEFAULT_OPTS so non-file consumers like kubectx, kubens, zoxide and
# nomad-* do not render a broken preview pane)
export FZF_DEFAULT_OPTS="
  --height=60%
  --layout=reverse
  --border=rounded
  --info=inline-right
  --marker='✓'
  --pointer='▶'
  --prompt='❯ '
  --bind='ctrl-f:preview-page-down,ctrl-b:preview-page-up,ctrl-/:toggle-preview,ctrl-o:toggle-preview'
  --color=fg:#f8f8f2,bg:#282a36,hl:#bd93f9
  --color=fg+:#f8f8f2,bg+:#44475a,hl+:#bd93f9
  --color=info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6
  --color=marker:#ff79c6,spinner:#ffb86c,header:#6272a4
  --color=border:#6272a4,gutter:#282a36,label:#f8f8f2,query:#f8f8f2
"

# fzf — widget-specific previews and actions
_fzf_dir_preview='eza --tree --color=always --level=2 -- {} 2>/dev/null || tree -C -L 2 {} 2>/dev/null || ls -la -- {}'
_fzf_file_preview='bat --style=numbers,changes --color=always --line-range=:500 -- {} 2>/dev/null || head -n 100 -- {}'
_fzf_path_preview="if [ -d {} ]; then ${_fzf_dir_preview}; elif [ -f {} ]; then ${_fzf_file_preview}; fi"

export FZF_CTRL_T_OPTS="--preview '${_fzf_path_preview}' --preview-window='right:50%:border-left' --header='CTRL-O: toggle preview · CTRL-F/B: scroll'"
export FZF_ALT_C_OPTS="--preview '${_fzf_dir_preview}' --preview-window='right:50%:border-left' --header='CTRL-O: toggle preview · CTRL-F/B: scroll'"

_fzf_clip=''
if command -v pbcopy >/dev/null 2>&1; then
  _fzf_clip='pbcopy'
elif command -v wl-copy >/dev/null 2>&1; then
  _fzf_clip='wl-copy'
elif command -v xclip >/dev/null 2>&1; then
  _fzf_clip='xclip -selection clipboard'
fi
if [ -n "$_fzf_clip" ]; then
  export FZF_CTRL_R_OPTS="--preview 'echo {2..}' --preview-window='down:3:hidden:wrap' --header='CTRL-O: toggle preview · CTRL-Y: copy' --bind 'ctrl-y:execute-silent(echo -n {2..} | ${_fzf_clip})+abort'"
else
  export FZF_CTRL_R_OPTS="--preview 'echo {2..}' --preview-window='down:3:hidden:wrap' --header='CTRL-O: toggle preview'"
fi

unset _fzf_dir_preview _fzf_file_preview _fzf_path_preview _fzf_clip

# Temporary Files
if [ ! -d "$TMPDIR" ]; then
  export TMPDIR="/tmp/${USER}"
  mkdir -p "$TMPDIR"
  chmod 0700 "$TMPDIR"
fi

# Set this to false to turn off version control status checking within the prompt for all themes
export SCM_CHECK=true

# Don't check mail when opening terminal.
unset MAILCHECK

# Unset KUBECONFIG, config is defined in each .envrc files
export KUBECONFIG=/dev/null

# Set default platform for docker buildx
export DOCKER_DEFAULT_PLATFORM=linux/amd64
