# Shared by ndo-gb and ndo4, on top of desktop.nix
{ lib, pkgs, ... }:
{
  imports = [
    ./desktop.nix
    ../services/default.nix
    ../services/greetd.nix
  ];

  ndom91.thunar.enable = true;

  # Allow wayland lockers to unlock the screen
  security.pam.services.hyprlock.text = "auth include login";

  hardware = {
    keyboard.qmk.enable = true;
    keyboard.zsa.enable = true;
    flipperzero.enable = true;
    bluetooth.settings.General.Experimental = true;
  };

  users.users.ndo.extraGroups = [ "render" "dialout" "plugdev" "lxd" "incus-admin" ];

  home-manager.useUserPackages = true;

  environment.systemPackages = with pkgs; [
    opensnitch # network activity monitor / firewall
    opensnitch-ui
    quickemu # Download preconfiged VM qemu configs and ISOs
    bottles # Wine Manager
  ];

  console = {
    earlySetup = true;
    colors = [
      "000000"
      "FC618D"
      "7BD88F"
      "FD9353"
      "5AA0E6"
      "948AE3"
      "5AD4E6"
      "F7F1FF"
      "99979B"
      "FB376F"
      "4ECA69"
      "FD721C"
      "2180DE"
      "7C6FDC"
      "37CBE1"
      "FFFFFF"
    ];
  };

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    config = {
      common.default = [ "gtk" ];
      hyprland.default = [ "gtk" "hyprland" ];
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
    ];
  };

  programs.hyprland = {
    withUWSM = true;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
  };

  services = {
    dbus.implementation = "broker";
    dbus.packages = with pkgs; [
      gcr_3
      gnome-settings-daemon
    ];

    opensnitch.enable = true;
    picosnitch.enable = false;

    # [] = none
    # null = upstream defaults
    resolved.settings.Resolve.FallbackDNS = [ ];

    protonvpn = {
      enable = true;
      autostart = false;
      interface.ip = "10.2.0.2/32";
      endpoint = {
        # ip = "77.247.178.58"; # UK
        # publicKey = "Zee6nAIrhwMYEHBolukyS/ir3FK76KRf0OE8FGtKUnI="; # UK
        ip = "138.199.50.107"; # MX
        publicKey = "tHwmpVZsh4yfoA9/vWbacF6cWcXUKE9wuDP5bz66oh8="; # MX
      };
    };

    flatpak = {
      remotes = lib.mkOptionDefault [{
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }];
      packages = [
        { appId = "io.gitlab.azymohliad.WatchMate"; origin = "flathub"; }
        { appId = "com.github.tchx84.Flatseal"; origin = "flathub"; }
      ];
      overrides = {
        global = {
          # Force Wayland by default
          Context.sockets = [ "wayland" "!x11" "!fallback-x11" ];

          Environment = {
            # Fix un-themed cursor in some Wayland apps
            XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons";

            # Force correct theme for some GTK apps
            GTK_THEME = "Adwaita:dark";
          };
        };
      };
    };
  };

  # Ensure network is online before starting these services
  systemd.services.clamav-freshclam = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
  };
}
