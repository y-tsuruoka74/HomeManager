{ config, ... }:

{
  home.sessionVariables.LANG = "ja_JP.UTF-8";
  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];

  programs.zsh = {
    shellAliases = {
      ll = "eza -la";
      ls = "eza";
      la = "eza -a";
      lt = "eza --tree";
      cat = "bat";
      grep = "rg";
      find = "fd";
      du = "dust";
      top = "btm";
      htop = "btm";
    };
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;
    initContent = ''
      # starship のシェル表示用（nu から起動した場合に引き継いだ nu 側の変数は消す）
      export STARSHIP_IN_ZSH=1
      unset STARSHIP_IN_NU

      # 補完キャッシュが古い場合は再生成
      if [[ -f ~/.zcompdump && ~/.zcompdump -ot ${config.home.profileDirectory} ]]; then
        rm -f ~/.zcompdump
        compinit
      fi

      # slide リポジトリの task 変数補完（DECK= / STYLE= / WITH=）。
      # extra.zsh の _task_home_manager から呼ぶため、extra.zsh より前に読み込む。
      # リポジトリが無いマシンでは読み込まない。
      if [[ -f ~/Github/github.sakura.codes/y-tsuruoka/slide/scripts/task-completion.zsh ]]; then
        source ~/Github/github.sakura.codes/y-tsuruoka/slide/scripts/task-completion.zsh
      fi

      # dotfiles/zsh の設定を読み込み
      source ${./../dotfiles/zsh/prompt.zsh}
      source ${./../dotfiles/zsh/extra.zsh}
    '';
  };

  # zoxide（インストール + shell 統合）
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  # fzf（インストール + shell 統合）
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # direnv（インストール + shell 統合 + nix-direnv）
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  # Starship プロンプトの設定
  # パワーライン風に区間を背景色でつなぐ配色。
  # シェル表示は starship 標準の [shell] モジュールがシェルごとに色を変えられないため、
  # 各シェルが自分用の環境変数（STARSHIP_IN_ZSH / STARSHIP_IN_NU）を立て、
  # env_var モジュールで片方だけ表示する。custom モジュールの when と違い
  # プロンプトごとにプロセスを起動しないので、負荷が高いときもタイムアウトしない。
  # 変数の設定は zsh が下の initContent、nu が modules/nushell.nix。
  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      command_timeout = 1000;
      palette = "mine";
      format = "\${env_var.STARSHIP_IN_ZSH}\${env_var.STARSHIP_IN_NU}$directory$git_branch\${custom.git_user}$git_commit$git_state$git_status$nix_shell$cmd_duration$jobs$line_break$character";

      palettes.mine = {
        color_zsh = "#89b4fa";
        color_nu = "#a6e3a1";
        color_dir = "#45475a";
        color_git = "#fab387";
        color_dark = "#11111b";
        color_light = "#cdd6f4";
      };

      env_var.STARSHIP_IN_ZSH = {
        format = "[](fg:color_zsh)[  zsh ](bg:color_zsh fg:color_dark)[](fg:color_zsh bg:color_dir)";
      };
      env_var.STARSHIP_IN_NU = {
        format = "[](fg:color_nu)[ 󰆍 nu ](bg:color_nu fg:color_dark)[](fg:color_nu bg:color_dir)";
      };

      directory = {
        style = "bg:color_dir fg:color_light";
        format = "[ $path ]($style)";
        truncate_to_repo = false;
      };

      character = {
        success_symbol = "[>](bold green)";
        error_symbol = "[×](bold red)";
      };

      git_branch = {
        symbol = "";
        style = "bg:color_git fg:color_dark";
        format = "[](fg:color_dir bg:color_git)[ $symbol $branch ]($style)";
      };
      git_status = {
        style = "bg:color_git fg:color_dark";
        format = "[$all_status$ahead_behind ]($style)[](fg:color_git)";
      };
      custom.git_user = {
        command = "git config github.login";
        require_repo = true;
        style = "bg:color_git fg:color_dark";
        format = "[$output]($style)";
      };

      nix_shell = {
        format = "[$symbol]($style) ";
        symbol = "";
      };
      cmd_duration = {
        min_time = 1000;
        format = "took [$duration]($style) ";
      };
    };
  };
}
