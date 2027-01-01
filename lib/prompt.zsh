# Start the prompt engine chosen with prompt-theme
typeset -g ZSHINE_THEME=starship
[[ -r $ZSHINE_CONFIG/theme ]] && ZSHINE_THEME=$(<$ZSHINE_CONFIG/theme)
if _zshine_on prompt && (( ! $+functions[p10k] )); then
  PROMPT_THEME_NAME=${ZSHINE_THEME#*/}
  _zshine_posh=($ZSHINE_HOME/vendor/posh/themes/$PROMPT_THEME_NAME.omp.(json|yaml)(N))
  if [[ $ZSHINE_THEME == posh/* ]] && (( $#_zshine_posh && $+commands[oh-my-posh] )); then
    eval "$(oh-my-posh init zsh --config $_zshine_posh[1])"
  elif [[ $ZSHINE_THEME == omz/* && -r $ZSHINE_HOME/vendor/omz/themes/$PROMPT_THEME_NAME.zsh-theme ]]; then
    source $ZSHINE_HOME/lib/omz.zsh
  elif (( $+commands[starship] )); then
    [[ -r $ZSHINE_CONFIG/starship.toml ]] && export STARSHIP_CONFIG=$ZSHINE_CONFIG/starship.toml
    eval "$(starship init zsh)"
  fi
  unset _zshine_posh
fi

# Other engines need a fresh shell after switching
prompt-theme() {
  command prompt-theme "$@" || return
  [[ $1 == --* ]] && return
  local now=starship
  [[ -r $ZSHINE_CONFIG/theme ]] && now=$(<$ZSHINE_CONFIG/theme)
  [[ $now == $ZSHINE_THEME ]] && return
  if (( ${#jobstates} )); then
    [[ ${LC_ALL:-${LC_MESSAGES:-$LANG}} == zh* ]] && print "当前有后台任务，没有自动重载；结束后运行 exec zsh 生效" || print "Background jobs are running; run 'exec zsh' when they finish to apply"
  else
    ZSHINE_SKIP_TIPS=1 exec zsh
  fi
}
zshine() {
  case $1 in
    theme) shift; prompt-theme "$@" ;;
    tips)  shift; tips "$@" ;;
    *)     command zshine "$@" ;;
  esac
}
