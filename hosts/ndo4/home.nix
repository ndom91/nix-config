{ fira-sans-nerd-font, rose-pine-cursor, lib, inputs, config, pkgs, unstablePkgs, stateVersion, ... }:
{
  imports = with rose-pine-cursor inputs pkgs unstablePkgs; [
    inputs.catppuccin.homeModules.catppuccin
    # inputs.nixcord.homeManagerModules.nixcord
    inputs.nix-colors.homeManagerModules.default
    ../../modules/home-manager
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

  # systemd.user.sessionVariables = config.home.sessionVariables;
  systemd.user.startServices = "sd-switch";

  # Themes - https://github.com/tinted-theming/base16-schemes
  colorScheme = inputs.nix-colors.colorSchemes.rose-pine;

  # ndo4 overrides
  wayland.windowManager.hyprland.extraConfig = ''
    hl.monitor({ output = "DP-1", mode = "3440x1440", position = "1080x480", scale = 1 })
    hl.monitor({ output = "DP-2", mode = "1920x1080", position = "0x0", scale = 1, transform = 3 })

    hl.workspace_rule({ workspace = "1", monitor = "DP-2", default = true })
    hl.workspace_rule({ workspace = "2", monitor = "DP-1", default = true })
    hl.workspace_rule({ workspace = "3", monitor = "DP-1" })
  '';

  # services = {
  #   gnome-keyring = {
  #     enable = true;
  #     components = [ "pkcs11" "secrets" "ssh" ];
  #   };
  # };

  programs.home-manager.enable = true;
}
