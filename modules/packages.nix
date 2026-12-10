{
  pkgs,
  inputs,
  ...
}:

{
  home.packages = with pkgs; [
    # プログラム言語
    go # nixpkgs の既定バージョン（EOL で消える go_1_XX 固定を避ける）

    # 基本的なツール
    jq
    bat
    curl
    wget
    tree

    # 環境管理
    inputs.home-manager.packages.${pkgs.stdenv.hostPlatform.system}.default # `task home` 用のCLI

    # AI ツール
    ollama # ローカル LLM ランナー
    graphify # コード/ドキュメントをナレッジグラフ化する AI コーディングスキル
    llmfit # 手元のRAM/CPU/GPUに合うローカルLLMモデルを判定するTUI/CLI
    hunk # AIエージェントが生成した変更をレビューするターミナル差分ビューアー

    # 開発ツール
    ripgrep # 高速ファイル検索
    fd # find の代替
    eza # ls の代替
    bottom # htop の代替（グラフ表示付き TUI）
    dust # du の代替（ディスク使用量をツリー表示）
    nodejs
    yarn
    pnpm
    python314
    rustc
    cargo
    clippy # cargo clippy
    rust-analyzer # Rust language server（nvim rustaceanvim用）
    rustfmt # Rust formatter（cargo fmt）
    ruff # Python linter/formatter
    uv
    pipx # Python アプリケーションのインストール
    nil # Nix language server
    nixfmt # Nix formatter
    statix # Nix linter
    deadnix # 未使用の Nix 束縛を検出
    nix-tree # クロージャの依存ツリーとサイズを閲覧する TUI
    markdownlint-cli2 # Markdown linter/formatter
    marp-cli # Markdown からスライド生成
    ansible # 構成管理ツール
    betterleaks # Git 履歴・ファイルの秘密情報スキャナー（gitleaks の後継、互換あり）

    # Kubernetes / インフラツール
    kubernetes-helm # helm
    kind # Kubernetes in Docker
    kubectl
    opentofu # Terraform 互換の OSS フォーク（`tofu`）。terraform は unfree でキャッシュが無いため不採用

    # データベース
    mariadb-connector-c # MySQL/MariaDB クライアントライブラリ
    mysql84 # MySQL 8.4 クライアント

    # Lua
    luarocks # Lua パッケージマネージャ

    # Git 関連
    # ghq・lazygit・gh-dash は modules/git.nix、gh は programs.gh、gwq は modules/apps.nix が導入する
    gh-poi # GitHub CLI拡張: マージ済み/削除済みのローカルブランチを安全に一括削除
    gh-notify # GitHub CLI拡張: GitHub通知をターミナルで確認
    gh-stack # GitHub CLI拡張: スタックPR（パブリックプレビュー）のローカル再ベース・作成を自動化
    lazydocker # Docker ターミナル UI

    # その他 CLI ツール
    peco # 対話的フィルタリングツール
    tree-sitter # パーサージェネレーター
    go-task # タスクランナー (task)
    pkgconf # パッケージ設定ツール
    tectonic # Modern LaTeX

    # システムユーティリティ
    coreutils
    findutils
    gnugrep
    gnutar

    # HTTP ツール
    xh # HTTP クライアント
    hey # HTTP ベンチマークツール
    bruno-cli # Bruno（API クライアント）の CLI。`bru run` でコレクションを実行

    # その他
    crush # Glamourous AI coding agent
    usacloud # さくらクラウド CLI
    _1password-cli # 1Password CLI

    # 注: 以下のパッケージは Homebrew で管理:
    #   - fluent-bit - nixpkgs の aarch64-darwin ビルドが壊れているため
  ];
}
