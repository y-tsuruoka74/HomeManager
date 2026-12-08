# Home Manager Configuration

nix-darwin + Home Manager で macOS 環境全体（CLI・dotfiles・Homebrew・システム設定）を宣言的に管理するリポジトリです。

## 前提条件

- Nix（[Determinate Nix](https://github.com/DeterminateSystems/nix-installer) 推奨）
- Git

## セットアップ

```bash
git clone <this-repo> ~/Github/github.com/y-tsuruoka74/HomeManager
cd ~/Github/github.com/y-tsuruoka74/HomeManager

# 初回のみ（個人用 Mac は .#personal）
nix run nix-darwin -- switch --flake .#work
```

ユーザー名・アーキテクチャが異なる場合は先に `machine.nix` を編集します。
詳しくは [docs/profiles.md](docs/profiles.md) を参照してください。

## 基本操作

構成は `work`（デフォルト）と `personal` の2つです。個人用 Mac では `PROFILE=personal` を付けます。

| コマンド | 内容 |
|---|---|
| `task check` | 整形・静的解析・テスト・両構成のビルド（適用しない） |
| `task darwin` | システム全体を適用（sudo 必要） |
| `task home` | Home Manager のみ適用（sudo 不要） |
| `task nh:darwin` | 差分を確認してから適用 |
| `task update` | `flake.lock` を更新 |

新規ファイルは Nix Flakes に認識させるため、ビルド前に `git add` が必要です。

## ドキュメント

| ファイル | 内容 |
|---|---|
| [docs/structure.md](docs/structure.md) | ディレクトリ構成と、何をどこで管理するか |
| [docs/development.md](docs/development.md) | パッケージ・cask・dotfiles・モジュールの追加と検証 |
| [docs/profiles.md](docs/profiles.md) | work / personal の使い分け、新しいマシンのセットアップ、トラブルシューティング |
| [docs/git-profiles.md](docs/git-profiles.md) | Git ユーザー・署名プロファイルの管理（`git-user`） |
| [docs/tools.md](docs/tools.md) | Codex 更新・lazygit AI コミット・プロセス監視・Rex テーマ・devshell |
