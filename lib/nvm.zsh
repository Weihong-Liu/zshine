# Lazy nvm: node is on PATH right away, nvm itself loads on first use.
# Only active when nvm is installed and .zshrc did not already load it.
if _zshine_on nvm && (( ! $+functions[nvm] )); then
  : ${NVM_DIR:=$HOME/.nvm}
  for _zshine_nvm in $NVM_DIR/nvm.sh /opt/homebrew/opt/nvm/nvm.sh /usr/local/opt/nvm/nvm.sh; do
    [[ -s $_zshine_nvm ]] && break
    _zshine_nvm=
  done
  if [[ -n $_zshine_nvm ]]; then
    export NVM_DIR
    nvm() {
      unfunction nvm
      source $_zshine_nvm --no-use
      nvm "$@"
    }
    () {
      local v; local -a d
      [[ -r $NVM_DIR/alias/default ]] && v=$(<$NVM_DIR/alias/default)
      v=${v#v}
      [[ -n $v ]] && d=($NVM_DIR/versions/node/v${v}(|.*)(N/nOn))
      # Aliases such as lts/* or node: use the newest installed version
      (( $#d )) || d=($NVM_DIR/versions/node/v*(N/nOn))
      (( $#d )) && { export NVM_BIN=$d[1]/bin; path=($NVM_BIN $path) }
    }
  else
    unset _zshine_nvm
  fi
fi
