{ fira-sans-nerd-font, rose-pine-cursor, lib, inputs, config, pkgs, stateVersion, unstablePkgs, ... }:
{
  imports = with rose-pine-cursor inputs pkgs unstablePkgs; [
    inputs.catppuccin.homeModules.catppuccin
    inputs.nix-colors.homeManagerModules.default
    ../../modules/home-manager
  ];

  home = {
    username = "ndo";
    homeDirectory = "/home/ndo";
    stateVersion = stateVersion;
    packages = [
      inputs.home-manager.packages.x86_64-linux.home-manager # home-manager binary
      fira-sans-nerd-font
    ];
  };

  # systemd.user.sessionVariables = config.home.sessionVariables;
  systemd.user.startServices = "sd-switch";

  # Themes - https://github.com/tinted-theming/base16-schemes
  colorScheme = inputs.nix-colors.colorSchemes.rose-pine;

  # ndo2 overrides
  wayland.windowManager.hyprland.extraConfig = ''
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto-left", scale = 1.6 })
    hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1 })
    hl.env("GDK_SCALE", "1.6")

    hl.config({
      input = { touchpad = { clickfinger_behavior = true } },
      gestures = {
        workspace_swipe_distance = 200,
        workspace_swipe_create_new = false,
      },
    })
    hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

    -- Turn the internal display off while the lid is closed
    hl.bind("switch:on:Lid Switch", function()
      hl.monitor({ output = "eDP-1", disabled = true })
    end, { locked = true })
    hl.bind("switch:off:Lid Switch", function()
      hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.6 })
    end, { locked = true })
  '';

  services = {
    network-manager-applet.enable = true;
  };

  programs.home-manager.enable = true;
}
