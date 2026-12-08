# 構成（work / personal）とマシンのセットアップ

## 個人用・会社用 Mac の使い分け

共通アプリは `modules/darwin/homebrew.nix`、個人用は `hosts/personal.nix`、
会社用は `hosts/work.nix` で管理します。TradingView は個人用にのみ含まれます。
ユーザー名・ホームディレクトリ・アーキテクチャは、どの構成でも `machine.nix` を参照します。

```bash
# 個人用 Mac: ビルド確認後に適用
task build:darwin PROFILE=personal
task darwin PROFILE=personal

# 会社用 Mac
task build:darwin PROFILE=work
task darwin PROFILE=work
```

Home Manager の共通設定は `home.nix`、会社用は `hosts/home-work.nix`、
個人用は `hosts/home-personal.nix` で管理します。現在は両方とも共通設定のみです。
Darwin への一括適用でも、選んだ構成と同じ Home Manager 設定が使われます。

```bash
# Home Manager のみ確認・適用（会社用がデフォルト）
task build:home
task home

# 個人用
task build:home PROFILE=personal
task home PROFILE=personal
```

`task home`・`task darwin` と各 `build:` タスクは、引数なしでは会社用の `work` を選びます。
既存の `.#y-tsuruoka` は共通設定のみです。
構成名にかかわらず、設定対象のユーザーは `machine.nix` のユーザー名です。
zsh ではリポジトリ直下で `task home `・`task darwin `・各 `build:` タスクの後に Tab を押すと、
`PROFILE=work` と `PROFILE=personal` を補完できます（`task home` で反映後、新しいシェルで有効）。
端末の自動判別はしないため、会社用 Mac では `personal` を指定しないでください。
個人用 Mac では毎回 `PROFILE=personal` を指定してください。共通・会社用構成へ
切り替えると、`cleanup = "uninstall"` により TradingView は削除対象になります。
`task home` は Homebrew アプリを変更しません。

## 新しいマシンのセットアップ

会社Mac以外の新しいマシン（私用Mac等）でこのリポジトリを使う場合の流れ:

0. **事前確認**: ユーザー名・ホームディレクトリ・アーキテクチャは `machine.nix` で定義している。
   ログインユーザー名や CPU が異なる場合は先に `machine.nix` を合わせる。
1. Nix をインストール（[Determinate Nix](https://github.com/DeterminateSystems/nix-installer) 推奨）
2. リポジトリを clone
   ```bash
   git clone <this-repo> ~/Github/github.com/y-tsuruoka74/HomeManager
   ```
3. そのマシン用の Git プロファイルを作成（[git-profiles.md](git-profiles.md) の「プロファイルの作成・確認」参照）
4. 初回の nix-darwin 適用
   ```bash
   nix run nix-darwin -- switch --flake .#personal
   ```
   （会社用 Mac なら `.#work`。Intel Mac の場合は `machine.nix` の `system` を `x86_64-darwin` に変更）
5. そのマシン専用の SSH 鍵を新規発行し、GitHub に別鍵として登録（会社Macの秘密鍵は使い回さない）
   ```bash
   ssh-keygen -t ed25519 -C "<machine-name>"
   ```
6. 動作確認
   ```bash
   git config --list --show-origin | grep user\\.
   ssh -T git@github.com
   ```

2回目以降は `task darwin PROFILE=personal`（会社用は `task darwin`）で反映できる。

## トラブルシューティング

### darwin-rebuild コマンドが見つからない

nix-darwin 未インストールのため、初回は `nix run` を使用:

```bash
nix run nix-darwin -- switch --flake .#work   # 個人用は .#personal
```

### アーキテクチャの確認

`machine.nix` の `system` を確認（Darwinと単体Home Managerの両方に渡されます）:

- Apple Silicon (M1/M2/M3...): `aarch64-darwin`
- Intel Mac: `x86_64-darwin`
