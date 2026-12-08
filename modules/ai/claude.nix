{
  pkgs,
  config,
  inputs,
  ...
}:

let
  # ソースは flake.nix の inputs で固定している（`nix flake update <名前>` で更新）
  superpowersSrc = inputs.superpowers;
  claudePluginsOfficialSrc = inputs.claude-plugins-official; # Claude Code 公式プラグインマーケットプレイス
  knowledgeWorkPluginsSrc = inputs.knowledge-work-plugins; # engineering プラグイン等のマーケットプレイス

  claudeDir = "${config.home.homeDirectory}/.claude";

  # graphify スキル（コード/ドキュメント/画像/動画をナレッジグラフ化。Claude Code用。
  # python バージョン非依存にするため glob で取得）
  graphifySkillClaude = pkgs.runCommand "graphify-skill-claude.md" { } ''
    cp ${pkgs.graphify}/lib/*/site-packages/graphify/skill.md $out
  '';

  # archify スキル（コードベースを解析してアーキテクチャ/ワークフロー/シーケンス図等を生成。
  # ランタイム依存のない Node.js 製レンダラーのため npm install 不要）
  archifySrc = inputs.archify;

  # show-me スキル（HumanLayer製。説明を疑似コード/コールツリー/Mermaid等の軽量な図で返す）
  humanlayerSkillsSrc = inputs.humanlayer-skills;
in
{
  home.packages = [ pkgs.claude-code ];
  home.file = {
    # superpowers Claude Code プラグイン
    ".claude/plugins/superpowers" = {
      source = superpowersSrc;
      recursive = true;
      force = true;
    };

    # superpowers スキル
    ".claude/skills" = {
      source = "${superpowersSrc}/skills";
      recursive = true;
      force = true;
    };

    # graphify スキル
    ".claude/skills/graphify/SKILL.md" = {
      source = graphifySkillClaude;
      force = true;
    };

    # archify スキル
    ".claude/skills/archify" = {
      source = "${archifySrc}/archify";
      recursive = true;
      force = true;
    };

    # show-me スキル
    ".claude/skills/show-me" = {
      source = "${humanlayerSkillsSrc}/plugins/show-me/skills/show-me";
      recursive = true;
      force = true;
    };

    # Claude Code 公式プラグインマーケットプレイス
    ".claude/plugins/marketplaces/claude-plugins-official" = {
      source = claudePluginsOfficialSrc;
      recursive = true;
      force = true;
    };

    # knowledge-work-plugins マーケットプレイス
    ".claude/plugins/marketplaces/knowledge-work-plugins" = {
      source = knowledgeWorkPluginsSrc;
      recursive = true;
      force = true;
    };

    # マーケットプレイス登録情報（`claude plugin marketplace add` 相当）
    ".claude/plugins/known_marketplaces.json" = {
      text = builtins.toJSON {
        claude-plugins-official = {
          source = {
            source = "github";
            repo = "anthropics/claude-plugins-official";
          };
          installLocation = "${claudeDir}/plugins/marketplaces/claude-plugins-official";
          lastUpdated = "2026-07-23T00:00:00.000Z";
        };
        knowledge-work-plugins = {
          source = {
            source = "github";
            repo = "anthropics/knowledge-work-plugins";
          };
          installLocation = "${claudeDir}/plugins/marketplaces/knowledge-work-plugins";
          lastUpdated = "2026-07-23T00:00:00.000Z";
        };
      };
      force = true;
    };

    # Claude Code 設定
    ".claude/settings.json" = {
      source = ./../../dotfiles/claude/settings.json;
      force = true;
    };
    ".claude/statusline.py" = {
      source = ./../../dotfiles/claude/statusline.py;
      force = true;
    };
    ".claude/hooks/gh-api-guard.py" = {
      source = ./../../dotfiles/claude/hooks/gh-api-guard.py;
      force = true;
    };
    # herdr連携: セッション開始をherdrに通知するフック（`herdr integration install claude` 相当）
    ".claude/hooks/herdr-agent-state.sh" = {
      source = ./../../dotfiles/claude/hooks/herdr-agent-state.sh;
      force = true;
    };
    # Herdr表示用: 最新プロンプトをpaneタイトルとして1時間表示する。
    # 状態（working/blocked/idle）は変更せず、公式連携の画面検出と競合させない。
    ".claude/hooks/herdr-pane-title.py" = {
      source = ./../../dotfiles/claude/hooks/herdr-pane-title.py;
      force = true;
    };
  };
}
