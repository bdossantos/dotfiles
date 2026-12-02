# shellcheck shell=bash
# Zellij: auto-attach to (or create) a session from interactive local shells
#
# Must be sourced last by ~/.bashrc: attaching hands the terminal over to
# zellij, so tools, prompt, ssh-agent, aliases and ~/.extra have to be loaded
# before. Shells spawned inside a session skip this module, zellij exports
# $ZELLIJ in them.

# The generated script already ignores non-interactive shells, `bash -c`,
# nested sessions and non-TTY stdin; the checks below only avoid forking
# `zellij` for shells where it would be a no-op, and cover what it does not:
#   - no auto-start over SSH (it would nest inside the local session)
#   - zellij is optional, skip when it is not installed
if [[ $- == *i* ]] && [[ -z "${ZELLIJ}" ]] && [[ -z "${SSH_CONNECTION}" ]] &&
  command -v zellij &>/dev/null; then
  # Attach to the existing session instead of starting a new one each time
  export ZELLIJ_AUTO_ATTACH=true
  eval "$(zellij setup --generate-auto-start bash)"
fi
