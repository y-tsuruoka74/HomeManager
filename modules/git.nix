{
  config,
  pkgs,
  ...
}:

let
  # プロファイルの選択ルール（上にあるほど優先度が低く、後ろのルールが勝つ）。
  #   フォールバック: personal
  #   ホスト単位   : hostProfiles に書いたホスト上のリモート
  #   owner 単位   : accounts に書いた github.com 等の owner（アカウント名 / Organization 名）
  # リモート URL で判定するため、ディレクトリ配置には依存しない
  # （リモートが無い `git init` 直後はフォールバックの personal になる）。
  # プロファイルの中身（name/email/signingkey）は Nix 管理外の
  # ~/.config/git/identities/<名前>.gitconfig に置く（`git-user add` で作成）。
  # アカウントを足すときは accounts に1行足し、同名のプロファイルを作る。
  hostProfiles = [
    {
      profile = "work";
      host = "github.sakura.codes";
    }
  ];
  accounts = [
    {
      profile = "personal";
      host = "github.com";
      owner = "y-tsuruoka74";
    }
    {
      profile = "personal-crane74";
      host = "github.com";
      owner = "crane74";
    }
  ];
  identitiesDir = "${config.xdg.configHome}/git/identities";
  profileFile = profile: "${identitiesDir}/${profile}.gitconfig";
  # hasconfig の URL パターンでは `*` が `/` をまたげず、`**` は `/**` の形でのみ
  # 再帰になる。scp 形式（git@host:owner/repo）は `:` の後ろを `*/**` に分けて書く。
  urlRule = profile: pattern: {
    condition = "hasconfig:remote.*.url:${pattern}";
    path = profileFile profile;
  };
  hostRules =
    { profile, host }:
    map (urlRule profile) [
      "*${host}:*/**"
      "https://${host}/**"
      "ssh://*${host}/**"
    ];
  ownerRules =
    {
      profile,
      host,
      owner,
    }:
    map (urlRule profile) [
      "git@${host}:${owner}/**"
      "https://${host}/${owner}/**"
      "ssh://git@${host}/${owner}/**"
    ];
in
{
  home.packages = [
    pkgs.ghq
    pkgs.lazygit
    pkgs.gh-dash # PR/Issue をターミナルでダッシュボード表示（設定は下の home.file）
  ];
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      core.editor = "nvim";
      ghq.root = "~/Github";
      push.autoSetupRemote = true;
      pull.rebase = false;
      merge.conflictstyle = "zdiff3";
      url."git@github.com:".insteadOf = "https://github.com/";

      # 1Password の SSH キーでコミット署名する
      # user.signingkey はアカウントごとに異なるため identity ファイル側で指定する
      gpg.format = "ssh";
      gpg.ssh.program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      commit.gpgsign = true;

      # 全リポジトリ共通の pre-commit: ステージ済みの変更に秘密情報が無いか確認する。
      # git の config-based hooks（hook.<名前>.*。git 2.56 で動作確認）を使う。
      # core.hooksPath を書き換えないので、各リポジトリのフック（.git/hooks、husky、
      # lefthook 等）も従来どおり実行される（こちらが先、リポジトリ側が後）。
      # 問題なしなら何も表示せず、検出時は場所とルールを値を伏せて表示する。
      # リポジトリ単位で止めるには `git config hook.betterleaks.enabled false`、
      # 一度だけなら `git commit --no-verify`。詳細は docs/tools.md。
      hook.betterleaks = {
        event = "pre-commit";
        command = "${pkgs.betterleaks}/bin/betterleaks git --staged --no-banner --redact --log-level warn --verbose";
      };
    };
    includes =
      # フォールバック（常に読み込む。条件付きのルールが後から上書きする）
      [ { path = profileFile "personal"; } ]
      ++ builtins.concatMap hostRules hostProfiles
      ++ builtins.concatMap ownerRules accounts;
  };

  # gh CLI の一般設定（~/.config/gh/config.yml）のみ管理する。
  # 認証トークン（~/.config/gh/hosts.yml）は `hosts` オプションを使わないことで
  # Nix管理外のまま残し、`gh auth login` で個別に設定する運用を維持する。
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "https";
      aliases = {
        co = "pr checkout";
      };
    };
  };

  home.file = {
    "Library/Application Support/lazygit/config.yml" = {
      source = ./../dotfiles/lazygit/config.yml;
      force = true;
    };
    "Library/Application Support/lazygit/gen-commit-msg.sh" = {
      source = ./../dotfiles/lazygit/gen-commit-msg.sh;
      force = true;
    };
    "Library/Application Support/lazygit/prune-merged-branches.sh" = {
      source = ./../dotfiles/lazygit/prune-merged-branches.sh;
      force = true;
    };
    ".config/gh-dash/config.yml" = {
      source = ./../dotfiles/gh-dash/config.yml;
      force = true;
    };
  };
}
