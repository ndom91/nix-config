# Shared by every desktop and laptop
{ lib, inputs, stateVersion, unstablePkgs, pkgs, ... }:
let
  rose-pine-cursor = pkgs.callPackage ../../../packages/rose-pine-cursor/default.nix { };
  fira-sans-nerd-font = pkgs.callPackage ../../../packages/fira-sans-nerd-font/default.nix { };
in
{
  imports = [
    ../fonts.nix
    ../nixos.nix
    ../system-packages.nix
    ../services/polkit-agent.nix
    ../services/tailscale.nix
    ../services/ssh.nix
    ../../home-manager/qt.nix
    ../../home-manager/languages/python.nix
    ../../home-manager/languages/node.nix
    inputs.home-manager.nixosModules.default
    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  nix = {
    settings = {
      substituters = [
        "https://cache.nixos.org?priority=10"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      experimental-features = [ "nix-command" "flakes" ];
    };
  };

  system.stateVersion = stateVersion;

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
      netbootxyz.enable = true;
    };
    efi.canTouchEfiVariables = true;
  };

  # rebuild-switch bug - https://github.com/NixOS/nixpkgs/issues/180175#issuecomment-1377224366
  systemd.services.NetworkManager-wait-online.enable = false;

  # Hyprland swaynotificationcenter service
  systemd.user.units.swaync.enable = true;

  # SuspendEstimationSec defaults to 1h
  # HibernateDelaySec defaults to 2h
  # See: https://www.freedesktop.org/software/systemd/man/latest/systemd-sleep.conf.html#Description
  systemd.sleep.settings.Sleep.AllowSuspendThenHibernate = "yes";

  security = {
    rtkit.enable = true;
    polkit.enable = true;
    pam.services.hyprlock = {
      enableGnomeKeyring = true;
      # hyprlock talks to fprintd itself. pam_fprintd stops listening after 30s
      # and blocks the password prompt until then.
      fprintAuth = false;
    };
    pki.certificateFiles = [
      ../../../dotfiles/certs/puff.lan.crt
    ];
  };

  hardware = {
    enableAllFirmware = true;
    enableRedistributableFirmware = true;
    graphics.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  users.users.ndo = {
    isNormalUser = true;
    description = "ndo";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "libvirt" "kvm" "video" ];
  };

  home-manager = {
    extraSpecialArgs = { inherit rose-pine-cursor inputs unstablePkgs fira-sans-nerd-font stateVersion; };
    useGlobalPkgs = true;
  };

  environment.systemPackages = [
    rose-pine-cursor # Hyprcursor rose-pine theme
    inputs.nixos-needtoreboot.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs.zsh = {
    enable = true;
    # Done by Home Manager
    enableGlobalCompInit = false;
    promptInit = "";
  };

  programs.hyprland = {
    enable = true;
    package = pkgs.hyprland;
  };

  services = {
    displayManager.defaultSession = "hyprland";
    envfs.enable = true;
    gnome.gnome-keyring.enable = true;
    fwupd.enable = true;
    printing.enable = true;
    fstrim.enable = true;
    smartd.enable = true;
    irqbalance.enable = true;
    blueman.enable = true;

    resolved = {
      enable = true;
      settings.Resolve.Domains = [ "puff.lan" ];
    };

    clamav = {
      daemon.enable = true;
      updater.enable = true;
    };

    pipewire = {
      enable = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    flatpak = {
      enable = true;
      remotes = lib.mkOptionDefault [{
        name = "flathub-beta";
        location = "https://flathub.org/beta-repo/flathub-beta.flatpakrepo";
      }];
      packages = [
        { appId = "org.gimp.GIMP"; origin = "flathub-beta"; } # Gimp 2.99
      ];
    };
  };
}
