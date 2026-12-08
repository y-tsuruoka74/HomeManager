{
  description = "nix-darwin + Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Claude Code のプラグイン・スキル（modules/ai/claude.nix で配置）。
    # `nix flake update <名前>` で個別に更新できる。
    superpowers = {
      url = "github:obra/superpowers/v5.0.6"; # リリースタグで固定。更新時はタグを書き換える
      flake = false;
    };
    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    knowledge-work-plugins = {
      url = "github:anthropics/knowledge-work-plugins";
      flake = false;
    };
    archify = {
      url = "github:tt-a1i/archify";
      flake = false;
    };
    humanlayer-skills = {
      url = "github:humanlayer/skills";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      machine = import ./machine.nix;
      inherit (machine) system;
      mkDarwin =
        extraModules: extraHomeModules:
        nix-darwin.lib.darwinSystem {
          inherit system;
          specialArgs = { inherit self inputs machine; };
          modules = [
            ./modules/darwin
            home-manager.darwinModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users.${machine.username}.imports = [ ./home.nix ] ++ extraHomeModules;
              home-manager.extraSpecialArgs = { inherit self inputs machine; };
            }
          ]
          ++ extraModules;
        };
      mkHome =
        extraModules:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit self inputs machine; };
          modules = [ ./home.nix ] ++ extraModules;
        };
      workHomeModules = [ ./hosts/home-work.nix ];
      personalHomeModules = [ ./hosts/home-personal.nix ];
    in
    {
      darwinConfigurations = {
        # 既存の適用先は共通設定のみ。個人用アプリは明示的に選択する。
        ${machine.username} = mkDarwin [ ] [ ];
        work = mkDarwin [ ./hosts/work.nix ] workHomeModules;
        personal = mkDarwin [ ./hosts/personal.nix ] personalHomeModules;
      };

      # home.nix 配下（packages.nix, ai/ 等）のみを sudo なしで適用するための単体構成。
      # Homebrew/launchd watchdog/システム設定など modules/darwin/ 側の変更は
      # 引き続き `sudo darwin-rebuild switch` が必要。
      homeConfigurations = {
        ${machine.username} = mkHome [ ];
        work = mkHome workHomeModules;
        personal = mkHome personalHomeModules;
      };
    };
}
