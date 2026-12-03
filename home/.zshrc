# ── History ──────────────────────────────────────────────
HISTFILE=~/.histfile
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
setopt HIST_FIND_NO_DUPS HIST_SAVE_NO_DUPS HIST_EXPIRE_DUPS_FIRST HIST_VERIFY
setopt SHARE_HISTORY EXTENDED_HISTORY

# ── Shell behaviour ──────────────────────────────────────
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS NO_BEEP
KEYTIMEOUT=1

# ── PATH ─────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# ── Prompt (starship colours follow the terminal palette) ─
command -v starship >/dev/null && eval "$(starship init zsh)"

# ── Completion ───────────────────────────────────────────
_comp_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$_comp_cache"
autoload -Uz compinit && compinit -d "$_comp_cache/zcompdump-$ZSH_VERSION"
zmodload zsh/complist

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'm:{a-zA-Z}={A-Za-z} l:|=* r:|=*'
zstyle ':completion:*' completer _complete _correct _approximate
zstyle ':completion:*:approximate:*' max-errors 2 numeric
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$_comp_cache/compcache"
zstyle ':completion:*:cd:*' ignore-parents parent pwd
zstyle ':completion:*' group-name ''

if [[ -r "$HOME/.local/share/zsh/fzf-tab/fzf-tab.zsh" ]]; then
  source "$HOME/.local/share/zsh/fzf-tab/fzf-tab.zsh"
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':fzf-tab:complete:cd:*' fzf-preview \
    'eza -1 --icons=always --color=always -- "$realpath" 2>/dev/null'
  zstyle ':fzf-tab:complete:*:options' fzf-preview ''
else
  zstyle ':completion:*:descriptions' format '%F{8}── %d ──%f'
fi

# ── Autocorrect ──────────────────────────────────────────
setopt CORRECT            # offers to fix mistyped commands: "correct 'gti' to 'git'? [nyae]"
# Not CORRECT_ALL: it also "corrects" filename arguments and gets annoying fast.
SPROMPT='zsh: correct %F{red}%R%f to %F{green}%r%f? [nyae] '
alias sudo='nocorrect sudo'
alias doas='nocorrect doas'
alias mkdir='nocorrect mkdir'

# ── fzf ──────────────────────────────────────────────────
if command -v fzf >/dev/null; then
  export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border=rounded --info=inline-right \
--prompt='  ' --pointer='▌' --marker='+' --color=16 --preview-window=right,60%,wrap"
  if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --strip-cwd-prefix --exclude .git'
  else
    export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
  fi
  export FZF_CTRL_T_OPTS="--preview 'bat --style=plain --color=always --line-range=:200 {} 2>/dev/null'"
  export FZF_ALT_C_OPTS="--preview 'eza -1 --icons=always --color=always -- {} 2>/dev/null'"
  [[ -r /usr/share/fzf/shell/key-bindings.zsh ]] && source /usr/share/fzf/shell/key-bindings.zsh
  [[ -r /usr/share/fzf/shell/completion.zsh ]] && source /usr/share/fzf/shell/completion.zsh
fi

# ── Smart cd ─────────────────────────────────────────────
if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh)"
fi

# ── Tools ────────────────────────────────────────────────
alias ff="fastfetch"
alias ff-fennik="$HOME/.config/fastfetch/fetch.sh"
alias c='clear'
alias v='nvim'
alias vim='nvim'
alias dot='cd ~/.config'
alias isl='cd ~/.config/quickshell/island'
alias reload='exec zsh'
alias zshrc='${EDITOR:-nvim} ~/.zshrc'

if command -v eza >/dev/null; then
  alias ls='eza --icons=auto --group-directories-first --color=auto'
  alias l='eza -lah --icons=auto --group-directories-first --git --time-style=long-iso'
  alias ll='eza -lh --icons=auto --group-directories-first --git --time-style=long-iso'
  alias la='l'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
  alias ltt='eza --tree --level=3 --icons=auto --group-directories-first'
fi

if command -v bat >/dev/null; then
  export BAT_THEME=ansi
  alias cat='bat --style=plain --paging=never'
fi

command -v duf >/dev/null && alias df='duf'
command -v dust >/dev/null && alias du='dust'

if command -v bat >/dev/null && command -v col >/dev/null; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
fi

if command -v yazi >/dev/null; then
  y() {
    local tmp dir
    tmp=$(mktemp -t yazi-cwd.XXXXXX) || return
    command yazi "$@" --cwd-file="$tmp"
    dir=$(<"$tmp")
    [[ -n $dir && -d $dir && $dir != $PWD ]] && builtin cd -- "$dir"
    rm -f "$tmp"
  }
fi

mkcd() { mkdir -p -- "$1" && builtin cd -- "$1"; }

# Clear a dead OpenCode service registration before launching (the client
# otherwise waits 5 s for the old PID after a crash).
opencode() {
  "$HOME/.local/bin/opencode-clean-stale" >/dev/null 2>&1
  command opencode "$@"
}

# ── Key bindings ─────────────────────────────────────────
bindkey "${terminfo[khome]:-^[[H}" beginning-of-line
bindkey "${terminfo[kend]:-^[[F}" end-of-line
bindkey "${terminfo[kdch1]:-^[[3~}" delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word
bindkey "${terminfo[kcuu1]:-^[[A}" history-beginning-search-backward
bindkey "${terminfo[kcud1]:-^[[B}" history-beginning-search-forward

# ── Plugins (syntax-highlighting MUST be sourced last) ───
if [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
  bindkey '^ ' autosuggest-accept   # Ctrl+Space to accept; → also works
fi

if [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# ── Fetch ────────────────────────────────────────────────
if [ -x "$HOME/.local/bin/fastfetch" ]; then
  "$HOME/.local/bin/fastfetch"
elif command -v fastfetch >/dev/null 2>&1; then
  fastfetch
elif [ -x "$HOME/.config/fastfetch/fetch.sh" ]; then
  "$HOME/.config/fastfetch/fetch.sh"
fi
