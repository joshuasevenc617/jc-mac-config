# System level: Nix, fonts, sudo
{ pkgs, username, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Remove old versions once a week
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };

  fonts.packages = [
    pkgs.maple-mono.NF-CN
    pkgs.nerd-fonts.jetbrains-mono
  ];

  # Touch ID for sudo, also inside tmux
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # home.nix handles zsh completion and the prompt
  programs.zsh = {
    enable = true;
    enableCompletion = false;
    promptInit = "";
  };

  # Version at first install, do not change
  system.stateVersion = 6;
}
