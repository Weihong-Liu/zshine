# Load only what oh-my-zsh themes need. Expects PROMPT_THEME_NAME and ZSHINE_HOME.
: ${ZSH:=$ZSHINE_HOME/vendor/omz}
: ${ZSH_CACHE_DIR:=${XDG_CACHE_HOME:-$HOME/.cache}/zshine}
DISABLE_LS_COLORS=true   # keep the user's ls
zstyle ':omz:alpha:lib:git' async-prompt no
autoload -Uz colors is-at-least add-zsh-hook; colors
setopt prompt_subst
for _zshine_lib in git bzr nvm prompt_info_functions spectrum theme-and-appearance vcs_info; do
  source $ZSHINE_HOME/vendor/omz/lib/$_zshine_lib.zsh
done
unset _zshine_lib
source $ZSHINE_HOME/vendor/omz/themes/$PROMPT_THEME_NAME.zsh-theme
