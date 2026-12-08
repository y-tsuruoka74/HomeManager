# リポジトリ構成と管理範囲

## 構成

```
.
├── flake.nix            # Nix Flake 設定（nix-darwin + home-manager）
├── machine.nix          # ユーザー名・ホーム・アーキテクチャの共通定義
├── home.nix             # Home Manager メイン設定（共通）
├── hosts/               # 構成ごとの差分（work / personal）
│   ├── work.nix         # 会社用 Mac の nix-darwin 設定
│   ├── personal.nix     # 個人用 Mac の nix-darwin 設定（TradingView 等）
│   ├── home-work.nix    # 会社用の Home Manager 設定
│   └── home-personal.nix # 個人用の Home Manager 設定
├── modules/             # モジュール
│   ├── darwin/          # nix-darwin 設定
│   │   ├── default.nix  # 以下3ファイルをまとめて import
│   │   ├── system.nix   # macOS システム設定・ユーザー
│   │   ├── homebrew.nix # Homebrew formulae / casks
│   │   └── services.nix # launchd（プロセス監視など）
│   ├── packages.nix     # 設定を持たない汎用CLI
│   ├── zsh.nix          # zsh・starship・zoxide・fzf・direnv 設定
│   ├── nushell.nix      # Nushell（お試し用サブシェル）
│   ├── git.nix          # Git・lazygit・gh-dash 設定
│   ├── nh.nix           # nh（リビルド用ラッパー）
│   ├── nix-index.nix    # nix-index・comma
│   ├── editor.nix       # Neovim 設定（programs + dotfiles）
│   ├── terminal.nix     # ターミナル dotfiles（tmux, zellij, wezterm, herdr, rex）
│   ├── ai/              # AI ツール別設定（claude/codex/copilot/opencode/pi）
│   │   ├── default.nix  # 5ファイルをまとめて import
│   │   ├── claude.nix
│   │   ├── codex.nix
│   │   ├── copilot.nix
│   │   ├── opencode.nix
│   │   └── pi.nix
│   └── apps.nix         # その他アプリ dotfiles（hammerspoon, gwq）
├── dotfiles/            # 生の dotfiles
│   ├── zsh/
│   │   ├── extra.zsh    # 追加の zsh 設定
│   │   └── prompt.zsh   # プロンプト設定
│   ├── nvim/
│   │   ├── init.lua     # Neovim メイン設定
│   │   └── lua/         # Lua モジュール
│   ├── wezterm/
│   │   └── wezterm.lua  # wezterm 設定
│   ├── tmux/
│   │   └── tmux.conf    # tmux 設定
│   ├── zellij/
│   │   └── config.kdl   # zellij 設定
│   ├── herdr/
│   │   └── config.toml  # herdr（ターミナル常駐AIエージェントマルチプレクサ）設定
│   ├── rex/
│   │   ├── init.lua     # Rex キーバインド設定
│   │   └── themes/wezterm # WezTerm 配色の Rex テーマ（手動インポート用、tools.md 参照）
│   ├── hammerspoon/
│   │   └── init.lua     # Hammerspoon macOS 自動化
│   ├── lazygit/
│   │   ├── config.yml                 # lazygit 設定
│   │   ├── gen-commit-msg.sh          # コミットメッセージ自動生成スクリプト
│   │   └── prune-merged-branches.sh   # マージ済みブランチ削除スクリプト
│   ├── gh-dash/
│   │   └── config.yml   # gh-dash 設定
│   ├── gwq/
│   │   └── config.toml  # gwq リポジトリ管理設定
│   ├── claude/
│   │   ├── settings.json  # Claude Code 設定
│   │   ├── statusline.py  # Claude Code ステータスライン
│   │   └── hooks/         # Claude Code フック
│   ├── codex/
│   │   ├── hooks.json             # Codex CLI フック設定
│   │   └── herdr-agent-state.sh   # herdr連携スクリプト
│   └── nix/
│       └── devshell.nix # プロジェクトにコピーして使う devshell の雛形（このflakeからは参照しない）
├── scripts/             # 監視処理・設定マージ
├── tests/               # 判断ロジックの回帰テスト
├── Taskfile.yml         # 整形・検証・適用タスク
├── docs/                # 詳細ドキュメント
└── README.md            # 概要と基本操作
```

## 管理範囲

| 対象 | 管理方法 |
|---|---|
| 汎用CLI（ripgrep 等） | Home Manager（`packages.nix`） |
| 設定を持つCLI（lazygit 等） | Home Manager（対応する機能モジュール） |
| シェル・Git・Neovim 設定 | Home Manager（各モジュール） |
| Hammerspoon・gwq 等の dotfiles | Home Manager（`apps.nix`） |
| tmux・zellij・wezterm・herdr dotfiles | Home Manager（`terminal.nix`） |
| Claude/Codex/Copilot/OpenCode/Pi dotfiles | Home Manager（`ai/`） |
| Homebrew formulae / casks | nix-darwin（`darwin/homebrew.nix`） |
| macOS システム設定 | nix-darwin（`darwin/system.nix`） |
| 定期実行・プロセス監視 | nix-darwin（`darwin/services.nix`）と `scripts/process_watchdog.py` |

設定とパッケージ・専用ラッパーは同じ機能モジュールに置きます。
静的dotfilesは `home.file`、アプリが更新するファイルは管理対象部分だけを更新する処理を使います。
Copilotは所有するHerdrコマンドだけを差し替え、他のイベント・同じイベントの別フックを保持します。
OpenCodeは宣言した設定全体を生成するため、変更は `modules/ai/opencode.nix` に記述します。
APIキーは従来どおりGit管理外の `secrets.json` に置きます。

プロセス監視の判定条件は [tools.md](tools.md) を参照。
