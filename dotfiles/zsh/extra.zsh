# 追加のシェル設定

# エイリアス・環境変数・direnv統合は modules/zsh.nix で管理する。

# GitHub トークン（aipf-cpanel 用）
# 注意: 本番環境では環境変数マネージャーを使用してください
# export NODE_AUTH_TOKEN="your_token_here"
if command -v gh >/dev/null 2>&1; then
  NPM_TOKEN="$(gh auth token --hostname github.sakura.codes 2>/dev/null)"
  [[ -n "$NPM_TOKEN" ]] && export NPM_TOKEN || unset NPM_TOKEN
fi

# Copilot CLI 用 GitHub トークン
# security（署名済み標準コマンド）でキーチェーンから読み込むことで、
# copilot 自身（Nix 製・未署名バイナリ）がキーチェーンにアクセスして
# 都度許可を求められる問題を回避する。
# 事前に以下を一度実行してトークンを保存しておくこと:
#   security add-generic-password -a "$USER" -s copilot-github-token -w
GH_TOKEN="$(security find-generic-password -a "$USER" -s copilot-github-token -w 2>/dev/null)"
[[ -n "$GH_TOKEN" ]] && export GH_TOKEN

# sheldon (プラグインマネージャー)
# 使用する場合、以下のコメントを外してください
# eval "$(sheldon source)"

# go-task (タスクランナー)
eval "$(task --completion zsh)"

# HomeManager の構成選択。それ以外は slide リポジトリの変数補完（_task_slide。
# modules/zsh.nix で読み込み）があればそちらへ、無ければ標準補完へ委譲する。
_task_home_manager() {
  if [[ -f Taskfile.yml && -f hosts/work.nix && -f hosts/personal.nix ]] &&
    [[ ${words[2]} == (home|build:home|darwin|build:darwin|nh:build|nh:home|nh:darwin) && CURRENT -eq 3 ]]; then
    if [[ $PREFIX == PROFILE=* ]]; then
      compset -P 'PROFILE='
      compadd work personal
      return
    elif [[ -z $PREFIX || $PREFIX == P* ]]; then
      compadd 'PROFILE=work' 'PROFILE=personal'
      return
    fi
  fi
  if (( $+functions[_task_slide] )); then
    _task_slide "$@"
  else
    _task "$@"
  fi
  # _task・_task_slide は初回呼び出し時に task の補完を自分に登録し直すため、こちらに戻す
  compdef _task_home_manager task
}
compdef _task_home_manager task

# Git プロファイル（~/.config/git/identities/<名前>.gitconfig）の確認・作成
# どのプロファイルが使われるかは modules/git.nix の includeIf ルール
# （リモート URL のホスト / owner。フォールバックは personal）で決まる。
# ここでは中身（user.name / email / signingkey / github.login）だけを扱う。
#
#   git-user [list]   全プロファイルの内容を一覧表示する
#   git-user add <名前> [--name N] [--email E] [--signingkey K] [--login L] [-y]
#                     プロファイルを作成・更新する。未指定の項目は新規作成時のみ対話入力。
#                     既存プロファイルは現在値を表示して上書き確認する（-y で省略）。
#                     他プロファイルと email / signingkey が重複する場合は警告する。
#                     --signingkey には公開鍵（ssh-ed25519 AAAA...）を指定する（1Password の SSH 署名用）。
function git-user() {
  local identities_dir="${XDG_CONFIG_HOME:-$HOME/.config}/git/identities"

  case "${1:-list}" in
    list)
      local f found=0
      for f in "$identities_dir"/*.gitconfig(N); do
        found=1
        echo "${f:t:r}"
        git config --file "$f" --get-regexp '^(user\.(name|email|signingkey)|github\.login)$' | sed 's/^/    /'
      done
      (( found )) || echo "プロファイルがありません ($identities_dir)"
      ;;
    add)
      shift
      local profile="$1"
      if [ -z "$profile" ] || [[ "$profile" == -* ]]; then
        echo "使い方: git-user add <名前> [--name N] [--email E] [--signingkey K] [--login L] [-y]" >&2
        return 1
      fi
      shift
      if [[ ! "$profile" =~ '^[A-Za-z0-9][A-Za-z0-9_.-]*$' ]]; then
        echo "不正なプロファイル名です: $profile" >&2
        return 1
      fi

      local o_name o_email o_key o_login o_yes
      zparseopts -D -E -F -- -name:=o_name -email:=o_email -signingkey:=o_key -login:=o_login y=o_yes -yes=o_yes || return 1

      local target="$identities_dir/$profile.gitconfig"
      local is_new=0
      [ -f "$target" ] || is_new=1
      mkdir -p "$identities_dir"

      # 既存プロファイルがあれば現在値を表示し、上書きの確認を取る
      if (( ! is_new )); then
        echo "プロファイル '$profile' は既に存在します:"
        git config --file "$target" --list | sed 's/^/  /'
        if (( ${#o_yes} == 0 )); then
          local answer
          read -q "answer?指定した項目を上書きしますか? [y/N] "
          echo
          [ "$answer" = "y" ] || { echo "中止しました"; return 1; }
        fi
      fi

      local name="${o_name[2]}" email="${o_email[2]}" key="${o_key[2]}" login="${o_login[2]}"
      if (( is_new )); then
        [ -z "$name" ] && read "name?user.name: "
        [ -z "$email" ] && read "email?user.email: "
        [ -z "$key" ] && read "key?user.signingkey (公開鍵, 空で省略): "
        [ -z "$login" ] && read "login?github.login (空で省略): "
      fi

      [ -n "$name" ] && git config --file "$target" user.name "$name"
      [ -n "$email" ] && git config --file "$target" user.email "$email"
      [ -n "$key" ] && git config --file "$target" user.signingkey "$key"
      [ -n "$login" ] && git config --file "$target" github.login "$login"
      chmod 600 "$target" 2>/dev/null

      # 他プロファイルと email / signingkey が重複していないか確認する
      local other k v
      for other in "$identities_dir"/*.gitconfig(N); do
        [ "$other" = "$target" ] && continue
        for k in user.email user.signingkey; do
          v="$(git config --file "$target" "$k")"
          [ -n "$v" ] && [ "$v" = "$(git config --file "$other" "$k")" ] &&
            echo "警告: $k が '${other:t:r}' と同じです: $v" >&2
        done
      done

      echo "プロファイル '$profile' を保存しました ($target):"
      git config --file "$target" --list
      ;;
    *)
      echo "使い方: git-user [list] | git-user add <名前> ..." >&2
      return 1
      ;;
  esac
}

_git_user() {
  local -a subcmds=(list add)
  (( CURRENT == 2 )) && _describe 'subcommand' subcmds
}
compdef _git_user git-user

# Nix で管理しているツールの現在のバージョン一覧
# home.packages で入れた実体は /etc/profiles/per-user/$USER/bin にシンボリックリンクされ、
# その先の /nix/store/<hash>-<name>-<version>/... から名前とバージョンを抽出して一覧表示する。
# --version 等をツールごとに個別実装する必要がなく、実際にインストールされている
# 内容と常に一致する（packages.nix と手動でズレることがない）。
function tool-versions() {
  local profile_bin="/etc/profiles/per-user/$USER/bin"
  local f target
  for f in "$profile_bin"/*(N); do
    target=$(readlink -f "$f" 2>/dev/null) || continue
    [[ "$target" == /nix/store/* ]] || continue
    echo "$target" | sed -E 's|^/nix/store/[a-z0-9]+-([^/]+)/.*|\1|'
  done | sort -u
}

# ghq + peco 関数
function peco-src () {
  local selected_dir=$(ghq list -p | peco --query "$LBUFFER")
  if [ -n "$selected_dir" ]; then
    BUFFER="cd ${selected_dir}"
    zle accept-line
  fi
  zle clear-screen
}
zle -N peco-src
bindkey '^]' peco-src

# MySQL/MariaDB PKG_CONFIG_PATH
# export PKG_CONFIG_PATH="$(brew --prefix)/opt/mariadb-connector-c/lib/pkgconfig:$PKG_CONFIG_PATH"
