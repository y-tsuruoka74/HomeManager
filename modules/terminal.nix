{ pkgs, ... }:

{
  home.packages = [
    pkgs.zellij
    pkgs.herdr
  ];
  home.file = {
    ".config/wezterm/wezterm.lua" = {
      source = ./../dotfiles/wezterm/wezterm.lua;
      force = true;
    };
    ".config/zellij/config.kdl" = {
      source = ./../dotfiles/zellij/config.kdl;
      force = true;
    };
    ".config/herdr/config.toml" = {
      source = ./../dotfiles/herdr/config.toml;
      force = true;
    };
    # Rex: tmux/herdr/WezTerm から移行したキーバインド（Rex 本体は homebrew cask rex-app）
    ".config/rex/init.lua" = {
      source = ./../dotfiles/rex/init.lua;
      force = true;
    };
  };

  programs.tmux = {
    enable = true;
    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-capture-pane-contents 'on'
        '';
      }
      {
        plugin = continuum;
        # 自動保存は launchd エージェントが担当。ここでは起動時の自動復元のみ有効化
        extraConfig = ''
          set -g @continuum-restore 'on'
        '';
      }
    ];
    extraConfig = builtins.readFile ./../dotfiles/tmux/tmux.conf;
  };
}
