# fzf, atuin, zoxide, eza
if [[ -t 0 ]] && (( $+commands[fzf] )) && _zshine_on fzf; then
  if (( $+commands[fd] )); then
    : ${FZF_DEFAULT_COMMAND:='fd --type f --hidden --exclude .git'}
    : ${FZF_CTRL_T_COMMAND:=$FZF_DEFAULT_COMMAND}
    : ${FZF_ALT_C_COMMAND:='fd --type d --hidden --exclude .git'}
    export FZF_DEFAULT_COMMAND FZF_CTRL_T_COMMAND FZF_ALT_C_COMMAND
  fi
  (( $+commands[bat] )) && export FZF_CTRL_T_OPTS=${FZF_CTRL_T_OPTS:-"--preview 'bat --color=always --style=numbers --line-range=:200 {}'"}
  source <(fzf --zsh)
  (( $+widgets[fzf-tab-complete] )) && bindkey '^I' fzf-tab-complete
fi
zstyle ':fzf-tab:complete:(cd|z|ls|ll|la|lt|eza|cat|bat|less|vim|nvim|code|cp|mv|open):*' fzf-preview \
  'if [[ -d $realpath ]]; then eza -1 --color=always $realpath 2>/dev/null || ls -1 $realpath; elif [[ -f $realpath ]]; then bat --color=always --style=numbers --line-range=:200 $realpath 2>/dev/null || head -200 $realpath; fi'

(( $+commands[atuin] )) && _zshine_on atuin && eval "$(atuin init zsh --disable-up-arrow)"
(( $+commands[zoxide] )) && _zshine_on zoxide && { unalias z zi 2>/dev/null; eval "$(zoxide init zsh)" }

if _zshine_on aliases; then
  if (( $+commands[eza] )); then
    alias ll='eza -lh --git --group-directories-first'
    alias la='eza -lah --git --group-directories-first'
    alias lt='eza --tree --level=2 --group-directories-first'
  else
    alias ll='ls -lh' la='ls -lAh'
  fi
fi
