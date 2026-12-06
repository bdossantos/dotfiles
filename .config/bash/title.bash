# shellcheck shell=bash
# Terminal title: smart OSC 2 pane/window titles inside Zellij and over SSH
#
# Must be sourced before prompt.bash so that:
#   - starship preserves our PROMPT_COMMAND entry in STARSHIP_PROMPT_COMMAND
#   - on bash >= 4.4, starship prepends to PS0 while keeping our PS0 arming hook
#   - on bash < 4.4, starship wraps our DEBUG trap instead of overwriting it
#
# Set DOTFILES_NO_TITLE=1 to disable. Set TERM_TITLE_MAX_LEN to adjust width.

if [[ $- != *i* ]] || [[ "${TERM:-dumb}" == "dumb" ]] ||
  [[ -n "${DOTFILES_NO_TITLE:-}" ]] ||
  { [[ -z "${ZELLIJ:-}" ]] && [[ -z "${SSH_CONNECTION:-}" ]]; }; then
  return 0
fi

_term_title_max_len="${TERM_TITLE_MAX_LEN:-32}"
_term_title_armed=0
_term_title_use_ps0=0
_term_title_out=""
_term_title_arg=""
_term_title_arg_idx=0

# Sanitize, optionally prefix with SSH short hostname, and truncate into
# $_term_title_out. Returns 1 if empty after sanitization.
_term_title_prepare() {
  local title="$1"
  local max_len="${_term_title_max_len}"

  # Strip control characters (ESC, BEL, newlines, ...) to avoid OSC injection.
  title="${title//[[:cntrl:]]/ }"
  title="${title#"${title%%[![:space:]]*}"}"
  title="${title%"${title##*[![:space:]]}"}"
  [[ -n "$title" ]] || return 1

  if [[ -n "${SSH_CONNECTION:-}" ]]; then
    local host="${HOSTNAME%%.*}"
    [[ -n "$host" ]] && title="${host}: ${title}"
  fi

  if ((${#title} > max_len && max_len > 3)); then
    title="${title:0:max_len-3}..."
  fi

  _term_title_out="$title"
}

# Emit OSC 2 to the controlling terminal so redirected command stdout is never
# corrupted. Silently skips emission when no controlling terminal is available.
_term_title_emit() {
  _term_title_prepare "$1" || return 0
  { printf '\033]2;%s\007' "$_term_title_out" >/dev/tty; } 2>/dev/null || return 0
}

# Format a compact idle label for $PWD into $_term_title_out (zero forks).
_term_title_format_idle() {
  local pwd="${PWD:-}"
  local dir="$pwd"
  local repo=""

  if [[ -z "$pwd" ]]; then
    _term_title_out="bash"
    return 0
  fi

  if [[ "$pwd" == "$HOME" ]]; then
    _term_title_out="~"
    return 0
  fi

  if [[ "$pwd" == "/" ]]; then
    _term_title_out="/"
    return 0
  fi

  # Walk up to detect a git repo root without forking git. Stop before $HOME
  # so a stray ~/.git does not shadow unrelated directories under $HOME.
  while [[ -n "$dir" && "$dir" != "/" && "$dir" != "$HOME" ]]; do
    if [[ -e "${dir}/.git" ]]; then
      repo="${dir##*/}"
      break
    fi
    dir="${dir%/*}"
  done

  local base="${pwd##*/}"

  if [[ -n "$repo" ]]; then
    if [[ "$pwd" == "$dir" ]]; then
      _term_title_out="$repo"
    else
      _term_title_out="${repo}/${base}"
    fi
    return 0
  fi

  local parent="${pwd%/*}"
  if [[ "$parent" == "$HOME" ]]; then
    # shellcheck disable=SC2088
    _term_title_out="~/${base}"
  elif [[ -z "$parent" ]]; then
    _term_title_out="/${base}"
  else
    _term_title_out="${parent##*/}/${base}"
  fi
}

# Check whether $1 matches a bar-separated list of flags in $2.
_term_title_matches_flag() {
  [[ -n "$2" ]] && [[ "|${2}|" == *"|${1}|"* ]]
}

# Tokenize a single command line into _term_title_tokens without globbing or
# eval, re-joining simple quoted strings and stripping redirections.
_term_title_tokenize() {
  local line="${1%%$'\n'*}"
  local -a raw=()
  local IFS=$' \t'
  read -r -a raw <<<"$line"

  _term_title_tokens=()
  local i=0 n="${#raw[@]}" tok quote merged
  while ((i < n)); do
    tok="${raw[i]}"
    ((i++))

    # Re-join whitespace-split quoted strings ("..." or '...').
    quote=""
    if [[ "$tok" == \"* && "$tok" != *\" ]] ||
      [[ "$tok" == *=\"* && "$tok" != *\" ]]; then
      quote='"'
    elif [[ "$tok" == \'* && "$tok" != *\' ]] ||
      [[ "$tok" == *=\'* && "$tok" != *\' ]]; then
      quote="'"
    fi
    if [[ -n "$quote" ]]; then
      merged="$tok"
      while ((i < n)); do
        merged+=" ${raw[i]}"
        ((i++))
        [[ "$merged" == *"$quote" ]] && break
      done
      tok="$merged"
    fi

    # Strip matching outer quotes.
    if [[ "$tok" == \"*\" && ${#tok} -ge 2 ]]; then
      tok="${tok#\"}"
      tok="${tok%\"}"
    elif [[ "$tok" == \'*\' && ${#tok} -ge 2 ]]; then
      tok="${tok#\'}"
      tok="${tok%\'}"
    fi

    # Skip standalone redirection operators and their target token.
    case "$tok" in
      ">" | ">>" | "<" | "<<" | "<<<" | "&>" | "&>>" | "<>" | ">|" | \
        [0-9]">" | [0-9]">>" | [0-9]"<" | [0-9]"<>" | [0-9]">|")
        ((i++))
        continue
        ;;
      [0-9]">"* | [0-9]"<"* | ">"* | "<"* | "&>"*)
        continue
        ;;
    esac

    _term_title_tokens+=("$tok")
  done
}

# Find the first positional argument starting at index $1 in _term_title_tokens.
# $2: pipe-separated flags that consume the next token as their value
# $3: set to 1 to skip KEY=val tokens (e.g. make VAR=val target)
# Sets _term_title_arg and _term_title_arg_idx.
_term_title_first_arg() {
  local j="$1"
  local val_flags="${2:-}"
  local skip_assign="${3:-0}"
  local n="${#_term_title_tokens[@]}"
  local tok

  _term_title_arg=""
  _term_title_arg_idx="$n"

  while ((j < n)); do
    tok="${_term_title_tokens[j]}"
    if [[ "$tok" == "--" ]]; then
      ((j++))
      if ((j < n)); then
        _term_title_arg="${_term_title_tokens[j]}"
        _term_title_arg_idx="$j"
        return 0
      fi
      return 1
    fi
    if _term_title_matches_flag "$tok" "$val_flags"; then
      ((j += 2))
      continue
    fi
    if [[ "$tok" == -* ]]; then
      ((j++))
      continue
    fi
    if ((skip_assign)) && [[ "$tok" == [A-Za-z_]*=* ]]; then
      ((j++))
      continue
    fi
    _term_title_arg="$tok"
    _term_title_arg_idx="$j"
    return 0
  done

  return 1
}

# Find the last positional argument starting at index $1 (useful for tail/bat).
_term_title_last_arg() {
  local j="$1"
  local val_flags="${2:-}"
  local n="${#_term_title_tokens[@]}"
  local tok found="" found_idx="$n" after_dd=0

  while ((j < n)); do
    tok="${_term_title_tokens[j]}"
    if ((! after_dd)) && [[ "$tok" == "--" ]]; then
      after_dd=1
      ((j++))
      continue
    fi
    if ((! after_dd)) && _term_title_matches_flag "$tok" "$val_flags"; then
      ((j += 2))
      continue
    fi
    if ((! after_dd)) && [[ "$tok" == -* ]]; then
      ((j++))
      continue
    fi
    found="$tok"
    found_idx="$j"
    ((j++))
  done

  _term_title_arg="$found"
  _term_title_arg_idx="$found_idx"
  [[ -n "$found" ]]
}

# Extract a short display basename for file/path arguments.
_term_title_basename() {
  local p="$1"
  while [[ "$p" == */ && "$p" != "/" ]]; do
    p="${p%/}"
  done
  if [[ "$p" == "/" ]]; then
    _term_title_arg="/"
  else
    _term_title_arg="${p##*/}"
  fi
}

# Format a running command into $_term_title_out. Returns 1 to skip emitting.
_term_title_format_cmd() {
  local -a _term_title_tokens=()
  _term_title_tokenize "$1"

  local n="${#_term_title_tokens[@]}"
  ((n > 0)) || return 1

  local idx=0 prefix="" last_wrapper="" tok prog
  local watch_exec=0 saw_watch=0 watch_cmd="" j=0

  # Unwrap leading env assignments and transparent wrapper commands.
  while ((idx < n)); do
    tok="${_term_title_tokens[idx]}"

    if [[ "$tok" == [A-Za-z_]*=* ]]; then
      ((idx++))
      continue
    fi

    prog="${tok##*/}"
    case "$prog" in
      sudo)
        last_wrapper="sudo"
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            --)
              ((idx++))
              break
              ;;
            -C | -D | -g | -h | -p | -R | -r | -T | -t | -U | -u | \
              --chdir | --close-from | --group | --host | --prompt | \
              --chroot | --role | --command-timeout | --type | \
              --other-user | --user)
              ((idx += 2))
              ;;
            -*)
              ((idx++))
              ;;
            [A-Za-z_]*=*)
              ((idx++))
              ;;
            *)
              break
              ;;
          esac
        done
        ;;
      env)
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            --)
              ((idx++))
              break
              ;;
            -u | -C | --unset | --chdir)
              ((idx += 2))
              ;;
            -S | --split-string)
              ((idx += 2))
              _term_title_out="${prefix}env"
              return 0
              ;;
            -S* | --split-string=*)
              _term_title_out="${prefix}env"
              return 0
              ;;
            -*)
              ((idx++))
              ;;
            [A-Za-z_]*=*)
              ((idx++))
              ;;
            *)
              break
              ;;
          esac
        done
        ;;
      caffeinate)
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            -t | -w) ((idx += 2)) ;;
            -*) ((idx++)) ;;
            *) break ;;
          esac
        done
        ;;
      command | builtin | exec | nohup | time)
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            --)
              ((idx++))
              break
              ;;
            -a) ((idx += 2)) ;;
            -*) ((idx++)) ;;
            *) break ;;
          esac
        done
        ;;
      nice)
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            -n | --adjustment) ((idx += 2)) ;;
            -*) ((idx++)) ;;
            *) break ;;
          esac
        done
        ;;
      timeout | gtimeout)
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            -k | -s | --kill-after | --signal) ((idx += 2)) ;;
            -*) ((idx++)) ;;
            *) break ;;
          esac
        done
        # Skip the duration positional argument.
        ((idx < n)) && ((idx++))
        ;;
      watch)
        if ((saw_watch)); then
          _term_title_out="watch"
          return 0
        fi
        saw_watch=1
        watch_exec=0
        watch_cmd=""
        prefix="watch "
        ((idx++))
        while ((idx < n)); do
          tok="${_term_title_tokens[idx]}"
          case "$tok" in
            --)
              ((idx++))
              break
              ;;
            -n | --interval | -q | --equexit)
              ((idx += 2))
              ;;
            -x | --exec)
              watch_exec=1
              ((idx++))
              ;;
            -*)
              ((idx++))
              ;;
            *)
              break
              ;;
          esac
        done
        if ((idx >= n)); then
          _term_title_out="watch"
          return 0
        fi
        # Without -x/--exec, watch joins all remaining arguments with spaces
        # and runs them via sh -c. Re-parse the complete watched command so
        # quoted segments like `watch 'curl -u a:b' https://...` still go
        # through unwrapping and redaction; bail to "watch" when ambiguous.
        if ((! watch_exec)); then
          for ((j = idx; j < n; j++)); do
            ((j > idx)) && watch_cmd+=" "
            watch_cmd+="${_term_title_tokens[j]}"
          done
          case "$watch_cmd" in
            *";"* | *"|"* | *"&"* | *'`'* | *'$'* | *"\\"* | *"("* | *")"*)
              _term_title_out="watch"
              return 0
              ;;
          esac
          _term_title_tokenize "$watch_cmd"
          idx=0
          n="${#_term_title_tokens[@]}"
        fi
        ;;
      *)
        break
        ;;
    esac
  done

  if ((idx >= n)); then
    if [[ -n "$last_wrapper" ]]; then
      _term_title_out="${prefix}${last_wrapper}"
      return 0
    fi
    return 1
  fi

  tok="${_term_title_tokens[idx]}"
  # Never treat an unparsed multi-word string as an executable name.
  if [[ "$tok" == *[[:space:]]* ]] && [[ ! -x "$tok" ]]; then
    if [[ -n "$prefix" ]]; then
      _term_title_out="${prefix% }"
      return 0
    fi
    return 1
  fi

  prog="${tok##*/}"
  ((idx++))

  # Normalize aliases/wrappers to their canonical names.
  case "$prog" in
    hub) prog="git" ;;
    gmake) prog="make" ;;
  esac

  # Skip instant/trivial shell builtins and directory/listing noise
  # (unless wrapped in `watch`, which runs continuously).
  if [[ -z "$prefix" ]]; then
    case "$prog" in
      cd | z | zi | pushd | popd | pwd | clear | cls | ls | eza | ll | la | l | lt | \
        true | false | : | echo | printf | export | unset | alias | unalias | \
        type | which | history | jobs | bg | fg | exit | logout | return | \
        source | . | set | shopt | eval | read | hash)
        return 1
        ;;
    esac
  fi

  local sub="" sub2="" target="" title="" val_flags=""
  local remote="" short="" mod="" ctx=""

  case "$prog" in
    ssh | mosh)
      val_flags="-B|-b|-c|-D|-E|-e|-F|-I|-i|-J|-L|-l|-m|-O|-o|-p|-Q|-R|-S|-W|-w"
      if _term_title_first_arg "$idx" "$val_flags"; then
        title="${prog} ${_term_title_arg}"
      else
        title="$prog"
      fi
      ;;

    scp | rsync)
      j="$idx"
      remote=""
      while ((j < n)); do
        tok="${_term_title_tokens[j]}"
        if [[ "$tok" != -* && "$tok" == *:* && "$tok" != *://* ]]; then
          remote="${tok%%:*}"
          break
        fi
        ((j++))
      done
      if [[ -n "$remote" ]]; then
        title="${prog} ${remote}"
      elif _term_title_first_arg "$idx" "-P|-F|-i|-o|-e|--rsh|--exclude|--include"; then
        _term_title_basename "$_term_title_arg"
        title="${prog} ${_term_title_arg}"
      else
        title="$prog"
      fi
      ;;

    kubectl)
      val_flags="-n|--namespace|--context|--kubeconfig|--cluster|--user|-s|--server|--as|--as-group|--as-uid|--token|--username|--password|--client-certificate|--client-key|--certificate-authority|--tls-server-name|-o|--output|-l|--selector|-c|--container|--since|--tail"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        case "$sub" in
          apply | create | delete | diff | replace | patch)
            val_flags="${val_flags}|-f|--filename"
            ;;
        esac
        if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
          target="$_term_title_arg"
          if [[ "$target" == /* || "$target" == .* ]]; then
            _term_title_basename "$target"
            target="$_term_title_arg"
          fi
          title="k ${sub} ${target}"
        else
          title="k ${sub}"
        fi
      else
        title="k"
      fi
      ;;

    helm)
      val_flags="-n|--namespace|--kube-context|--kubeconfig|--kube-apiserver|--kube-token|--kube-ca-file|--kube-as-user|--kube-as-group|--username|--password|--ca-file|--cert-file|--key-file|--registry-config|--repository-cache|--repository-config|-f|--values|--set|--set-string|--set-file|--version|--repo|-o|--output"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
          target="$_term_title_arg"
          if [[ "$target" == /* || "$target" == .* ]]; then
            _term_title_basename "$target"
            target="$_term_title_arg"
          fi
          title="helm ${sub} ${target}"
        else
          title="helm ${sub}"
        fi
      else
        title="helm"
      fi
      ;;

    terraform | tofu)
      short="$prog"
      [[ "$prog" == "terraform" ]] && short="tf"
      if _term_title_first_arg "$idx"; then
        sub="$_term_title_arg"
        case "$sub" in
          state | workspace | providers)
            if _term_title_first_arg "$((_term_title_arg_idx + 1))"; then
              title="${short} ${sub} ${_term_title_arg}"
            else
              title="${short} ${sub}"
            fi
            ;;
          *)
            title="${short} ${sub}"
            ;;
        esac
      else
        title="$short"
      fi
      ;;

    packer)
      if _term_title_first_arg "$idx"; then
        sub="$_term_title_arg"
        val_flags="-var|-var-file|-only|-except"
        if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
          _term_title_basename "$_term_title_arg"
          title="packer ${sub} ${_term_title_arg}"
        else
          title="packer ${sub}"
        fi
      else
        title="packer"
      fi
      ;;

    docker | podman)
      val_flags="-H|--host|-c|--context|--config|-l|--log-level|--tlscacert|--tlscert|--tlskey"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        case "$sub" in
          compose | buildx | container | image | volume | network | system | \
            context | manifest | plugin | swarm | service | stack | secret | config)
            val_flags="-f|--file|-p|--project-name|--profile|--env-file|--builder"
            if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
              title="${prog} ${sub} ${_term_title_arg}"
            else
              title="${prog} ${sub}"
            fi
            ;;
          logs)
            val_flags="--tail|--since|--until|-n"
            if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
              title="${prog} ${sub} ${_term_title_arg}"
            else
              title="${prog} ${sub}"
            fi
            ;;
          exec | run | pull | push | inspect | restart | stop | start | rm | attach)
            val_flags="-e|--env|--env-file|-v|--volume|-p|--publish|--name|--network|-w|--workdir|-u|--user|--entrypoint|--platform|--restart|--mount|-l|--label|-h|--hostname"
            if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
              title="${prog} ${sub} ${_term_title_arg}"
            else
              title="${prog} ${sub}"
            fi
            ;;
          build)
            val_flags="-f|--file|-t|--tag|--target|--platform|--build-arg|-o|--output"
            if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
              _term_title_basename "$_term_title_arg"
              title="${prog} ${sub} ${_term_title_arg}"
            else
              title="${prog} ${sub}"
            fi
            ;;
          *)
            title="${prog} ${sub}"
            ;;
        esac
      else
        title="$prog"
      fi
      ;;

    git)
      val_flags="-C|-c|--git-dir|--work-tree|--namespace|--config-env"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        case "$sub" in
          checkout | switch | merge | rebase | cherry-pick | worktree | stash | \
            remote | submodule | bisect)
            val_flags="-m|--onto|-s|-S|--strategy|-X"
            if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
              title="git ${sub} ${_term_title_arg}"
            else
              title="git ${sub}"
            fi
            ;;
          *)
            title="git ${sub}"
            ;;
        esac
      else
        title="git"
      fi
      ;;

    gh)
      val_flags="-R|--repo|-H|--hostname|--jq|-q|-t|--template|--json"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
          title="gh ${sub} ${_term_title_arg}"
        else
          title="gh ${sub}"
        fi
      else
        title="gh"
      fi
      ;;

    nomad)
      val_flags="-token|-address|-region|-namespace|-ca-cert|-ca-path|-client-cert|-client-key|-tls-server-name|-http-auth|-format|-t"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
          title="nomad ${sub} ${_term_title_arg}"
        else
          title="nomad ${sub}"
        fi
      else
        title="nomad"
      fi
      ;;

    make | task)
      val_flags="-C|-f|-I|-j|-l|-o|-W|--file|--makefile|--directory|-d|--dir|-t|--taskfile"
      if _term_title_first_arg "$idx" "$val_flags" 1; then
        title="${prog} ${_term_title_arg}"
      else
        title="$prog"
      fi
      ;;

    mise)
      val_flags="-C|--cd|-E|--env|-j|--jobs"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        case "$sub" in
          run | r | x | exec | dot)
            if _term_title_first_arg "$((_term_title_arg_idx + 1))"; then
              title="mise ${sub} ${_term_title_arg}"
            else
              title="mise ${sub}"
            fi
            ;;
          *)
            title="mise ${sub}"
            ;;
        esac
      else
        title="mise"
      fi
      ;;

    aws | az | gcloud)
      val_flags="--profile|--region|--output|--endpoint-url|--color|--ca-bundle|--subscription|-o|--query|--project|--configuration|--account|--format|--verbosity|--impersonate-service-account|--access-token-file"
      if _term_title_first_arg "$idx" "$val_flags"; then
        sub="$_term_title_arg"
        if _term_title_first_arg "$((_term_title_arg_idx + 1))" "$val_flags"; then
          title="${prog} ${sub} ${_term_title_arg}"
        else
          title="${prog} ${sub}"
        fi
      else
        title="$prog"
      fi
      ;;

    ansible-playbook | ansible)
      val_flags="-i|--inventory|-l|--limit|-t|--tags|--skip-tags|-e|--extra-vars|-u|--user|--private-key|-f|--forks|--vault-password-file|--vault-id|--become-user|--become-password-file|--connection-password-file|-c|--connection|-M|--module-path"
      if _term_title_first_arg "$idx" "$val_flags"; then
        if [[ "$prog" == "ansible-playbook" ]]; then
          _term_title_basename "$_term_title_arg"
          title="ansible ${_term_title_arg}"
        else
          title="ansible ${_term_title_arg}"
        fi
      else
        title="ansible"
      fi
      ;;

    bazel)
      if _term_title_first_arg "$idx"; then
        sub="$_term_title_arg"
        if _term_title_first_arg "$((_term_title_arg_idx + 1))"; then
          title="bazel ${sub} ${_term_title_arg}"
        else
          title="bazel ${sub}"
        fi
      else
        title="bazel"
      fi
      ;;

    pre-commit)
      if _term_title_first_arg "$idx"; then
        title="pre-commit ${_term_title_arg}"
      else
        title="pre-commit"
      fi
      ;;

    uv | bundle | go | cargo | npm | pnpm | yarn | pip | pip3 | gem)
      if _term_title_first_arg "$idx"; then
        sub="$_term_title_arg"
        case "${prog}:${sub}" in
          uv:run | uv:tool | uv:pip | bundle:exec | npm:run | pnpm:run | yarn:run)
            if _term_title_first_arg "$((_term_title_arg_idx + 1))"; then
              sub2="${_term_title_arg##*/}"
              title="${prog} ${sub} ${sub2}"
            else
              title="${prog} ${sub}"
            fi
            ;;
          *)
            title="${prog} ${sub}"
            ;;
        esac
      else
        title="$prog"
      fi
      ;;

    python | python3 | ruby | node)
      j="$idx"
      mod=""
      while ((j < n)); do
        tok="${_term_title_tokens[j]}"
        if [[ "$tok" == "-m" && $((j + 1)) -lt n ]]; then
          mod="${_term_title_tokens[j + 1]}"
          break
        fi
        ((j++))
      done
      if [[ -n "$mod" ]]; then
        title="${prog} -m ${mod}"
      elif _term_title_first_arg "$idx" "-c|-e|-I|-r|-W|-X"; then
        _term_title_basename "$_term_title_arg"
        title="${prog} ${_term_title_arg}"
      else
        title="$prog"
      fi
      ;;

    nvim | vim | vi | view | vimdiff)
      val_flags="-u|-c|--cmd|-S|-i|-t|-p|-o|-O"
      if _term_title_first_arg "$idx" "$val_flags"; then
        _term_title_basename "$_term_title_arg"
        title="${prog} ${_term_title_arg}"
      else
        title="$prog"
      fi
      ;;

    tail | head | less | more | bat | cat | lnav)
      val_flags="-n|-c|-s|--pid|-l|--language|--theme|-p|--paging|-r|--line-range"
      if _term_title_last_arg "$idx" "$val_flags"; then
        _term_title_basename "$_term_title_arg"
        title="${prog} ${_term_title_arg}"
      else
        title="$prog"
      fi
      ;;

    man | tldr | cheat)
      if _term_title_first_arg "$idx"; then
        target="$_term_title_arg"
        if [[ "$prog" == "man" && "$target" == [1-9] ]] &&
          _term_title_first_arg "$((_term_title_arg_idx + 1))"; then
          target="$_term_title_arg"
        fi
        title="${prog} ${target}"
      else
        title="$prog"
      fi
      ;;

    k9s)
      j="$idx"
      ctx=""
      while ((j < n)); do
        tok="${_term_title_tokens[j]}"
        case "$tok" in
          --context)
            ((j + 1 < n)) && ctx="${_term_title_tokens[j + 1]}"
            break
            ;;
          --context=*)
            ctx="${tok#--context=}"
            break
            ;;
        esac
        ((j++))
      done
      title="k9s${ctx:+ ${ctx}}"
      ;;

    lazygit | tig | btm | htop | top | mysql | psql | redis-cli | mongosh | goaccess)
      title="$prog"
      ;;

    # Secret-sensitive commands: emit only the executable name so global flags
    # (e.g. `op --session TOKEN ...`) or arguments can never expose secrets.
    vault | op | openssl | sops | gpg | gpg2 | pass | ssh-add | passwd | \
      htpasswd | age | curl | wget)
      title="$prog"
      ;;

    *)
      # Only include an immediate plain positional argument for unknown
      # commands: skipping unknown flags could expose a secret flag value
      # (e.g. `mycli --token SECRET run`).
      if ((idx < n)); then
        target="${_term_title_tokens[idx]}"
        if [[ "$target" != -* && "$target" != [A-Za-z_]*=* && "$target" != *://* && "$target" != *:* ]]; then
          [[ "$target" == */* ]] && {
            _term_title_basename "$target"
            target="$_term_title_arg"
          }
          title="${prog} ${target}"
        else
          title="$prog"
        fi
      else
        title="$prog"
      fi
      ;;
  esac

  _term_title_out="${prefix}${title}"
  return 0
}

# Return 0 if $1 is part of PROMPT_COMMAND (prevents spurious titles after
# function definitions where PS0 armed DEBUG without firing it).
_term_title_is_prompt_cmd() {
  local cmd="$1"
  local pc="${PROMPT_COMMAND:-}"
  local part

  case "$cmd" in
    starship_precmd | _term_title_precmd | _mise_hook | __zoxide_hook | _direnv_hook)
      return 0
      ;;
  esac

  [[ -n "$pc" ]] || return 1
  [[ "$cmd" == "$pc" ]] && return 0

  pc="${pc//$'\n'/;}"
  local IFS=';'
  local -a parts=()
  read -r -a parts <<<"$pc"
  for part in "${parts[@]}"; do
    part="${part#"${part%%[![:space:]]*}"}"
    part="${part%"${part##*[![:space:]]}"}"
    [[ "$cmd" == "$part" ]] && return 0
  done
  return 1
}

_term_title_precmd() {
  local status=$?
  _term_title_format_idle
  _term_title_emit "$_term_title_out"
  if ((_term_title_use_ps0 == 0)); then
    _term_title_armed=1
  else
    _term_title_armed=0
  fi
  return "$status"
}

_term_title_preexec() {
  local prev_last_arg="$1"

  # Fast path: only run once per user-submitted command.
  if ((_term_title_armed == 0)); then
    : "$prev_last_arg"
    return 0
  fi

  # Do not fire or disarm during readline completions or bind -x widgets (fzf).
  if [[ -n "${COMP_LINE+x}" || -n "${READLINE_LINE+x}" ]]; then
    : "$prev_last_arg"
    return 0
  fi

  _term_title_armed=0

  local cmd="${BASH_COMMAND:-}"
  if [[ -n "$cmd" ]] && ! _term_title_is_prompt_cmd "$cmd"; then
    _term_title_out=""
    if _term_title_format_cmd "$cmd" && [[ -n "$_term_title_out" ]]; then
      _term_title_emit "$_term_title_out"
    fi
  fi

  : "$prev_last_arg"
}

# Register precmd (idempotent across re-sourcing ~/.bashrc).
if [[ "${PROMPT_COMMAND-}" != *"_term_title_precmd"* ]] &&
  [[ "${STARSHIP_PROMPT_COMMAND-}" != *"_term_title_precmd"* ]]; then
  PROMPT_COMMAND="${PROMPT_COMMAND:+${PROMPT_COMMAND};}_term_title_precmd"
fi

# On bash >= 4.4, arm preexec via PS0 (zero forks, never fires on empty lines,
# completions, or bind -x widgets). On bash < 4.4, fall back to arming in precmd.
if ((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4))); then
  _term_title_use_ps0=1
  if [[ "${PS0-}" != *"_term_title_armed"* ]]; then
    # shellcheck disable=SC2016
    PS0='${_term_title_armed:$((_term_title_armed=1,0)):0}'"${PS0-}"
  fi
fi

# Register DEBUG trap once (must happen before starship init bash on bash < 4.4).
_term_title_debug_trap="$(trap -p DEBUG)"
if [[ "$_term_title_debug_trap" != *"_term_title_preexec"* ]]; then
  trap '_term_title_preexec "$_"' DEBUG
fi
unset _term_title_debug_trap
