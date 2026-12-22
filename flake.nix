{
  description = "Joshua 的最小 Mac 配置";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    nix-darwin = {
      url = "git+https://github.com/nix-darwin/nix-darwin?ref=nix-darwin-26.11&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "git+https://github.com/nix-community/home-manager?ref=release-26.11&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nix-darwin, home-manager, ... }:
    let
      # 用户名取自当前登录的人，所以同一份配置能用在任何 Mac 上。
      # 读环境变量需要 --impure，`mac` 命令和 bootstrap.sh 都已带上。
      sudoUser = builtins.getEnv "SUDO_USER";
      username = if sudoUser != "" then sudoUser else builtins.getEnv "USER";
    in
    {
      darwinConfigurations.mac =
        assert username != "" && username != "root" || throw "读不到用户名：请加上 --impure，并用普通用户运行";
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit username; };
          modules = [
            ./system.nix
            ./macos.nix
            ./apps.nix
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "before-mac-config";
                users.${username} = import ./home.nix;
              };
            }
          ];
        };

      # 首次安装时使用，版本和 flake.lock 一致
      packages.aarch64-darwin.darwin-rebuild = nix-darwin.packages.aarch64-darwin.darwin-rebuild;
    };
}
