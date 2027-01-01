# zsh -f omz-preview.zsh <theme> <last exit status>
PROMPT_THEME_NAME=$1; _pt_status=$2; ZSHINE_HOME=${0:A:h:h}; unset ZSH
# Some themes loop forever when the width is unknown
COLUMNS=${FZF_PREVIEW_COLUMNS:-80}
source $ZSHINE_HOME/lib/omz.zsh
for _pt_f in precmd $precmd_functions; do (( $+functions[$_pt_f] )) && { (exit $_pt_status); $_pt_f }; done
# -r matters: without it print eats the backslash of "\<newline>" and continued lines are split.
# Window titles (OSC 0-2) are dropped, the preview pane cannot use them.
(exit $_pt_status); _pt_out=$(print -rnP -- "$PROMPT"; print -n .); _pt_out=${_pt_out%.}
setopt extended_glob
print -rn -- "${_pt_out//$'\e]'[012];[^$'\a\e']#($'\a'|$'\e\\')/}"
