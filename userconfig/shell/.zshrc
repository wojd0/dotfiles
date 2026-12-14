export RBENV_ROOT=$HOME/.rbenv
export PATH="$RBENV_ROOT/shims:$PATH"
# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"


# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

plugins=()
while read -r plugin_name _; do
  [[ -z "$plugin_name" || "$plugin_name" == \#* ]] && continue
  plugins+=("$plugin_name")
done < "$HOME/.oh-my-zsh-plugins"

export NVM_DIR="$HOME/.nvm"
zstyle ':omz:plugins:nvm' lazy yes
if [[ -r "$NVM_DIR/alias/default" ]]; then
  nvm_default_bin="$NVM_DIR/versions/node/v${$(<"$NVM_DIR/alias/default")#v}/bin"
  [[ -d "$nvm_default_bin" ]] && export PATH="$nvm_default_bin:$PATH"
  unset nvm_default_bin
fi

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# Git alias completion with substring branch matching (e.g. gco cleanup<Tab>)
compdef _git gco=git-checkout gcb='git checkout -b' gcor='git checkout --recurse-submodules'

_git_patch_substring_branch_completion() {
  [[ -n $functions[__git_refs_orig] || -z $functions[__git_refs] ]] && return

  functions[__git_refs_orig]=$functions[__git_refs]
  functions[__git_heads_orig]=$functions[__git_heads]

  __git_heads() {
    emulate -L ksh
    local pfx="${1-}" cur_="${2-}" sfx="${3-}"

    if [[ -n $cur_ ]]; then
      local b
      while IFS= read -r b; do
        [[ $b == *${cur_}* ]] && print -r -- "${pfx}${b}${sfx}"
      done < <(command git for-each-ref --format='%(refname:strip=2)' refs/heads/ 2>/dev/null)
      return
    fi

    __git_heads_orig "$@"
  }

  __git_refs() {
    emulate -L ksh
    local remote="${1-}" track="${2-}" pfx="${3-}" cur_="${4-$cur}" sfx="${5-}"
    local match="${4-}"

    if [[ -z $remote && -n $match && $cur_ != *'refs'* ]]; then
      __git_find_repo_path 2>/dev/null
      if [[ -n $__git_repo_path ]]; then
        local b
        while IFS= read -r b; do
          [[ $b == *${match}* ]] && print -r -- "${pfx}${b}${sfx}"
        done < <(command git for-each-ref --format='%(refname:strip=2)' refs/heads/ refs/tags/ 2>/dev/null)
        [[ -n $track ]] && __git_dwim_remote_heads "$pfx" "$match" "$sfx"
        return
      fi
    fi

    __git_refs_orig "$@"
  }
}

git_completion_file=(${^fpath}/_git(N[1]))
if [[ -n $git_completion_file ]] && read -r git_completion_header < $git_completion_file && [[ $git_completion_header == '#compdef git gitk' ]]; then
  autoload -Uz _git
  _git 2>/dev/null
  _git_patch_substring_branch_completion
fi
unset git_completion_file git_completion_header

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

alias bn=pnpm

# often aliases
alias bs='bun start'
alias bss='bun start studio-hxp'
alias bsa='bun start admin-hxp'
alias bsw='bun start workspace-hxp'
alias cldx='claude --allow-dangerously-skip-permissions'
alias cldh='claude --allow-dangerously-skip-permissions --effort high'
alias cldmax='claude --allow-dangerously-skip-permissions --effort max'
codex() {
  command codex -c 'model="gpt-6.1-sol"' -c 'model_reasoning_effort="high"' "$@"
}

# use nvm if there is a .nvmrc file here
if [[ -f ".nvmrc" ]] && command -v nvm >/dev/null 2>&1; then
  nvm use > /dev/null
fi

# packs n' tokens
path+=($HOME/Library/Python/*/bin(N))




export BUN_INSTALL="$HOME/.bun" 
export PATH="$BUN_INSTALL/bin:$PATH" 

alias bb=bun
alias bx="bun x"
alias bxx="bun x nx"
alias pnpmi="pnpm install --no-lockfile"
alias buni="START=\$(date +%s.%N) && bun install; sleep 1; rm -f bun.lock && END=\$(date +%s.%N) && echo \"Installation complete in \$(echo \"\$END - \$START\" | bc -l | xargs printf \"%.3f\")s 🏎️\""

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

ZSH_THEME_GIT_PROMPT_PREFIX="@ %F{magenta}"
ZSH_THEME_GIT_PROMPT_SUFFIX=" "
ZSH_THEME_GIT_PROMPT_DIRTY=" %F{red}✗%f"
ZSH_THEME_GIT_PROMPT_CLEAN=" %F{green}✓%f"
 
# pnpm
export PNPM_HOME="/Users/wojciech.duda/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# gpg signing
if [[ -t 1 ]]; then
  export GPG_TTY="$(tty)"
fi

export PATH="$HOME/.local/bin:$PATH"

if [[ -d "$HOME/.spicetify" ]]; then
  export PATH="$PATH:$HOME/.spicetify"
fi

# Rancher Desktop uses manual PATH configuration.
if [[ -d "$HOME/.rd/bin" ]]; then
  export PATH="$HOME/.rd/bin:$PATH"
fi

# mtr
alias mtr='sudo mtr'

bindkey "\e\e[C" forward-word
bindkey "\e\e[D" backward-word
# OR sometimes these are needed instead:
bindkey "^[[1;3C" forward-word
bindkey "^[[1;3D" backward-word

# opencode
export PATH=$HOME/.opencode/bin:$PATH

if [ -f "$HOME/.secrets" ]; then
  source "$HOME/.secrets"
fi

export GHCR_USERNAME="$GITHUB_USERNAME"

if [[ -n "$GITHUB_USERNAME" && "$(git config --file "$HOME/.gitconfig.local" user.name 2>/dev/null)" != "$GITHUB_USERNAME" ]]; then
  git config --file "$HOME/.gitconfig.local" user.name "$GITHUB_USERNAME"
fi

if [[ -n "$GITHUB_EMAIL" && "$(git config --file "$HOME/.gitconfig.local" user.email 2>/dev/null)" != "$GITHUB_EMAIL" ]]; then
  git config --file "$HOME/.gitconfig.local" user.email "$GITHUB_EMAIL"
fi

if [ -f "$HOME/.zshrc.local" ]; then
  source "$HOME/.zshrc.local"
fi

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/wduda-air/.lmstudio/bin"
# End of LM Studio CLI section

if [ -f "$HOME/.cargo/env" ]; then
  source "$HOME/.cargo/env"
fi

# Load Angular CLI autocompletion.
if (( $+commands[ng] )); then
  ng_completion_cache="$ZSH_CACHE_DIR/ng-completion.zsh"
  if [[ ! -s "$ng_completion_cache" || "$commands[ng]" -nt "$ng_completion_cache" ]]; then
    ng completion script >| "$ng_completion_cache"
  fi
  source "$ng_completion_cache"
  unset ng_completion_cache
fi

# Load pnpm autocompletion.
pnpm_bin="${commands[pnpm]:-$PNPM_HOME/bin/pnpm}"
if [[ -x "$pnpm_bin" ]]; then
  pnpm_completion_cache="$ZSH_CACHE_DIR/pnpm-completion.zsh"
  if [[ ! -s "$pnpm_completion_cache" || "$pnpm_bin" -nt "$pnpm_completion_cache" ]]; then
    "$pnpm_bin" completion zsh 2>/dev/null | sed 's/=zsh pnpm completion-server/=zsh command pnpm completion-server/' >| "$pnpm_completion_cache"
  fi
  [[ -s "$pnpm_completion_cache" ]] && source "$pnpm_completion_cache"
  unset pnpm_completion_cache
fi
unset pnpm_bin

prompt_git_line() {
  local branch
  branch=$(git_current_branch) || return
  [[ -z $branch ]] && return
  print -n "⎇  %F{magenta}${branch}%f"
  print -n "$(parse_git_dirty)"
}

PROMPT=$'@ %F{cyan}%~%f $(prompt_git_line)\n%(?:%F{green}%1{➜%}%f :%F{red}%1{➜%}%f )'
