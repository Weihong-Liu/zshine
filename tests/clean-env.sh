#!/bin/sh
# Install twice, test, uninstall, all in the current (disposable!) $HOME. Used for containers.
set -e
cd "$(dirname "$0")/.."
printf '# my settings\nexport FOO=bar\n' > "$HOME/.zshrc"
sh install.sh --yes; sh install.sh --yes
zsh tests/test.zsh
"${XDG_DATA_HOME:-$HOME/.local/share}/zshine/bin/zshine" doctor
sh uninstall.sh --purge
if grep -q zshine "$HOME/.zshrc"; then echo "FAIL leftover in .zshrc"; exit 1; fi
grep -q 'FOO=bar' "$HOME/.zshrc" && echo "uninstall clean"
