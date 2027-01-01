# Looks for a new version now and then, like oh-my-zsh. The network is only used in the background:
# one shell finds the update, a later one tells you about it.
#   ZSHINE_UPDATE=ask|remind|auto|off   ZSHINE_UPDATE_DAYS=7   (set them in $ZSHINE_CONFIG/config.zsh)
_zshine_update() {
  emulate -L zsh
  local mode=${ZSHINE_UPDATE:-ask} next=$ZSHINE_CACHE/update-next found=$ZSHINE_CACHE/update-found
  [[ $mode != off && -t 0 && -t 1 && -e $ZSHINE_HOME/.git ]] && (( $+commands[git] )) || return 0
  zmodload zsh/datetime
  local zh; [[ ${LC_ALL:-${LC_MESSAGES:-$LANG}} == zh* ]] && zh=1

  local -i due=0; [[ -r $next ]] && due=$(<$next)
  if (( EPOCHSECONDS >= due )); then
    print $(( EPOCHSECONDS + 3600 )) >| $next   # retry in an hour if this check fails
    setopt local_traps; trap '' HUP   # inherited: the check finishes even if the window closes right away
    ( cd $ZSHINE_HOME || exit
      export GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=15
      sha=$(git ls-remote origin HEAD); sha=${sha%%[[:space:]]*}
      [[ -n $sha ]] || exit
      print $(( EPOCHSECONDS + 86400 * ${ZSHINE_UPDATE_DAYS:-7} )) >| $next
      # A commit we already have is not news
      git cat-file -e $sha || { print $sha >| $found.$$ && mv -f $found.$$ $found }
    ) </dev/null &>/dev/null &!
    trap - HUP
  fi

  [[ -r $found ]] || return 0
  if git -C $ZSHINE_HOME cat-file -e "$(<$found)" 2>/dev/null; then rm -f $found; return 0; fi
  local note="${${zh:+zshine 有新版本，运行 zshine update 更新}:-A new zshine version is available: run zshine update}"
  if [[ $mode == remind ]]; then print -P "%F{yellow}✦%f $note"; return 0; fi

  # Of several shells starting together, only the one that gets the file goes on
  local mine=$found.claim.$$
  mv $found $mine 2>/dev/null || return 0
  if [[ $mode != auto ]]; then
    # Do not take keys that were typed ahead as the answer
    local tty=$(stty -g) key; local -i typed=0
    zmodload zsh/zselect; stty -icanon; zselect -t 0 -r 0 && typed=1; stty $tty
    if (( typed )); then mv $mine $found; print -P "%F{yellow}✦%f $note"; return 0; fi
    print -nP "%F{yellow}✦%f ${${zh:+zshine 有新版本，现在更新吗？}:-A new zshine version is available. Update now?} [Y/n] "
    read -k 1 key || key=n
    [[ $key == $'\n' ]] || print
    if [[ $key != [yY$'\n'] ]]; then
      rm -f $mine; print "${${zh:+好的，下次检查时再提醒。也可以随时运行 zshine update}:-OK, until the next check. You can run zshine update at any time}"
      return 0
    fi
  fi
  rm -f $mine
  $ZSHINE_HOME/bin/zshine update </dev/null || print "${${zh:+更新没有成功，稍后可运行 zshine update 重试}:-The update did not succeed; run zshine update to try again}"
}
_zshine_update
unfunction _zshine_update
