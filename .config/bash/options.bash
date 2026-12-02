# shellcheck shell=bash
# Bash shell options
#
# Options newer than bash 3.2 (the macOS /bin/bash that ~/.zshrc falls back to
# when mise's bash is missing) are silenced with `2>/dev/null`: ~/.bashrc must
# not output anything.

# vi keybindings at the command line
set -o vi

# append to history file instead of overwriting it
shopt -s histappend

# save multi-line commands as a single history entry
shopt -s cmdhist

# ...keeping their newlines instead of joining them with `;`
shopt -s lithist

# a failed history substitution (!foo) is left in the buffer for re-editing
shopt -s histreedit

# auto-correct minor cd misspellings
shopt -s cdspell

# include dotfiles in pathname expansion (globbing)
shopt -s dotglob

# expand aliases in interactive shells
shopt -s expand_aliases

# enable extended glob patterns: !(pat), +(pat), ?(pat), @(pat), *(pat)
shopt -s extglob

# case-insensitive glob matching
shopt -s nocaseglob

# enable ** recursive globbing (e.g. ls **/*.rb)
shopt -s globstar 2>/dev/null

# update LINES/COLUMNS after each command (fixes resize artefacts)
shopt -s checkwinsize

# cd by typing a path alone, without the cd command
shopt -s autocd 2>/dev/null

# spell-correction for directory tab-completion
shopt -s dirspell 2>/dev/null

# aliases inherit the completion of the command they wrap (bash >= 5.0)
shopt -s progcomp_alias 2>/dev/null

# show history expansion result in readline buffer before executing
shopt -s histverify
