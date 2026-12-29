{ fira-sans-nerd-font, rose-pine-cursor, lib, inputs, stateVersion, config, pkgs, unstablePkgs, ... }:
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

  # ndo-gb overrides
  wayland.windowManager.hyprland.extraConfig = ''
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })
    hl.monitor({ output = "DP-1", mode = "preferred", position = "auto", scale = 1 })

    hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
    hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
    hl.workspace_rule({ workspace = "3", monitor = "DP-1", default = true })

    hl.config({
      input = { touchpad = { clickfinger_behavior = true } },
      gestures = {
        workspace_swipe_distance = 200,
        workspace_swipe_create_new = false,
        workspace_swipe_forever = true,
      },
    })

    hl.bind("XF86Launch2", hl.dsp.exec_cmd("/home/ndo/.config/rofi/bin/screenshot"))

    -- Turn the internal display off while the lid is closed
    hl.bind("switch:on:Lid Switch", function()
      hl.monitor({ output = "eDP-1", disabled = true })
    end, { locked = true })
    hl.bind("switch:off:Lid Switch", function()
      hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })
    end, { locked = true })
  '';

  services = {
    network-manager-applet.enable = true;
    # gnome-keyring = {
    #   enable = true;
    #   components = [ "pkcs11" "secrets" "ssh" ];
    # };
    opensnitch-ui.enable = false;
  };

  programs.home-manager.enable = true;
}

