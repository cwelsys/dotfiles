alias z='cd'
alias c='clear'
alias qq='exit'
alias g='git'
alias zshrc='${=EDITOR} ${ZDOTDIR:-$HOME}/.zshrc'

alias grep='grep --color'
alias sgrep='grep -R -n -H -C 5 --exclude-dir={.git,.svn,CVS} '

alias dud='du -d 1 -h'
alias ff='find . -type f -name'
alias h='history'
alias hgrep="fc -El 0 | grep"
alias help='man'
alias p='ps -f'
alias sortnr='sort -n -r'
alias unexport='unset'
alias path='print -l $path'

alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -pv'
alias nix='noglob nix'

y() {
  local tmp=$(mktemp -t yazi-cwd.XXXXXX) cwd zdir
  [[ -n $1 && ! -e $1 ]] && zdir=$(zoxide query -- "$1" 2>/dev/null) && set -- "$zdir" "${@:2}"
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r cwd <"$tmp"
  [[ $cwd != $PWD && -d $cwd ]] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

if (( ${+commands[lazygit]} )); then
  lg() {
    local newdir="${XDG_STATE_HOME:-$HOME/.local/state}/lazygit/newdir"
    LAZYGIT_NEW_DIR_FILE="$newdir" command lazygit "$@"
    [[ -f $newdir ]] && { builtin cd -- "$(<"$newdir")"; rm -f -- "$newdir" }
  }
fi

psgrep() {
  ps aux | grep "${1:-.}" | grep -v grep
}

killit() {
  ps aux | grep -v "grep" | grep "$@" | awk '{print $2}' | xargs sudo kill
}

ip() {
  if [[ -t 1 ]]; then
    command ip -color "$@"
  else
    command ip "$@"
  fi
}

if (( ${+commands[fastfetch]} )); then
  alias cl='clear && fastfetch'
  alias fet='fastfetch'
  alias cpu='fastfetch --logo none --structure cpu'
  alias gpu='fastfetch --logo none --structure gpu'
  alias ram='fastfetch --logo none --structure memory'
  alias osinfo='fastfetch --logo none --structure os'
  alias sysinfo='fastfetch -c all'
  alias mobo='fastfetch --logo none --structure board'
fi

(( ${+commands[onefetch]} )) && alias ofet='onefetch'

if (( ${+commands[nvim]} )); then
  alias v='nvim'
  alias vi='nvim'
  alias vim='nvim'
fi

if (( ${+commands[tdocker]} )); then
  alias ld='tdocker'
elif (( ${+commands[lazydocker]} )); then
  alias ld='lazydocker'
fi

(( ${+commands[lazyjournal]} )) && alias lj='lazyjournal'
(( ${+commands[managarr]} )) && alias arr='managarr'
(( ${+commands[systemctl-tui]} )) && alias st='systemctl-tui'

if (( ${+commands[doggo]} )); then
  alias dog='doggo'
  alias dig='doggo'
fi

alias grepip='grep -oE "\b((25[0-5]|2[0-4][0-9]|1?[0-9]{1,2})\.){3}(25[0-5]|2[0-4][0-9]|1?[0-9]{1,2})\b"'

(( ${+commands[btop]} ))    && alias top='btop'
(( ${+commands[magick]} ))  && alias mg='magick'
(( ${+commands[thefuck]} )) && alias tf='fuck'
(( ${+commands[wiremix]} )) && alias wmx='wiremix'
(( ${+commands[quien]} )) && alias whois='quien'

if (( ${+commands[topgrade]} )); then
  alias tg='topgrade --disable self_update'
  alias tgnr='topgrade --disable remotes --disable self_update'
fi

(( ${+commands[yt-dlp]} )) && alias yt='yt-dlp'

if (( ${+commands[claude]} )); then
  alias cc='claude'
  alias cr='claude --resume'

  if [[ -n $KITTY_WINDOW_ID ]] && (( ${+commands[kitten]} )); then
    claude() {
      command claude "$@"
      local rc=$?
      [[ -t 1 ]] && typeset -g _claude_hint_pending=1
      return rc
    }

    _claude_hint_erase() {
      (( ${+_claude_hint_pending} )) || return 0
      unset _claude_hint_pending
      local out=${"$(kitten @ get-text --self --extent last_cmd_output 2>/dev/null)"#$'\n'}
      local -a lines=("${(@f)out}")
      (( $#lines == 2 )) || return 0
      [[ $lines[1] == 'Resume this session with:' && $lines[2] == claude\ --* ]] || return 0
      kitten @ action --self clear_terminal last_command active >/dev/null 2>&1
    }

    autoload -Uz add-zle-hook-widget
    add-zle-hook-widget line-init _claude_hint_erase
  fi
fi

(( ${+commands[opencode]} )) && alias opc='opencode'
(( ${+commands[ghostty]} ))  && alias boo='ghostty +boo'

if (( ${+commands[kitten]} )); then
  alias icat='kitten icat'
  alias diff='kitten diff'
  alias kcp='kitten transfer'
  alias kclip='kitten clipboard'
fi

if [[ -n $KITTY_INSTALLATION_DIR ]]; then
  alias fonts='kitten choose-fonts'
  alias ssh="kitten ssh"
elif [[ -n $GHOSTTY_RESOURCES_DIR ]] || (( ${+commands[ghostty]} )); then
  alias fonts='ghostty +list-fonts'
fi


alias adb='HOME="$XDG_DATA_HOME"/android adb'

if (( ${+commands[rsync]} )); then
  alias rcp='rsync -avz --progress -h'
  alias rmv='rsync -avz --progress -h --remove-source-files'
fi

alias x='chmod +x'

if (( ${+commands[xdg-open]} )); then
  alias xo='xdg-open'
  e() { nohup xdg-open . >/dev/null 2>&1 & }
elif [[ $OSTYPE == darwin* ]]; then
  alias xo='open'
  e() { open . }
fi

if (( ${+commands[sudo]} )); then
  alias se='sudo -e'
  alias svim='SUDO_EDITOR="nvim" sudo -e'
  alias s='sudo '
  alias su='sudo su'
fi

if (( ${+commands[eza]} )); then
  alias l='ls'
  alias ls="eza $eza_params"
  alias la="eza -a $eza_params"
  alias ll="eza -l $eza_params"
  alias lla="eza -al --header $eza_params"
  alias lo="eza --oneline $eza_params"
  alias l.="eza -a $eza_params | grep -e '^\\.'"
fi

if (( ${+commands[uv]} )); then
  alias uv="noglob uv"
  alias uva='uv add'
  alias uvexp='uv export --format requirements-txt --no-hashes --output-file requirements.txt --quiet'
  alias uvi='uv init'
  alias uvinw='uv init --no-workspace'
  alias uvl='uv lock'
  alias uvlr='uv lock --refresh'
  alias uvlu='uv lock --upgrade'
  alias uvp='uv pip'
  alias uvpi='uv python install'
  alias uvpl='uv python list'
  alias uvpu='uv python uninstall'
  alias uvpy='uv python'
  alias uvpp='uv python pin'
  alias uvr='uv run'
  alias uvrm='uv remove'
  alias uvs='uv sync'
  alias uvsr='uv sync --refresh'
  alias uvsu='uv sync --upgrade'
  alias uvtr='uv tree'
  alias uvup='uv self update'
  alias uvv='uv venv'
fi

(( ${+commands[tree]} )) && alias lt='tree'

if (( ${+commands[bat]} )); then
  alias cat='bat --paging=never'
fi

if (( ${+commands[chezmoi]} )); then
  alias cm='chezmoi'
  alias cma='cm add'
  alias cme='cm edit'
  alias cmu='cm update'
  alias cmapl='cm apply'
fi

cdc() { cd "$HOME/.config" || return 1 }
cds() { cd "$HOME/src" || return 1 }
cdcm() { cd "${DOTFILES:-$HOME/.local/share/chezmoi}" || return 1 }

cmra() {
  if (( $# )); then
    cm re-add "$@"
    return
  fi
  local files
  files=$(chezmoi status 2>/dev/null | awk '$1 ~ /^.M/ {print $2}')
  if [[ -z $files ]]; then
    cm re-add
    return
  fi
  local selected
  selected=$(echo "$files" | fzf --multi --ansi \
    --preview-window='right:60%:wrap:noinfo:<1(right:60%:wrap:noinfo)' \
    --preview="chezmoi diff --reverse --pager cat ~/{} 2>/dev/null | delta --pager=never")
  if [[ -n $selected ]]; then
    echo "$selected" | while IFS= read -r file; do
      cm re-add ~/"$file"
    done
  fi
}

if (( ${+commands[python3]} )); then
  alias py='python3'
  alias venv='python3 -m venv'
fi

alias pip='python -m pip'

(( ${+commands[npm]} ))  && alias npm-ls='npm list -g'
(( ${+commands[pnpm]} )) && alias pnpm-ls='pnpm list -g'
(( ${+commands[bun]} ))  && alias bun-ls='bun pm ls -g'
(( ${+commands[yarn]} )) && alias yarn='yarn --use-yarnrc $XDG_CONFIG_HOME/yarn/config'
(( ${+commands[go-global-update]} )) && alias go-ls='go-global-update --dry-runs'

if (( ${+commands[cargo]} )); then
  alias cargols='cargo install --list'
fi

(( ${+commands[cargo-binstall]} )) && alias cargob='cargo-binstall'

if (( ${+commands[docker]} )); then
  alias d='docker'
  alias dr='docker restart'
  alias dc='docker compose'
  alias dcu='docker compose up -d --remove-orphans'
  alias dcd='docker compose down'
  alias dcs='docker compose stop'
  alias dcr='docker compose restart'
  alias dcp='docker compose pull'
  alias dcre='docker compose down && docker compose up -d --remove-orphans'
  alias cscli='docker exec crowdsec cscli'
  alias occ='docker exec --user www-data nextcloud-aio-nextcloud php occ'
  alias nc-clear='docker exec -it nextcloud-aio-database psql -U oc_nextcloud -d nextcloud_database -c "TRUNCATE oc_activity;"'
  alias ollama='docker exec ollama ollama'

  dip() {
    if [[ -z $1 ]]; then
      echo "Usage: dip <container_name_or_id>"
      return 1
    fi
    docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"
  }

  dex() {
    if [[ -z $1 ]]; then
      echo "Usage: dex <container_fuzzy_name> [shell:-sh]"
      return 1
    fi
    local names name lines
    names=$(docker ps --filter "name=^/.*$1.*$" --format '{{.Names}}')
    lines=$(printf '%s' "$names" | grep -c '^')
    name=""

    if (( lines == 0 )); then
      echo "No container found"
      return 1
    elif (( lines > 1 )); then
      while IFS= read -r line; do
        echo "Found: $line"
        [[ $line == $1 ]] && name="$1"
      done < <(printf '%s\n' "$names")
      if [[ -z $name ]]; then
        echo "More than one container found, be more specific"
        return 1
      else
        echo "More than one container found but input matched one perfectly."
      fi
    else
      name="$names"
      echo "Found: $name"
    fi

    docker container exec -it "$name" "${2:-sh}"
  }
fi

if (( ${+commands[nvidia-settings]} )); then
  alias nvidia-settings='nvidia-settings --config="$XDG_CONFIG_HOME/nvidia/settings"'
fi

skills() {
  local arg src names
  local -i global=0
  for arg in "${@:2}"; do
    [[ $arg == --global || ( $arg == -[^-]* && $arg == *g* ) ]] && global=1
  done

  case $1 in
    add|a|install|i)
      if (( global )); then
        npx skills "$@" -a claude-code --copy
      else
        npx skills "$@"
      fi
      ;;
    update|upgrade)
      if (( ! global )); then
        npx skills "$1" -p "${@:2}"
        return
      fi
      local lock="${XDG_STATE_HOME:-$HOME/.local/state}/skills/.skill-lock.json"
      local -a only=("${(@)${@:2}:#-*}")
      jq -r '$ARGS.positional as $only
        | .skills | to_entries
        | map(select(($only | length) == 0 or (.key as $k | $only | index($k))))
        | group_by([.value.source, .value.ref])[]
        | [(if .[0].value.sourceType == "github" then .[0].value.source else .[0].value.sourceUrl end)
            + (if .[0].value.ref then "#" + .[0].value.ref else "" end), (map(.key) | join(" "))]
        | @tsv' "$lock" --args "${only[@]}" |
        while IFS=$'\t' read -r src names; do
          npx skills add "$src" -g -y -a claude-code --copy -s ${=names} </dev/null
        done
      ;;
    *)
      npx skills "$@"
      ;;
  esac
}

if (( ${+commands[systemctl]} )); then
  alias sy='systemctl'
  alias sys='systemctl status'
  alias sye='sudo systemctl enable'
  alias syd='sudo systemctl disable'
  alias syst='sudo systemctl start'
  alias syz='sudo systemctl stop'
  alias syr='sudo systemctl restart'
  alias syrl='sudo systemctl reload'
  alias sydr='sudo systemctl daemon-reload'
  alias syen='sudo systemctl enable --now'
  alias sydn='sudo systemctl disable --now'
  alias sym='sudo systemctl mask'
  alias syunm='sudo systemctl unmask'
  alias syf='sudo systemctl list-units --failed'

  alias syu='systemctl --user'
  alias syus='systemctl status --user'
  alias syue='systemctl enable --user'
  alias syud='systemctl disable --user'
  alias syust='systemctl start --user'
  alias syuz='systemctl stop --user'
  alias syur='systemctl restart --user'
  alias syurl='systemctl reload --user'
  alias syudr='systemctl daemon-reload --user'
  alias syuen='systemctl enable --now --user'
  alias syudn='systemctl disable --now --user'
  alias syum='systemctl mask --user'
  alias syuunm='systemctl unmask --user'
  alias syuf='systemctl list-units --failed --user'

  alias reboot='sudo systemctl reboot'
  alias poweroff='sudo systemctl poweroff'
  alias suspend='sudo systemctl suspend'
  alias hibernate='sudo systemctl hibernate'
fi

(( ${+commands[journalctl]} )) && { alias jc='journalctl -r'; alias jcu='journalctl -r --user' }
(( ${+commands[ps]} ))         && alias psg='ps aux | grep -i'

if (( ${+commands[iotop]} )) && [[ $OSTYPE == linux* ]]; then
  alias iotop='sudo iotop --delay 2'
fi

if (( ${+commands[jq]} )); then
  alias jq='jq -C'
  alias jl='jq -C | less'
fi

(( ${+commands[fgrep]} )) && alias fgrep='fgrep --color=auto'
(( ${+commands[egrep]} )) && alias egrep='egrep --color=auto'
(( ${+commands[flatpak]} )) && alias fp='flatpak'
(( ${+commands[pacman]} ))  && alias pacman='sudo pacman'

if (( ${+commands[paru]} )); then
  pi() {
    if (( ! $# )); then
      {
        paru -Slq --repo
        paru -Slq --aur
      } |
        awk 'NR==FNR{inst[$1]=1;next} {if($1 in inst) print $0" \033[1;32m[installed]\033[0m"; else print}' \
          <(paru -Qq) - |
        fzf --multi --ansi -0 --tiebreak=index \
          --preview="paru --color=always -Si {1}" \
          --bind 'ctrl-o:execute-silent(paru -Si {1} | grep -m1 "^URL" | sed "s/.*: //" | xargs -r xdg-open)' |
        awk '{print $1}' |
        xargs --no-run-if-empty --open-tty paru -S
    else
      paru -S "$@"
    fi
  }

  pu() {
    if (( $# )); then
      paru -Rns "$@"
    else
      paru -Qq |
        fzf --multi --ansi \
          --preview="paru --color=always -Qi {1}" |
        xargs --no-run-if-empty --open-tty paru -Rns
    fi
  }

  info() {
    if [[ -z $1 ]]; then
      echo "Usage: (pkg)info <package_name>"
      return 1
    fi
    paru -Si "$1" 2>/dev/null || paru -Qi "$1"
  }

  list() {
    if [[ -z $1 ]]; then
      paru -Qq
    else
      paru -Qs "$@"
    fi
  }

  files() {
    if [[ -z $1 ]]; then
      echo "Usage: files <package_name>"
      return 1
    fi
    paru -Ql "$1"
  }
fi

if [[ $OSTYPE == darwin* ]] && (( ${+commands[brew]} )); then
  alias info='brew info'
  alias tap='brew tap'
  alias untap='brew untap'

  list() {
    if [[ -z $1 ]]; then
      brew list
    else
      brew list | grep -i "$@"
    fi
  }

  files() {
    if [[ -z $1 ]]; then
      echo "Usage: files <package_name>"
      return 1
    fi
    brew list "$1"
  }

  brews() {
    local formulae="$(brew leaves | xargs brew deps --installed --for-each)"
    local casks="$(brew list --cask 2>/dev/null)"

    local blue="$(tput setaf 4)"
    local bold="$(tput bold)"
    local off="$(tput sgr0)"

    echo "${blue}==>${off} ${bold}Formulae${off}"
    echo "${formulae}" | sed "s/^\(.*\):\(.*\)$/\1${blue}\2${off}/"
    echo "\n${blue}==>${off} ${bold}Casks${off}\n${casks}"
  }

  (( ${+commands[m]} )) && alias trash-empty='m trash --clean'

  pi() {
    if (( ! $# )); then
      (brew formulae && brew casks) |
        awk 'NR==FNR{inst[$1]=1;next} {if($1 in inst) print $0" \033[1;32m[installed]\033[0m"; else print}' \
          <(brew list) - |
        fzf --multi --ansi -0 --tiebreak=index \
          --preview "brew info {1}" \
          --bind 'ctrl-o:execute-silent(HOMEBREW_NO_COLOR=1 brew info {1} | grep -m1 -E "^https?://" | xargs -r open)' |
        awk '{print $1}' |
        xargs --no-run-if-empty brew install
    else
      brew install "$@"
    fi
  }

  pu() {
    if (( ! $# )); then
      brew list |
        fzf --multi --ansi \
          --preview "brew info {1}" |
        xargs --no-run-if-empty brew uninstall
    else
      brew uninstall "$@"
    fi
  }

fi

rl() { exec "$SHELL" -l }

if [[ -n $WSLENV ]]; then
  cdw() { cd "${WIN_HOME:-/mnt/c/users/$USER}" || return 1 }
fi

iconcp() {
  local char="${1:-$(cat)}"
  python3 -c "print(''.join(f'U+{ord(c):04X} ' for c in '$char').strip())"
}
