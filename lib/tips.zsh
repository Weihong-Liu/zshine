# Tips shown when a shell starts. The layout follows the width of the terminal.
#   tips   show all      tips off / tips on   control the automatic display
# Custom rows: lines of  key|description|#color|example  in $ZSHINE_CONFIG/tips.txt
tips() {
  emulate -L zsh
  setopt extended_glob
  local zh; [[ ${LC_ALL:-${LC_MESSAGES:-$LANG}} == zh* ]] && zh=1
  case $1 in
    off) mkdir -p $ZSHINE_CONFIG; : > $ZSHINE_CONFIG/tips-off; print "${${zh:+已关闭，tips on 重新打开}:-Tips are off. Run 'tips on' to re-enable.}"; return ;;
    on)  rm -f $ZSHINE_CONFIG/tips-off; print "${${zh:+已打开}:-Tips are on.}"; return ;;
  esac
  [[ $COLORTERM == (truecolor|24bit) ]] || zmodload zsh/nearcolor 2>/dev/null

  local -a rows key desc col ex f
  local r foot all eg
  if [[ -r $ZSHINE_CONFIG/tips.txt ]]; then
    rows=(${(f)"$(<$ZSHINE_CONFIG/tips.txt)"})
  elif [[ -n $zh ]]; then
    rows=('Ctrl R|搜索历史命令|#82aaff|Ctrl R 再输入 ffmpeg' '文字 ↑|筛选含这些字的历史|#82aaff|输入 git 再按 ↑' '→|补全灰色提示|#82aaff|看到灰字时按 →'
      'z 关键词|跳到去过的目录|#c3e88d|z docs' 'zi|从列表选目录|#c3e88d|zi' 'Ctrl T|查找文件填路径|#ffc777|cat 空格 Ctrl T'
      'Tab|弹出补全列表|#ffc777|cd 空格 Tab' 'll la lt|详细 隐藏 树状|#c099ff|lt src' 'prompt-theme|换主题|#ff98a4|prompt-theme')
  else
    rows=('Ctrl R|search history|#82aaff|Ctrl R, then type ffmpeg' 'text ↑|history with that text|#82aaff|type git, then ↑' '→|accept grey suggestion|#82aaff|→ when grey text shows'
      'z words|jump to a visited dir|#c3e88d|z docs' 'zi|pick a dir from a list|#c3e88d|zi' 'Ctrl T|find a file|#ffc777|cat, space, Ctrl T'
      'Tab|completion menu|#ffc777|cd, space, Tab' 'll la lt|details, hidden, tree|#c099ff|lt src' 'prompt-theme|change the theme|#ff98a4|prompt-theme')
  fi
  if [[ -n $zh ]]; then foot='tips off 关闭' all='tips 查看全部' eg='例如'; else foot='tips off to hide' all='tips shows all' eg='e.g.'; fi
  local -i n=0 i kw=0 dw=${(m)#foot}
  for r in $rows; do
    f=("${(@s:|:)r}"); [[ -n $f[1] && $f[1] != \#* ]] || continue
    key+=("$f[1]") desc+=("$f[2]") col+=("${f[3]:-#82aaff}") ex+=("$f[4]"); n+=1
    (( ${(m)#f[1]} > kw )) && kw=${(m)#f[1]}
    (( ${(m)#f[2]} > dw )) && dw=${(m)#f[2]}
  done
  (( n )) || return 0
  kw+=1

  local -a logo=(
    '             __    _          '
    ' ____  _____/ /_  (_)___  ___ '
    '/_  / / ___/ __ \/ / __ \/ _ \'
    ' / /_(__  ) / / / / / / /  __/'
    '/___/____/_/ /_/_/_/ /_/\___/ ')
  local -i lw=30 half=$(( (n + 2) / 2 )) two=$(( 2 * (kw + dw) + 2 )) mode
  local -i h_side=$(( half > 5 ? half : 5 ))
  # 1 side by side, 2 stacked, 3 one tip, 4 a single line, 5 plain list (tips typed in a narrow pane)
  if   (( COLUMNS >= lw + 3 + two && LINES >= h_side + 6 )); then mode=1
  elif (( COLUMNS >= two && LINES >= half + 12 )); then mode=2
  elif [[ $1 != auto ]]; then mode=5
  elif (( COLUMNS >= 46 && LINES >= 9 )); then mode=3
  else mode=4; fi

  # Colour the logo with a diagonal gradient
  local -a art
  if (( mode < 3 )); then
    local -a stop=(130 170 255 192 153 255 255 152 164 255 199 119)
    local -i x y t s p a b c; local line ch hex
    for (( y = 1; y <= 5; y++ )); do
      line=
      for (( x = 1; x <= lw; x++ )); do
        ch=${${logo[y]}[x]}
        [[ $ch == ' ' ]] && { line+=' '; continue }
        t=$(( (x + y - 2) * 3000 / (lw + 5) )) s=$(( t / 1000 * 3 )) p=$(( t % 1000 ))
        a=$(( stop[s+1] + (stop[s+4] - stop[s+1]) * p / 1000 ))
        b=$(( stop[s+2] + (stop[s+5] - stop[s+2]) * p / 1000 ))
        c=$(( stop[s+3] + (stop[s+6] - stop[s+3]) * p / 1000 ))
        printf -v hex '#%02x%02x%02x' $a $b $c
        line+="%F{$hex}$ch"
      done
      art+=("%B$line%f%b")
    done
  fi

  _tips_cell() {  # one key and description, or the footer after the last one
    local -i k=$1
    if (( k <= n )); then
      REPLY="%B%F{$col[k]}${${(mr:$kw:)key[k]}//\%/%%}%f%b%F{#8f9bc9}${${(mr:$dw:)desc[k]}//\%/%%}%f"
    elif (( k == n + 1 )); then REPLY="%F{#5d6690}$foot%f"
    else REPLY=; fi
  }
  local REPLY left
  case $mode in
    1) for (( i = 1; i <= h_side; i++ )); do
         left=${art[i]:-${(l:$lw:):-}}
         if (( i <= half )); then _tips_cell $i; left+="   $REPLY  "; _tips_cell $(( i + half )); left+=$REPLY; fi
         print -rP -- "$left"
       done ;;
    2) print -rlP -- $art ''
       for (( i = 1; i <= half; i++ )); do _tips_cell $i; left="$REPLY  "; _tips_cell $(( i + half )); print -rP -- "$left$REPLY"; done ;;
    3) # Each new shell shows the next tip
       local cache=${ZSHINE_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/zshine}/tip-index dots
       [[ -d ${cache:h} ]] || mkdir -p ${cache:h}
       [[ -r $cache ]] && i=$(<$cache)
       i=$(( i % n + 1 )); print $i >| $cache
       local sample=; [[ -n $ex[i] ]] && sample="  %F{#5d6690}$eg%f %F{#c8d3f5}${ex[i]//\%/%%}%f"
       local c3=$col[i] bar="%F{$col[i]}▌%f "
       dots="%F{#5d6690}${(l:$((i-1))::·:)}%F{$c3}●%F{#5d6690}${(l:$((n-i))::·:)}%f"
       print -rP -- "$bar%B%F{#c8d3f5}${desc[i]//\%/%%}%f%b"
       print -rP -- "$bar%K{#2f334d}%B%F{$c3} ${key[i]//\%/%%} %f%b%k$sample"
       print -rP -- "$bar$dots   %F{#5d6690}$all%f" ;;
    4) print -rP -- "%F{#82aaff}✦%f %F{#5d6690}$all%f" ;;
    5) for (( i = 1; i <= n + 1; i++ )); do
         if (( i <= n && COLUMNS < kw + dw )); then  # very narrow: description on its own line
           print -rP -- "%B%F{$col[i]}${key[i]//\%/%%}%f%b"; print -rP -- "  %F{#8f9bc9}${desc[i]//\%/%%}%f"
         else _tips_cell $i; print -rP -- "$REPLY"; fi
       done ;;
  esac
  unfunction _tips_cell
}
if [[ -t 0 && -t 1 && -z $ZSHINE_SKIP_TIPS && ! -e $ZSHINE_CONFIG/tips-off ]] && _zshine_on tips && (( LINES >= 6 )); then tips auto; fi
unset ZSHINE_SKIP_TIPS
