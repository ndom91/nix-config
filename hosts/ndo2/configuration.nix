{ lib, config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/profiles/desktop.nix
    ../../modules/nixos/profiles/laptop.nix
  ];

  age.secrets.wutangKey.file = ../../secrets/wutangKey.age;
  age.secrets.derpyKey.file = ../../secrets/derpyKey.age;

  boot = {
    plymouth = {
      enable = true;
      theme = "breeze";
    };
    # Disable Nvidia GPU
    blacklistedKernelModules = [ "nouveau" "nvidia" "nvidia_drm" "nvidia_modeset" ];
  };

  services.udev.extraRules = ''
    # Remove NVIDIA USB xHCI Host Controller devices, if present
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c0330", ATTR{power/control}="auto", ATTR{remove}="1"
    # Remove NVIDIA USB Type-C UCSI devices, if present
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c8000", ATTR{power/control}="auto", ATTR{remove}="1"
    # Remove NVIDIA Audio devices, if present
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x040300", ATTR{power/control}="auto", ATTR{remove}="1"
    # Remove NVIDIA VGA/3D controller devices
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", ATTR{power/control}="auto", ATTR{remove}="1"
  '';

  networking = {
    hostName = "ndo2";
    useDHCP = lib.mkDefault true;
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      ensureProfiles.secrets.entries = [
        {
          matchId = "gitbutler-wifi";
          matchSetting = "802-11-wireless-security";
          key = "psk";
          file = config.age.secrets.derpyKey.path;
        }
        {
          matchId = "WutangLAN";
          matchSetting = "802-11-wireless-security";
          key = "psk";
          file = config.age.secrets.wutangKey.path;
        }
      ];
      ensureProfiles.profiles = {
        "gitbutler-wifi" = {
          connection = {
            id = "gitbutler-wifi";
            type = "wifi";
          };
          ipv4 = {
            method = "auto";
            dns = "192.168.188.1;";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "Derpy Dino Bronx";
          };
          wifi-security = {
            key-mgmt = "wpa-psk";
            psk-flags = 1; # Provided by the secret agent below
          };
        };
        "WutangLAN" = {
          connection = {
            id = "WutangLAN";
            type = "wifi";
          };
          ipv4 = {
            method = "auto";
            dns = "10.0.0.1;";
            dns-search = "puff.lan;";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "WutangLAN";
          };
          wifi-security = {
            key-mgmt = "wpa-psk";
            psk-flags = 1; # Provided by the secret agent below
          };
        };
      };
    };
    nameservers = [
      "10.0.0.1"
    ];
    timeServers = [
      "10.0.0.1"
      "0.nixos.pool.ntp.org"
      "1.nixos.pool.ntp.org"
    ];
    firewall = {
      enable = false;
      allowedTCPPorts = [
        80
        443
      ];
    };
    hosts = {
      "127.0.0.1" = [ "localhost" "ndo2" "sveltekasten" "db.puff.lan" ];
      "10.0.0.25" = [ "checkly.pi" "docker-pi" ];
      "172.18.1.110" = [ "www.iceportal.de" "iceportal.de" ];
    };
  };

  security.pki.certificateFiles = [
    ../../dotfiles/certs/nextdns.crt
  ];

  environment.variables = {
    # VAAPI and VDPAU config for accelerated video.
    # See https://wiki.archlinux.org/index.php/Hardware_video_acceleration
    VDPAU_DRIVER = "va_gl";
    LIBVA_DRIVER_NAME = "i965";
  };

  # Intel Hardware Acceleration
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver # LIBVA_DRIVER_NAME=iHD
    intel-compute-runtime # 8th gen +
    intel-ocl # up to 7thgen

    # For 8th gen:
    libva-vdpau-driver
    libvdpau-va-gl
  ];

  home-manager.users.ndo = import ./home.nix;

  environment.systemPackages = with pkgs; [
    cpupower-gui
    powerstat
  ];

  services = {
    upower.enable = true;
    resolved.settings.Resolve.FallbackDNS = [ "1.1.1.1" "1.0.0.1" ];
    avahi.settings.server = {
      domain-name = "puff.lan";
      browse-domains = [ "local" "puff.lan" ];
    };

    tlp.settings = {
      CPU_BOOST_ON_BAT = 0;
      START_CHARGE_THRESH_BAT0 = 90;
      # Always run in battery mode, see TLP_DEFAULT_MODE in laptop.nix
      TLP_PERSISTENT_DEFAULT = 1;
    };
  };
}
