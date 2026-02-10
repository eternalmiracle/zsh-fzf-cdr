fzf-cdr() {
  local fzf_opts="${ZSH_FZF_CDR_FZF_OPTS:=--reverse --height 40%}"
  local expect_key="${ZSH_FZF_CDR_EXPECT_KEY:=ctrl-j}"
  local out=$(cdr -l | awk '{print $2}' | fzf ${=fzf_opts} --query "$LBUFFER" --expect=$expect_key)

  # fzfがキャンセルされた（Escなど）場合は何もしない
  local ret=$?
  if [ -z "$out" ]; then
    zle reset-prompt
    return $ret
  fi

  # 1行目:押されたキー、2行目:ディレクトリ
  local key=$(head -1 <<< "$out")
  local selected_dir=$(sed -n '2p' <<< "$out")

  if [ -n "$selected_dir" ]; then
    BUFFER="cd ${selected_dir}"

    # Enter（キーが空）の場合は即実行、それ以外の場合は入力のみ
    if [ -z "$key" ]; then
      zle accept-line
    else
      # カーソルを行末に移動させる
      zle end-of-line
      zle reset-prompt
    fi
  fi
}

zle -N fzf-cdr
bindkey '^h' fzf-cdr

