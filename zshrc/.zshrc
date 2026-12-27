# ~/.zshrc - interactive zsh setup
# Order matters: PATH > options > completion > tool hooks > aliases > plugins
# Tools are checked before use, so this also works inside a toolbox/distrobox.

has() { (( $+commands[$1] )) }

# ------------------------------------------------------------
# 1. PATH and environment
# ------------------------------------------------------------
export PNPM_HOME="$HOME/.local/share/pnpm"

typeset -U path PATH              # drop duplicate entries automatically
path=(
  "$PNPM_HOME/bin"
  "$HOME/.atuin/bin"
  "$HOME/.local/bin"
  $path
  "$HOME/.lmstudio/bin"
)
export PATH
export SHELL=/usr/bin/zsh

if has nvim; then
  export EDITOR=nvim VISUAL=nvim SUDO_EDITOR=nvim FCEDIT=nvim
fi
has ghostty && export TERMINAL=ghostty

# ------------------------------------------------------------
# 2. Shell options
# ------------------------------------------------------------
setopt auto_cd                    # type a folder name to enter it
setopt complete_in_word           # tab-complete in the middle of a word
setopt interactive_comments       # allow # comments at the prompt
setopt magic_equal_subst          # expand ~ in things like --dir=~/code
setopt no_nomatch                 # pass unmatched * through, no error
setopt numeric_glob_sort          # file2 sorts before file10
setopt no_beep
# setopt correct                  # asks "did you mean...?"; interrupts typing

# ------------------------------------------------------------
# 3. History
# ------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=$HISTSIZE
setopt share_history              # share between open terminals
setopt hist_ignore_all_dups       # keep only the newest copy
setopt hist_save_no_dups
setopt hist_find_no_dups
setopt hist_ignore_space          # start with a space to keep it out of history
setopt hist_reduce_blanks

# ------------------------------------------------------------
# 4. Completion
# ------------------------------------------------------------
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'     # ignore case
zstyle ':completion:*' menu select                      # pick with arrow keys

# ------------------------------------------------------------
# 5. Tool hooks (fzf before atuin, so atuin gets Ctrl+R)
# ------------------------------------------------------------
bindkey -e    # normal keys; EDITOR=nvim would otherwise switch zsh to vi mode
has fzf      && source <(fzf --zsh)
has starship && eval "$(starship init zsh)"
has zoxide   && eval "$(zoxide init --cmd cd zsh)"
has direnv   && eval "$(direnv hook zsh)"
has atuin    && eval "$(atuin init zsh --disable-up-arrow)"

# ------------------------------------------------------------
# 6. Keys
# ------------------------------------------------------------
# Up/Down search history for what you've already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word       # Ctrl+Right
bindkey '^[[1;5D' backward-word      # Ctrl+Left

# ------------------------------------------------------------
# 7. Aliases
# ------------------------------------------------------------
has fabric-ai && alias fabric='fabric-ai'
has bat       && alias cat='bat --paging=never'

if has eza; then
  alias ls='eza --group-directories-first --icons=always'
  alias ll='ls -lh --git'
  alias la='ls -lah --git'
  alias lt='eza --tree --level=2 --icons=always'
fi

alias ..='cd ..'
alias ...='cd ../..'
alias reload='exec zsh'

if has git; then
  alias gs='git status -sb'
  alias gd='git diff'
  alias gl='git log --oneline --graph --decorate -20'
fi

if has kubectl; then
  alias k='kubectl'
  alias kgp='kubectl get pods'
  alias kl='kubectl logs -f'
fi

# ------------------------------------------------------------
# 8. Functions
# ------------------------------------------------------------
# Make a folder and go into it
mkcd() { mkdir -p -- "$1" && cd -- "$1" }

# Show what is listening on a port:  port 8080
port() { ss -ltnp "sport = :$1" }

# ------------------------------------------------------------
# 9. Private or per-machine settings (API keys etc.)
# ------------------------------------------------------------
if [[ -f ~/.zshrc.local ]]; then source ~/.zshrc.local; fi

# ------------------------------------------------------------
# 10. Optional plugins: no manager, used only if the folders exist
# ------------------------------------------------------------
ZSH_AUTOSUGGEST_STRATEGY=(history)   # don't start atuin on every key press
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40   # no suggestions on very long lines
ZSH_HIGHLIGHT_MAXLENGTH=300          # no highlighting on huge pastes

# Highlighting has to load last
for f in ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh \
         ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  if [[ -r $f ]]; then source $f; fi
done
unset f

