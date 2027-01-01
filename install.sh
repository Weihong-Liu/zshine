#!/bin/sh
# zshine installer for macOS and Linux (x86_64, arm64). No root needed unless zsh/git/curl are missing.
#   --yes        no questions        --minimal    Starship themes only
#   --no-zshrc   do not touch .zshrc --deps-only  refresh tools and plugins only
set -eu
REPO=${ZSHINE_REPO:-https://github.com/Weihong-Liu/zshine}
GH=${ZSHINE_GITHUB:-https://github.com}   # set to a mirror; downloads are still checksum-verified
DEST=${ZSHINE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/zshine}
CONF=${ZSHINE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/zshine}
YES= MINIMAL= NORC= DEPS=
for a in "$@"; do case $a in
  --yes|-y) YES=1 ;; --minimal) MINIMAL=1 ;; --no-zshrc) NORC=1 ;; --deps-only) DEPS=1 ;;
  -h|--help) sed -n '2,4s/^# *//p' "$0"; exit 0 ;;
  *) echo "unknown option: $a" >&2; exit 2 ;;
esac; done
info() { printf '\033[36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[33mwarning:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }
ask() {  # question -> 0 for yes. Without a terminal the answer is no.
  [ -n "$YES" ] && return 1
  { : < /dev/tty; } 2>/dev/null || return 1
  printf '%s [y/N] ' "$1" > /dev/tty; read -r r < /dev/tty || return 1
  case $r in y|Y|yes) return 0 ;; *) return 1 ;; esac
}
has() { command -v "$1" >/dev/null 2>&1; }

case $(uname -s) in Darwin) os=darwin ;; Linux) os=linux ;; *) die "unsupported system: $(uname -s)" ;; esac
case $(uname -m) in x86_64|amd64) arch=x86_64 ;; arm64|aarch64) arch=arm64 ;; *) die "unsupported CPU: $(uname -m)" ;; esac

# 1. Base packages
need=
for c in zsh git curl tar; do has $c || need="$need $c"; done
# Alpine ships part of zsh separately
if has apk && ! zsh -fc 'autoload -Uz +X vcs_info' 2>/dev/null; then need="$need zsh-vcs"; fi
if [ -n "$need" ]; then
  sudo=; [ "$(id -u)" = 0 ] || sudo=sudo
  if has apt-get; then pm="$sudo apt-get update && $sudo apt-get install -y$need ca-certificates"
  elif has dnf; then pm="$sudo dnf install -y$need"
  elif has yum; then pm="$sudo yum install -y$need"
  elif has pacman; then pm="$sudo pacman -Sy --noconfirm$need"
  elif has zypper; then pm="$sudo zypper install -y$need"
  elif has apk; then pm="$sudo apk add$need"
  elif has brew; then pm="brew install$need"
  else die "please install:$need"; fi
  info "Installing:$need"
  if [ -n "$YES" ] || ask "Run: $pm ?"; then sh -c "$pm"; else die "please install:$need"; fi
fi

# 2. zshine itself
src=$(cd "$(dirname "$0")" 2>/dev/null && pwd || echo /)
if [ ! -f "$src/zshine.zsh" ]; then
  if [ -d "$DEST/.git" ]; then git -C "$DEST" pull -q --ff-only
  elif [ -e "$DEST" ]; then die "$DEST exists and is not a git checkout; run 'zshine uninstall' first"
  else info "Downloading zshine"; git clone -q --depth 1 "$REPO" "$DEST"; fi
elif [ "$src" != "$DEST" ]; then
  info "Installing from $src"; mkdir -p "$DEST"
  (cd "$src" && tar -cf - VERSION LICENSE versions.lock plugins.lock install.sh uninstall.sh zshine.zsh bin lib themes) | (cd "$DEST" && tar -xf -)
fi
V=$DEST/vendor; mkdir -p "$V/bin" "$V/plugins" "$CONF/themes"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT; trap 'exit 1' INT TERM

# 3. Tools: keep what the system has, download the rest (pinned and verified)
sha() { if has sha256sum; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
fzf_ok() {  # the picker and key bindings need fzf 0.54+
  v=$(fzf --version 2>/dev/null | cut -d' ' -f1); mi=${v#*.}; mi=${mi%%.*}
  case $v in 0.*) [ "$mi" -ge 54 ] 2>/dev/null ;; [1-9]*) true ;; *) false ;; esac
}
get_tool() {
  t=$1; line=$(grep "^$t $os $arch " "$DEST/versions.lock" || true)
  if [ -z "$line" ]; then
    if has brew; then brew install "$t" >"$tmp/$t.log" 2>&1 || { warn "brew could not install $t (optional)"; return 0; }
    else warn "no prebuilt $t for $os/$arch (optional)"; fi
    return 0
  fi
  set -- $line; path=$4 sum=$5
  curl -fsSL --retry 3 --connect-timeout 20 -o "$tmp/$t.dl" "$GH/$path" || { warn "could not download $t"; return 1; }
  [ "$(sha "$tmp/$t.dl")" = "$sum" ] || { warn "checksum mismatch for $t, skipped"; return 1; }
  case $path in
    *.tar.gz) mkdir -p "$tmp/$t.d"; tar -xzf "$tmp/$t.dl" -C "$tmp/$t.d"; f=$(find "$tmp/$t.d" -type f -name "$t" | head -1) ;;
    *) f=$tmp/$t.dl ;;
  esac
  [ -n "$f" ] || { warn "$t not found in archive"; return 1; }
  chmod +x "$f"
  "$f" --version >/dev/null 2>&1 || "$f" version >/dev/null 2>&1 || { warn "$t does not run on this system, skipped"; return 0; }
  mv -f "$f" "$V/bin/$t"
}
# 4. Plugins and theme collections, pinned to commits
get_repo() {  # dir repo commit [sparse paths]
  d=$V/$1 r=$2 c=$3; shift 3
  [ "$(cat "$d/.zshine-commit" 2>/dev/null)" = "$c" ] && return 0
  n=$tmp/repo-$(echo "$d" | tr / _); git init -q "$n"; git -C "$n" remote add origin "$GH/$r"
  [ $# -gt 0 ] && { git -C "$n" sparse-checkout set "$@" 2>/dev/null || true; }
  git -C "$n" fetch -q --depth 1 --filter=blob:none origin "$c" && git -C "$n" -c advice.detachedHead=false checkout -q FETCH_HEAD || { warn "could not download $r"; return 1; }
  rm -rf "$n/.git"; echo "$c" > "$n/.zshine-commit"; rm -rf "$d"; mkdir -p "$(dirname "$d")"; mv "$n" "$d"
}
info "Installing tools and plugins"
tools="starship fzf atuin zoxide eza bat fd"; [ -n "$MINIMAL" ] || tools="$tools oh-my-posh"
pids=
for t in $tools; do
  if [ -z "$DEPS" ] || [ ! -x "$V/bin/$t" ]; then
    [ -x "$V/bin/$t" ] || { has "$t" && { [ "$t" != fzf ] || fzf_ok; } && continue; }
  fi
  get_tool "$t" & pids="$pids $!"
done
while read -r dir repo commit paths; do
  case $dir in ''|'#'*) continue ;; omz|posh) [ -n "$MINIMAL" ] && continue ;; esac
  get_repo "$dir" "$repo" "$commit" $paths & pids="$pids $!"
done < "$DEST/plugins.lock"
fail=; for p in $pids; do wait "$p" || fail=1; done
PATH=$V/bin:$PATH; export PATH
if has starship; then
  mkdir -p "$V/starship-presets"
  for p in $(starship preset --list); do starship preset "$p" -o "$V/starship-presets/$p.toml" 2>/dev/null || true; done
fi
[ -n "$DEPS" ] && { [ -z "$fail" ] && info "Up to date" || warn "some downloads failed; run 'zshine update' again"; exit 0; }

# 5. First-time configuration. Existing files are never overwritten.
[ -f "$HOME/.config/starship.toml" ] && [ ! -e "$CONF/themes/my-starship.toml" ] && cp "$HOME/.config/starship.toml" "$CONF/themes/my-starship.toml"
if [ ! -e "$CONF/theme" ]; then
  theme=plain
  printf '\n  Icon test:  \356\202\266\356\202\260  \357\220\230  \356\234\230\n'
  ask "  Do you see a half circle, an arrow, a git branch and a logo (not boxes)?" && theme=tokyo-tags
  "$DEST/bin/prompt-theme" "$theme" || true
fi
acfg=${ATUIN_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/atuin}
if has atuin && [ ! -e "$acfg/config.toml" ]; then
  mkdir -p "$acfg"
  printf '%s\n' '# Written by zshine. History stays on this machine unless you log in to a sync server.' \
    'auto_sync = false' 'update_check = false' '# Put the selected command on the prompt instead of running it' 'enter_accept = false' \
    'bind_up_arrow = false' 'bind_ai_resume = false' > "$acfg/config.toml"
  hist=${HISTFILE:-${ZDOTDIR:-$HOME}/.zsh_history}
  [ -s "$hist" ] && { HISTFILE=$hist atuin import zsh >/dev/null 2>&1 && info "Imported zsh history into Atuin" || warn "could not import history"; }
fi
if has zoxide && [ -s "$HOME/.z" ] && [ -z "$(zoxide query -l 2>/dev/null | head -1)" ]; then
  zoxide import z >/dev/null 2>&1 && info "Imported directories from ~/.z" || true
fi

# 6. .zshrc
rc=${ZDOTDIR:-$HOME}/.zshrc
if [ -z "$NORC" ] && ! grep -q '>>> zshine >>>' "$rc" 2>/dev/null; then
  if [ -e "$rc" ]; then b=$rc.before-zshine-$(date +%Y%m%d-%H%M%S); cp -p "$rc" "$b"; info "Backed up .zshrc to $b"; fi
  printf '\n# >>> zshine >>>\n[ -r "%s/zshine.zsh" ] && source "%s/zshine.zsh"\n# <<< zshine <<<\n' "$DEST" "$DEST" >> "$rc"
  grep -q 'nvm.sh' "$rc" && warn "your .zshrc loads nvm, which often takes a second or more; remove those lines and zshine will load it on demand"
  grep -qE '^[^#]*(powerlevel10k|p10k)' "$rc" && warn "Powerlevel10k is active, so zshine leaves your prompt alone; remove it to use prompt-theme"
fi
[ -z "$fail" ] || warn "some downloads failed; run this installer again to retry"
info "Done. Open a new terminal, or run: exec zsh"
case ${SHELL:-} in */zsh) ;; *) info "zsh is not your login shell yet. To switch: chsh -s $(command -v zsh)" ;; esac
