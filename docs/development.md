# 設定の変更・追加

## 変更の検証

新規ファイルを `git add` してから、`task check` で整形・静的解析・回帰テスト・両構成のビルドを実行します。
検証は設定を適用しません。個別には `task fmt`、`task lint`、`task test`、
`task build:home`、`task build:darwin` を使えます。
必要なツールは既存構成に含む `go-task`、`nixfmt`、`statix`、`deadnix`、`betterleaks`、`python3`、`jq`、`zsh` です。
statixの `repeated_keys` は、用途ごとにドット区切りのオプションを記述する規約に合わせて無効にしています。

## モジュールの拡張

### CLI パッケージの追加

`modules/packages.nix` の `home.packages` に追加:

```nix
home.packages = with pkgs; [
  newtool
];
```

### Homebrew cask の追加

`modules/darwin/homebrew.nix` の `homebrew.casks` に追加:

```nix
homebrew.casks = [
  "new-app"
];
```

### dotfiles の追加

`dotfiles/` に設定ファイルを配置し、該当カテゴリのモジュール（`terminal.nix`, `ai/<tool>.nix`, `apps.nix` 等）から参照:

```nix
home.file.".config/<app>/config.yml".source = ./../dotfiles/app/config.yml;
```

### アプリ別モジュールの追加

1. `modules/<app>.nix` を作成
2. `home.nix` の `imports` に追加

```nix
imports = [
  ./modules/packages.nix
  ./modules/<app>.nix  # 追加
];
```

## 参考リンク

- [nix-darwin](https://github.com/lnl7/nix-darwin)
- [Home Manager Manual](https://nix-community.github.io/home-manager/)
- [Nix Flakes](https://nixos.wiki/wiki/Flakes)
