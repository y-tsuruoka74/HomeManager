# Git ユーザー管理（複数マシン・複数プロファイル）

`user.name` / `user.email` / `user.signingkey` はマシン・アカウントごとに異なるため Nix では管理せず、
`~/.config/git/identities/<名前>.gitconfig`（Nix管理外）に置く。**どのプロファイルを使うか**は
`modules/git.nix` の `includeIf` ルール（リモート URL で判定）で決まる。

| 条件（リモート URL） | プロファイル |
|---|---|
| 上記のどれにも当たらない（リモート無しの `git init` 直後を含む） | `personal`（フォールバック） |
| `github.sakura.codes` 上のリモート | `work` |
| `github.com` の owner が `y-tsuruoka74` | `personal` |
| `github.com` の owner が `crane74` | `personal-crane74` |

owner は URL の `<ホスト>/<owner>/<リポジトリ>` の部分（アカウント名または Organization 名）。
Organization のリポジトリはアカウント名ではなく組織名が owner になるため、個別にルールが必要。

- ディレクトリ配置には依存しない。ルールを足すときは `modules/git.nix` の `hostProfiles` / `accounts` に1件足し、同名のプロファイルを `git-user add` で作る。
- 手動の切り替えは無い。プロファイルが無いマシンでは、該当ルールの `include` が黙って無視される。
- 今どのプロファイルが効いているかは `task git:whoami`、署名できるかは `task git:sign:check`。

## プロファイルの作成・確認

`git-user`（`dotfiles/zsh/extra.zsh`）で `~/.config/git/identities/<名前>.gitconfig` を作成・確認する。
名前は `modules/git.nix` の `accounts` / `hostProfiles` に書いたプロファイル名（`personal` / `work` / `personal-crane74`）を使う。

```bash
git-user                      # 全プロファイルの内容を一覧表示
git-user add personal --name "<名前>" --email "<メール>" \
  --signingkey "ssh-ed25519 AAAA..." --login "<GitHubログイン名>"
git-user add work -y --signingkey "ssh-ed25519 BBBB..."   # 既存の項目だけ更新（-y で上書き確認を省略）
```

- 未指定の項目は新規作成時のみ対話入力。既存プロファイルは現在値を表示して上書き確認する。
- 他のプロファイルと `email` / `signingkey` が同じ場合は警告する（同じ公開鍵は複数の GitHub アカウントに登録できない）。
- `--signingkey` には 1Password の SSH 鍵の公開鍵を指定する。署名の設定（`gpg.format = ssh` など）は `modules/git.nix` に共通で入っている。
