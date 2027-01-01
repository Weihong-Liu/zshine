#!/bin/sh
# Removes zshine. --purge also removes its settings. History, zoxide and Atuin data are kept.
set -eu
DEST=${ZSHINE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/zshine}
CONF=${ZSHINE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/zshine}
rc=${ZDOTDIR:-$HOME}/.zshrc
if grep -q '>>> zshine >>>' "$rc" 2>/dev/null && grep -q '<<< zshine <<<' "$rc"; then
  t=$(mktemp); sed '/^# >>> zshine >>>$/,/^# <<< zshine <<<$/d' "$rc" > "$t"; cat "$t" > "$rc"; rm -f "$t"
  echo "Removed the zshine block from $rc"
fi
if [ -f "$DEST/zshine.zsh" ]; then rm -rf "$DEST"; echo "Removed $DEST"; fi
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/zshine"
if [ "${1:-}" = --purge ]; then rm -rf "$CONF"; echo "Removed $CONF"; else echo "Kept your settings in $CONF (--purge removes them)"; fi
echo "Done. Run: exec zsh"
