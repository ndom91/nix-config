# Shared by the home.nix of every host
{ fira-sans-nerd-font, inputs, stateVersion, pkgs, ... }:
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    inputs.nix-colors.homeManagerModules.default
    ./default.nix
  ];

  home = {
    username = "ndo";
    homeDirectory = "/home/ndo";
    stateVersion = stateVersion;
    packages = [
      inputs.home-manager.packages.${pkgs.stdenv.hostPlatform.system}.home-manager # home-manager binary
      fira-sans-nerd-font
    ];
  };

  systemd.user.startServices = "sd-switch";

  # Themes - https://github.com/tinted-theming/base16-schemes
  colorScheme = inputs.nix-colors.colorSchemes.rose-pine;

  programs.home-manager.enable = true;
}
