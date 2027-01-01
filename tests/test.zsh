#!/usr/bin/env zsh
# Checks an installed zshine in the current $HOME. Run install.sh first.
H=${ZSHINE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/zshine}; fails=0
ok() { if [[ $1 == 0 ]]; then print "ok    $2"; else print "FAIL  $2${3:+: $3}"; (( fails++ )); fi }
for f in $H/zshine.zsh $H/lib/*.zsh $H/bin/prompt-theme; do zsh -n $f; ok $? "syntax ${f:t}"; done
for f in $H/install.sh $H/uninstall.sh $H/bin/zshine; do sh -n $f; ok $? "syntax ${f:t}"; done
zsh -ic exit >/dev/null 2>&1 </dev/null   # first start builds the completion cache
out=$(zsh -ic exit 2>&1 </dev/null); [[ -z $out ]]; ok $? "silent without a terminal" "$out"

# A real interactive shell on a pseudo terminal
zmodload zsh/zpty; r=$(mktemp); probe=$(mktemp); export ZSHINE_PROBE_OUT=$r
cat > $probe <<'PROBE'
{ for k in '^R' '^T' '^I' '^[[A'; do bindkey $k; done; whence -w z tips prompt-theme; alias ll
  print prompt=$+functions[starship_precmd]$+functions[prompt_starship_precmd]
  print autosuggest=$+functions[_zsh_autosuggest_start]; print END } > $ZSHINE_PROBE_OUT 2>&1
PROBE
zpty -b sh "stty cols 100 rows 40; TERM=xterm-256color zsh -i"
screen=
drain() { local c; while zpty -rt sh c 2>/dev/null; do screen+=$c; done }
for i in {1..80}; do sleep .1; drain; (( i > 25 )) && [[ $screen == *'❯'* ]] && break; done
zpty -w sh "source $probe"
for i in {1..80}; do sleep .1; drain; grep -q '^END' $r && break; done
zpty -d sh; res=$(<$r); rm -f $r $probe
[[ $screen == *'tips off'* ]]; ok $? "interactive: tips card"

# The tips card must fit every width, in both languages
bad=$(zsh -fc '
  setopt extended_glob; zmodload zsh/nearcolor; _zshine_on() { false }
  ZSHINE_CONFIG=/nonexistent ZSHINE_CACHE=$(mktemp -d) LINES=40; source $1
  for l in en_US.UTF-8 zh_CN.UTF-8; do LANG=$l; for arg in auto ""; do for (( w = 24; w <= 130; w++ )); do
    COLUMNS=$w; for line in "${(@f)$(tips $arg)}"; do
      line=${line//$'"'\\e'"'\[[0-9;]#m/}; (( ${(m)#line} <= w )) || print "$l $w ${(m)#line}"
    done; done; done; done; rm -rf $ZSHINE_CACHE' zsh $H/lib/tips.zsh 2>&1)
[[ -z $bad ]]; ok $? "tips fit every width" "${bad[1,200]}"
for want in atuin-search fzf-file-widget fzf-tab-complete history-substring-search-up 'z: function' 'tips: function' 'prompt-theme: function' 'll=' 'autosuggest=1'; do
  [[ $res == *$want* ]]; ok $? "interactive: $want"
done
[[ $res == *prompt=*1* ]]; ok $? "interactive: starship prompt"

# Every theme must render without errors
if (( $+commands[timeout] )); then export LIMIT='timeout 15'; else export LIMIT='perl -e alarm(15);exec(@ARGV)'; fi
export T=$(mktemp -d) PT=$H/bin/prompt-theme
$PT --preview starship/plain >/dev/null 2>&1
cat > $T/one.sh <<'S'
k=$(echo "$1" | tr / _); $LIMIT "$PT" --preview "$1" > "$T/$k.out" 2> "$T/$k.err" < /dev/null; r=$?
[ $r -ne 0 ] || [ -s "$T/$k.err" ] && echo "$1 rc=$r $(head -1 "$T/$k.err")"; exit 0
S
n=$($PT --list | wc -l); bad=$($PT --list | xargs -P ${JOBS:-4} -n 1 sh $T/one.sh)
[[ -z $bad ]]; ok $? "$(( n )) themes render" "$bad"
(( n >= ${MIN_THEMES:-280} )); ok $? "theme count $(( n ))"
# simonoff continues lines with a backslash: two lines on screen, no window title. Wide, as it cuts long host names
if [[ -d $H/vendor/omz ]]; then
  o=$(FZF_PREVIEW_COLUMNS=300 TERM=xterm-256color zsh -f $H/lib/omz-preview.zsh simonoff 0 < /dev/null)
  (( ${#${(f)o}} == 2 )) && [[ $o != *$'\e]'* ]]; ok $? "continued prompt lines stay joined" "${(V)o}"
fi
rm -rf $T

# Switching uses a throwaway config
c=$(mktemp -d); ( export ZSHINE_CONFIG=$c
  $PT dracula >/dev/null && cmp -s $c/starship.toml $H/themes/starship/dracula.toml || exit 1
  print '# edited' >> $c/starship.toml; $PT nord >/dev/null; [[ -e $c/themes/custom.toml ]] || exit 2
  ! $PT no-such-theme 2>/dev/null || exit 3
  (( ${MIN_THEMES:-280} < 100 )) || { $PT omz/agnoster >/dev/null && [[ $(<$c/theme) == omz/agnoster ]] } || exit 4 )
ok $? "switching themes" "step $?"; rm -rf $c
# Update check, against a local repository with a stub installer
u=$(mktemp -d)
( export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
  mkdir $u/src; cp -R $H/bin $H/lib $u/src; echo 'echo deps-refreshed' > $u/src/install.sh; cd $u/src
  git init -q && git add . && git commit -qm one && git clone -q --depth 1 file://$u/src $u/app && git commit -q --allow-empty -m 'shiny news' ) >/dev/null 2>&1
start() {  # mode, key to press; prints what a new shell shows
  local o c; zpty -b up "stty cols 100 rows 30; LANG=C LC_ALL= ZSHINE_UPDATE=$1 ZSHINE_HOME=$u/app ZSHINE_CACHE=$u zsh -fic 'source $u/app/lib/update.zsh; echo DONE'"
  for i in {1..100}; do sleep .05; while zpty -rt up c 2>/dev/null; do o+=$c; done
    [[ -n $2 && $o == *'[Y/n]'* ]] && { zpty -wn up $2; 2=; }; [[ $o == *DONE* ]] && break; done
  zpty -d up; print -r -- $o
}
found() { for i in {1..50}; do [[ -e $u/update-found ]] && return; sleep .1; done; return 1 }
behind() { [[ $(git -C $u/app rev-parse HEAD) != $(git -C $u/src rev-parse HEAD) ]] }
o=$(start off); sleep .3; [[ ! -e $u/update-next ]]; ok $? "update: off does nothing" "$o"
o=$(start ask); found && [[ $o != *'Update now'* ]]; ok $? "update: found in the background" "$o"
o=$(start remind); [[ $o == *'zshine update'* ]] && behind; ok $? "update: remind only tells" "$o"
o=$(start ask n); [[ $o == *'next check'* && ! -e $u/update-found ]] && behind; ok $? "update: answer no" "$o"
o=$(start ask); sleep .3; [[ $o != *'Update now'* && ! -e $u/update-found ]]; ok $? "update: no second question before the next check" "$o"
rm $u/update-next; start ask >/dev/null; found
o=$(start ask y); [[ $o == *'shiny news'*deps-refreshed* ]] && ! behind; ok $? "update: answer yes" "$o"
rm $u/update-next; o=$(start ask); sleep .5; [[ ! -e $u/update-found ]]; ok $? "update: quiet when current" "$o"
git -C $u/src -c user.name=t -c user.email=t@t commit -q --allow-empty -m 'more news'; rm $u/update-next; start auto >/dev/null; found
o=$(start auto); [[ $o == *'more news'* ]] && ! behind; ok $? "update: auto" "$o"
git -C $u/app remote set-url origin file://$u/gone; rm $u/update-next; o=$(start ask); sleep .3
[[ $o != *(fatal|error)* ]] && (( $(<$u/update-next) < $(date +%s) + 3700 )); ok $? "update: offline is silent and retried" "$o"
rm -rf $u
(( $(grep -c '>>> zshine >>>' ${ZDOTDIR:-$HOME}/.zshrc) == 1 )); ok $? "one block in .zshrc"
print; (( fails )) && { print "$fails failed"; exit 1 } || print "all passed"
