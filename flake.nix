{
  description = "Minimal, reusable Mac setup";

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
      # The username is whoever is logged in, so the same config works on any Mac.
      # Reading the environment needs --impure; the `mac` command and bootstrap.sh both pass it.
      sudoUser = builtins.getEnv "SUDO_USER";
      username = if sudoUser != "" then sudoUser else builtins.getEnv "USER";
    in
    {
      darwinConfigurations.mac =
        assert username != "" && username != "root" || throw "Could not read the username: pass --impure and run as a normal user";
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

      # Used for the first install, at the version pinned in flake.lock
      packages.aarch64-darwin.darwin-rebuild = nix-darwin.packages.aarch64-darwin.darwin-rebuild;
    };
}
