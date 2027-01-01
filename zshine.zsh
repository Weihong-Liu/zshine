# zshine: entry point, sourced from ~/.zshrc
[[ -o interactive ]] || return 0
(( ${+ZSHINE_LOADED} )) && return 0
typeset -g ZSHINE_LOADED=1
typeset -g ZSHINE_HOME=${${(%):-%x}:A:h}
typeset -g ZSHINE_CONFIG=${ZSHINE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/zshine}
typeset -g ZSHINE_CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/zshine
typeset -ga ZSHINE_DISABLE
[[ -d $ZSHINE_CACHE ]] || mkdir -p $ZSHINE_CACHE
[[ -r $ZSHINE_CONFIG/config.zsh ]] && source $ZSHINE_CONFIG/config.zsh
_zshine_on() { (( ! ${ZSHINE_DISABLE[(Ie)$1]} )) }

path=($ZSHINE_HOME/bin $ZSHINE_HOME/vendor/bin ${path:#$ZSHINE_HOME/*})
export PATH

source $ZSHINE_HOME/lib/update.zsh   # first, so that an update applies to this shell
source $ZSHINE_HOME/lib/plugins.zsh
source $ZSHINE_HOME/lib/tools.zsh
source $ZSHINE_HOME/lib/nvm.zsh
source $ZSHINE_HOME/lib/prompt.zsh
source $ZSHINE_HOME/lib/tips.zsh
