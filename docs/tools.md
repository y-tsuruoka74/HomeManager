# ツール別の運用メモ

## Codex CLI の更新

Codex CLI は Home Manager の `modules/ai/codex.nix` だけで管理します。
公式の安定版パッケージをバージョンと SHA-256 で固定し、同梱の実行環境も保持します。
standalone インストーラー・npm・Homebrew での Codex CLI の追加インストールは行いません。
`~/.codex` の認証・設定・会話履歴・スキルは引き続き保持します。

`nix flake update` ではこの Codex のバージョンは更新されません。更新時は以下を実施します。

1. [公式の最新安定版](https://github.com/openai/codex/releases/latest) を確認する。
2. `modules/ai/codex.nix` の `codexRelease.version` と、
   `codex-package-{aarch64,x86_64}-apple-darwin.tar.gz` の各 SHA-256 を更新する。
   ハッシュは GitHub Releases API の各 asset の `digest` で確認できる。
3. `task check` で検証し、`task home`（Home Manager のみ）または `task darwin` で適用する。
4. 新しいターミナルで `type -a codex` と `codex --version` を確認する。

CLI の起動は Home Manager のラッパーを経由し、ステータスラインと hooks の設定を適用します。

## Claude Code のプラグイン・スキルの更新

superpowers・公式プラグインマーケットプレイス・knowledge-work-plugins・archify・humanlayer/skills は
`flake.nix` の inputs（`flake = false`）で固定し、`modules/ai/claude.nix` から配置している。

```bash
nix flake update                      # 他の入力とまとめて更新
nix flake update archify              # 個別に更新
```

superpowers だけはリリースタグ（`github:obra/superpowers/v5.0.6`）で固定しているため、
更新時は `flake.nix` のタグを書き換えてから `nix flake update superpowers` を実行する。

## コミット前の秘密情報チェック（betterleaks）

全リポジトリ共通で、コミットのたびにステージ済みの変更を `betterleaks` で検査する。
問題がなければ何も表示されず、検出した場合は場所とルール名を値を伏せて表示し、コミットを止める。

設定は `modules/git.nix` の `hook.betterleaks`（git の config-based hooks）。
`core.hooksPath` は使わないため、各リポジトリのフック（`.git/hooks`、husky、lefthook 等）も
従来どおり実行される（betterleaks が先、リポジトリ側が後）。

```bash
git hook list pre-commit                     # このリポジトリで動く pre-commit を確認
git commit --no-verify                       # 一度だけスキップ（誤検知の場合など）
git config hook.betterleaks.enabled false    # このリポジトリだけ無効化
```

誤検知を恒久的に除外するには、リポジトリ直下の `.gitleaksignore` に検出結果のフィンガープリントを書く。

Nix の git（2.56）と macOS 標準の `/usr/bin/git`（2.54）の両方で動作を確認済み。
config-based hooks に対応していない古い git からのコミットでは実行されない。

## lazygitのAIコミットメッセージ生成

files画面で `Ctrl-y` を押すと、ステージ済みの差分から日本語のConventional Commits形式の
コミットメッセージを生成する。既定ではClaude Haikuを先に実行し、Claude CLIが存在しない、
または認証・実行エラーになった場合はCodex CLIの軽量モデルへ自動的にフォールバックする。
Codexはread-onlyで実行する。

```bash
# 既定値
export LAZYGIT_COMMIT_AI_PROVIDER=auto
export LAZYGIT_COMMIT_CODEX_MODEL=gpt-5.4-mini
export LAZYGIT_COMMIT_CODEX_REASONING=low
```

特定のproviderへ固定する場合は、lazygitを起動する前に指定する。

```bash
export LAZYGIT_COMMIT_AI_PROVIDER=claude
# または
export LAZYGIT_COMMIT_AI_PROVIDER=codex
lazygit
```

## プロセス監視（lazygit / live-server）

lazygit監視は15分ごとのCPU観測が30%以上のまま60分継続した場合に終了します。
観測間隔が30分を超えた場合・低CPU・プロセスの消滅やPID再利用では履歴をリセットします。
これは観測点での判定であり、その間のCPU使用率の連続測定ではありません。
履歴は `~/.local/state/process-watchdog/lazygit.json`、live-serverの終了条件は従来どおり起動後120分です。

## Rex のテーマ

`dotfiles/rex/themes/wezterm` は Home Manager では配置しない。WezTerm と同じ配色の Ghostty 形式テーマで、
Rex の Settings > Themes > Import Theme から手動で読み込む。
`dotfiles/wezterm/wezterm.lua` の配色を変えた場合は、こちらも合わせて更新する。

## バージョン管理

言語・ツールのバージョンは基本的に `packages.nix` で Nix 管理する（グローバルに1バージョン）。
プロジェクト単位で異なるバージョンが必要な場合は **Nix devshell** を使う。

（旧: mise でグローバル管理していたが、プロジェクト単位の切り替えには実際には使っておらず
グローバルインストーラーとしての役割しかなかったため、重複を避けて Nix に統合した）

### Nix devshell（プロジェクト単位）

`dotfiles/nix/devshell.nix` を雛形としてプロジェクトに `flake.nix` としてコピーし、必要な言語だけ残して使います。
direnv と組み合わせることでプロジェクトに入ると自動で環境が切り替わります:

```bash
echo "use flake" > .envrc
direnv allow
```
