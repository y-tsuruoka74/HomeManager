# Agents Documentation

このリポジトリで作業するエージェントのためのドキュメント。

## プロジェクト概要

nix-darwin + Home Manager で macOS 環境全体を宣言的に管理するリポジトリ。
CLI パッケージ、dotfiles、Homebrew、macOS システム設定をすべて一元管理する。

## 重要コマンド

適用・検証は `Taskfile.yml` のタスクを使う。構成名は `work`（デフォルト）と `personal`。
適用系（`task darwin` / `task home` / `task nh:*` / switch）はエージェントから実行せず、ユーザーに案内する。

```bash
task check                     # 整形・静的解析・回帰テスト・両構成のビルド（適用しない）
task lint                      # 整形チェック・statix・deadnix・zsh 構文
task build:darwin PROFILE=work # 単一構成のビルド（適用しない）
task update                    # flake.lock の更新
task darwin PROFILE=work       # 適用（sudo 必要。ユーザーが実行）
task home PROFILE=work         # Home Manager のみ適用（ユーザーが実行）
```

### トラブルシューティング

```bash
# Home Manager ログを確認
cat ~/.local/state/home-manager/home-manager.log
```

## プロジェクト構造

ディレクトリ構成の詳細は docs/structure.md を正とする（二重管理しない）。要点:

- `flake.nix`: `darwinConfigurations` / `homeConfigurations` に `work` / `personal`（と共通のみの `y-tsuruoka`）を定義
- `machine.nix`: ユーザー名・ホーム・アーキテクチャ
- `home.nix`: Home Manager の共通設定と imports
- `hosts/`: 構成ごとの差分（`work.nix` / `personal.nix` は nix-darwin、`home-*.nix` は Home Manager）
- `modules/`: 機能別モジュール。`modules/darwin/` は nix-darwin、それ以外は Home Manager
- `dotfiles/`: 生の設定ファイル（`modules/` から参照）
- `scripts/` + `tests/`: launchd の監視処理・設定マージと、その回帰テスト

## コード規約

### Nix 設定のスタイル

- インデントは 2 スペース
- `{ config, pkgs, ... }:` パターンを使用
- 設定項目はカテゴリごとにグループ化してコメントを挿入

### モジュール構成

- **home.nix**: 基本設定と imports のみ
- **modules/darwin/default.nix**: darwin/ 配下のシステム・Homebrew・サービス設定を読み込む
- **machine.nix**: ユーザー名・ホーム・アーキテクチャの共通定義
- **scripts/**: nix-darwin/Home Manager から呼ばれる処理（監視・設定マージ）。判断処理は tests/ で検証
- ツール本体から呼ばれるフックやスクリプト（Claude のフック、lazygit のスクリプト等）は `dotfiles/<tool>/` に置く
- 設定を持つパッケージは対応モジュールに置き、packages.nix は汎用CLIのみ
- 検証は `task check`（整形・静的解析・回帰テスト・両構成のビルド）
- **modules/**: 設定を機能別に分割
- **dotfiles/**: Home Manager モジュール化が難しい設定や複雑な設定ファイル

## Nix Flakes の注意点

### Git 追跡必須

Nix Flakes は Git で追跡されていないファイルを認識しません。新しいファイルを作成したら必ず先に追加:

```bash
git add <新しいファイル>
```

### アーキテクチャ設定

`machine.nix` の `system` を環境に合わせる:

- Apple Silicon (M1/M2/M3...): `aarch64-darwin`
- Intel Mac: `x86_64-darwin`

## Dotfiles 管理のパターン

### 方法 A: Home Manager プログラムモジュール（推奨）

```nix
# modules/git.nix
programs.git = {
  enable = true;
  userName = "Your Name";
};
```

### 方法 B: 外部ファイルを参照

```nix
# modules/editor.nix
home.file.".config/nvim" = {
  source = ./../dotfiles/nvim;
  recursive = true;
  force = true;
};
```

**注意**: `modules/` から `dotfiles/` を参照する場合、相対パス `./../dotfiles/` を使用。

### 方法 C: 直接テキストを挿入

```nix
home.file.".config/app/config".text = ''
  key = value
'';
```

**推奨順位**:
1. Home Manager モジュールが存在 → `programs.*` を使用
2. シンプルな設定 → `home.file."..."` で直接記述
3. 複雑な設定や既存ファイル → `home.file."..."` で外部ファイルを参照

## モジュールの追加手順

1. 必要に応じて `modules/<app>.nix` を作成
2. 必要に応じて `dotfiles/<app>/` に設定ファイルを配置
3. `home.nix` の `imports` に追加:

```nix
imports = [
  ./modules/packages.nix
  ./modules/<app>.nix  # 追加
];
```

4. Git に追加:

```bash
git add modules/<app>.nix dotfiles/<app>/
```

5. `task check` で検証し、適用はユーザーが `task darwin` / `task home` で行う

## 変更の適用手順

1. `modules/`, `dotfiles/`, `home.nix`, `flake.nix` のいずれかを変更
2. 新規ファイルは Git に追加: `git add <file>`
3. `task check` で検証（適用はユーザーが `task darwin` / `task home` で行う）
4. 動作を確認してコミット

## 一般的なエラーと解決策

### "Path is not tracked by Git"

新しいファイルを `git add` する前にビルド・適用した場合。先に追加が必要。

### 設定が反映されない

- `machine.nix` のユーザー名・アーキテクチャが実機と一致しているか確認
- 適用した構成名（`work` / `personal`）が意図どおりか確認
- `home.nix` の `imports` にモジュールが追加されているか確認
- ログ確認: `cat ~/.local/state/home-manager/home-manager.log`

## ドキュメントの置き場所

- README.md は概要・セットアップ・基本操作・ドキュメント一覧だけを簡潔に書く
- 運用手順・設計メモ・ツール固有の説明は `docs/` 配下の該当ファイルに書き、新しい話題なら README の「ドキュメント」表に1行追加する

## 関連リソース

- [nix-darwin](https://github.com/lnl7/nix-darwin)
- [Home Manager Manual](https://nix-community.github.io/home-manager/)
- [Home Manager Options](https://nix-community.github.io/home-manager/options.html)
- [Nix Flakes Wiki](https://nixos.wiki/wiki/Flakes)
