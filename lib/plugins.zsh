# History, completion and plugins. Anything the user already loaded is skipped.
: ${HISTFILE:=${ZDOTDIR:-$HOME}/.zsh_history}
(( HISTSIZE < 50000 )) && HISTSIZE=50000
(( SAVEHIST < 50000 )) && SAVEHIST=50000
setopt inc_append_history hist_ignore_dups hist_ignore_space extended_history auto_cd interactive_comments

_zshine_plugin() {  # <name> <file>
  _zshine_on $1 && [[ -r $ZSHINE_HOME/vendor/plugins/$1/$2 ]]
}

if (( ! ${+_comps} )); then
  [[ -d $ZSHINE_HOME/vendor/plugins/zsh-completions/src ]] && fpath=($ZSHINE_HOME/vendor/plugins/zsh-completions/src $fpath)
  autoload -Uz compinit
  # Rescan completions at most once a day
  () {
    setopt local_options extended_glob
    local dump=$ZSHINE_CACHE/zcompdump-$ZSH_VERSION; local -a fresh
    fresh=($dump(Nmh-24))
    if (( $#fresh )); then compinit -C -d $dump; else compinit -i -d $dump; touch $dump; fi
  }
  zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
  zstyle ':completion:*' menu no
fi

# Order matters: fzf-tab after compinit, autosuggestions last
if (( ! $+widgets[fzf-tab-complete] && $+commands[fzf] )) && _zshine_plugin fzf-tab fzf-tab.plugin.zsh; then
  source $ZSHINE_HOME/vendor/plugins/fzf-tab/fzf-tab.plugin.zsh
fi
if (( ! $+functions[autopair-init] )) && _zshine_plugin zsh-autopair autopair.zsh; then
  source $ZSHINE_HOME/vendor/plugins/zsh-autopair/autopair.zsh; autopair-init
fi
if (( ! $+functions[fast-theme] && ! ${+ZSH_HIGHLIGHT_VERSION} )) && _zshine_plugin fast-syntax-highlighting fast-syntax-highlighting.plugin.zsh; then
  source $ZSHINE_HOME/vendor/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
fi
if (( ! $+widgets[history-substring-search-up] )) && _zshine_plugin zsh-history-substring-search zsh-history-substring-search.zsh; then
  source $ZSHINE_HOME/vendor/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
fi
if (( ! $+functions[_zsh_autosuggest_start] )) && _zshine_plugin zsh-autosuggestions zsh-autosuggestions.zsh; then
  ZSH_AUTOSUGGEST_MANUAL_REBIND=1
  source $ZSHINE_HOME/vendor/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
unfunction _zshine_plugin

if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[OA' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OB' history-substring-search-down
fi
