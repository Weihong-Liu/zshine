# zsh -f omz-preview.zsh <theme> <last exit status>
PROMPT_THEME_NAME=$1; _pt_status=$2; ZSHINE_HOME=${0:A:h:h}; unset ZSH
# Some themes loop forever when the width is unknown
COLUMNS=${FZF_PREVIEW_COLUMNS:-80}
source $ZSHINE_HOME/lib/omz.zsh
for _pt_f in precmd $precmd_functions; do (( $+functions[$_pt_f] )) && { (exit $_pt_status); $_pt_f }; done
(exit $_pt_status); print -nP -- "$PROMPT"
