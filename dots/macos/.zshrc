#* ════════════════════════════════════════════════════════════════
#* Environment
#* ════════════════════════════════════════════════════════════════

#* Path
typeset -U path fpath

BREW_PREFIX=/opt/homebrew
export PNPM_HOME="$HOME/Library/pnpm"
export BUN_INSTALL="$HOME/.bun"
export NVM_DIR="$HOME/.nvm"

path=(
  $HOME/.pm/bin
  $HOME/perl5/bin
  $BUN_INSTALL/bin
  /Library/TeX/texbin
  $BREW_PREFIX/sbin
  $PNPM_HOME
  $HOME/.cargo/bin
  $BREW_PREFIX/opt/llvm/bin
  $path
)

#* LLVM / Clang
export LDFLAGS="-L$BREW_PREFIX/opt/llvm/lib"
export CPPFLAGS="-I$BREW_PREFIX/opt/llvm/include"
export CMAKE_PREFIX_PATH="$BREW_PREFIX/opt/llvm"

#* Perl local::lib
export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:$PERL5LIB}"
export PERL_LOCAL_LIB_ROOT="$HOME/perl5${PERL_LOCAL_LIB_ROOT:+:$PERL_LOCAL_LIB_ROOT}"
export PERL_MB_OPT="--install_base \"$HOME/perl5\""
export PERL_MM_OPT="INSTALL_BASE=$HOME/perl5"

#* Misc
export GPG_TTY=$(tty)
export LS_COLORS="rs=0:no=00:mi=00:mh=00:ln=01;36:or=01;31:di=01;34:ow=04;01;34:st=34:tw=04;34:pi=01;33:so=01;33:do=01;33:bd=01;33:cd=01;33:su=01;35:sg=01;35:ca=01;35:ex=01;32:"

#* ════════════════════════════════════════════════════════════════
#* Shell
#* ════════════════════════════════════════════════════════════════

#* Options & history
setopt AUTO_CD CORRECT

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE

#* Completions
fpath=(
  $HOME/.docker/completions
  $BREW_PREFIX/share/zsh-completions
  $fpath
)

autoload -Uz compinit
() {
  setopt local_options extended_glob
  if [[ -n $HOME/.zcompdump(#qN.mh+24) ]]; then compinit; else compinit -C; fi
}

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

#* Key bindings
exit-shell() { exit }
zle -N exit-shell
bindkey '^D' exit-shell

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

#* ════════════════════════════════════════════════════════════════
#* Tools
#* ════════════════════════════════════════════════════════════════

#* fzf
source <(fzf --zsh)

export FZF_DEFAULT_OPTS=$FZF_DEFAULT_OPTS'
  --color=border:#bfbfbf,spinner:#ff5eec,marker:#87ff00
  --scrollbar="|"
  --separator="─"
  --border="rounded"
  --padding="1"
  --height 80%
'
export FZF_DEFAULT_COMMAND="fd --type=f --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

_fzf_compgen_path() { fd --hidden --exclude .git . "$1" }
_fzf_compgen_dir()  { fd --type=d --hidden --exclude .git . "$1" }

_fzf_comprun() {
  local command=$1; shift
  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo $'{}" "$@" ;;
    ssh)          fzf --preview 'dig {}' "$@" ;;
    *)            fzf --preview "bat -n --color=always --line-range :500 {}" "$@" ;;
  esac
}

#* nvm
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"


#* ════════════════════════════════════════════════════════════════
#* Aliases
#* ════════════════════════════════════════════════════════════════

#* General
alias ls='eza --color=always --long --all --git --git-repos --modified --icons=always --no-user --no-permissions --tree --ignore-glob="build|node_modules" --level=1'
alias vi=nvim
alias js=node
alias python=python3
alias rezsh="source ~/.zshrc && clear"
alias pipes="pipes.sh -p 10 -t 3"
alias bu="brew update && brew upgrade -y && brew cleanup --prune=all && brew autoremove"
alias basecret="bunx @better-auth/cli secret"

#* Biome
alias bf="biome format"
alias bfw="biome format --write"
alias bl="biome lint"
alias blw="biome lint --write"
alias bck="biome check"
alias bckw="biome check --write"
alias bmw="biome migrate --write"

#* Git
alias ga="git add"
alias gaa="git add ."
alias gb="git branch"
alias gcm="git commit -m"
alias gs="git switch"
alias gsc="git switch -c"
alias gsm="git switch --merge"
alias gr="git restore"
alias grs="git restore --staged"
alias grim="git rebase -i main"
alias gd="git diff"
alias gf="git fetch"
alias gfp="git fetch -p"
alias gft="git pull && git fetch --tags --force"
alias gpd="git pull"
alias gpu="git push"
alias gpuhead="git push -u origin HEAD"
alias gst="git stash push -u -m \"WIP\""
alias gsp="git stash pop"
alias gcf="git clean -f"
alias glog="git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --stat --show-signature"
alias ghd="gh dash"

#* Rust
alias cc="cargo check"
alias cb="cargo build"
alias cbr="cargo build --release"
alias cr="cargo run"
alias ct="cargo test"
alias cf="cargo fmt"
alias cclippy="cargo clippy -- -D warnings"

#* Go
alias gor="go run ."
alias gob="go build ."
alias got="go test ."
alias goc="go clean"
alias gov="go vet ."
alias gog="go get ."

#* CMake
alias cBb="cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
alias cbb="cmake --build build"
alias cbbc="cmake --build build --clean-first"

#* ════════════════════════════════════════════════════════════════
#* Functions
#* ════════════════════════════════════════════════════════════════

ncu() {
  [[ -f package.json ]] || { echo "ncu: no package.json in this directory"; return 1 }

  local dry=false
  local -a args
  for arg in "$@"; do
    case $arg in
      -D|--dry-run) dry=true ;;
      *)            args+=("$arg") ;;
    esac
  done

  if $dry; then
    bunx npm-check-updates "${args[@]}"
    return
  fi

  local pm
  if   [[ -f bun.lock || -f bun.lockb ]]; then pm=bun
  elif [[ -f pnpm-lock.yaml ]];           then pm=pnpm
  elif [[ -f package-lock.json ]];        then pm=npm
  else
    pm=$(sed -nE 's/.*"packageManager": *"([a-z]+)@.*/\1/p' package.json)
    pm=${pm:-npm}
  fi

  bunx npm-check-updates -u "${args[@]}" && echo "\nInstalling with $pm..." && $pm install
}

gtp() {
  [[ -z $1 ]] && { echo "Usage: gtp <version>"; return 1 }
  local tag=$1
  [[ $tag != v* ]] && tag="v$tag"
  git tag -a "$tag" -m "$tag" && git push origin "$tag"
}

ztime() {
  python3 -c 'from datetime import datetime, timezone; print(datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z"))'
}

rdns() {
  [[ -z $1 ]] && { echo "Usage: rdns <DOMAIN>"; return 1 }
  echo "Getting CNAME records..."
  nslookup -type=CNAME "$1"
  echo "\nGetting TXT records..."
  nslookup -type=TXT "_railway-verify.$1"
}

dns() {
  case $1 in
    --cf)    networksetup -setdnsservers Wi-Fi 1.1.1.1 ;;
    --none)  networksetup -setdnsservers Wi-Fi Empty ;;
    --stat)  networksetup -getdnsservers Wi-Fi ;;
    --flush) sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder ;;
    *)       echo "Usage: dns [--cf] [--stat] [--none] [--flush]" ;;
  esac
}

tm() {
  case $1 in
    --start) tmutil startbackup ;;
    --stat)  tmutil status ;;
    --stop)  tmutil stopbackup ;;
    *)       echo "Usage: tm [--start] [--stat] [--stop]" ;;
  esac
}

#* mitmproxy
mitmlocal() {
  networksetup -setwebproxy wi-fi 127.0.0.1 8080 off
  networksetup -setsecurewebproxy wi-fi 127.0.0.1 8080 off
  mitmweb
}
resetproxy() {
  networksetup -setwebproxystate wi-fi off
  networksetup -setsecurewebproxystate wi-fi off
}

#* Proxmark3
killpm3() {
  sudo kill -9 $(sudo lsof /dev/tty.usbmodemiceman1 | awk 'NR>1 {print $2}')
}

#* ════════════════════════════════════════════════════════════════
#* Prompt/plugins
#* ════════════════════════════════════════════════════════════════

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
alias cd="z"

source $BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh