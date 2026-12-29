{ lib, config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/profiles/workstation.nix
    ../../modules/nixos/profiles/laptop.nix
  ];

  age.secrets.cbaseKey.file = ../../secrets/cbaseKey.age;
  age.secrets.derpyKey.file = ../../secrets/derpyKey.age;
  age.secrets.nm-secrets = {
    file = ../../secrets/nm-secrets.age;
    owner = "root";
    group = "root";
  };

  boot = {
    # Replaced by bootvine, both would compete for the LUKS prompt
    plymouth.enable = false;
    consoleLogLevel = 3;
    # Support mounting NFS shares
    supportedFilesystems = [ "nfs" ];
  };

  networking = {
    hostName = "ndo-gb";
    domain = "puff.lan";
    useDHCP = lib.mkDefault false;
    networkmanager = {
      enable = true;
      dns = "systemd-resolved"; # 'dnsmasq', 'default', 'systemd-resolved', 'none';
      # https://people.freedesktop.org/~lkundrak/nm-docs/nm-settings-keyfile.html
      # https://people.freedesktop.org/~lkundrak/nm-docs/nm-settings.html
      ensureProfiles = {
        environmentFiles = [
          config.age.secrets.nm-secrets.path
        ];
        secrets.entries = [
          {
            matchId = "gitbutler-wifi";
            matchSetting = "802-11-wireless-security";
            key = "psk";
            file = config.age.secrets.derpyKey.path;
          }
          {
            matchId = "c-base-crew";
            matchSetting = "802-1x";
            key = "password";
            file = config.age.secrets.cbaseKey.path;
          }
        ];
        profiles = {
          "gitbutler-wifi" = {
            connection = {
              id = "gitbutler-wifi";
              type = "wifi";
            };
            ipv4 = {
              method = "auto";
              dns = "192.168.178.2;";
              dns-search = "gitbutler.lan;";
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
          "WutangLAN_01" = {
            connection = {
              id = "WutangLAN_01";
              type = "wifi";
            };
            ipv4 = {
              method = "manual";
              address1 = "10.0.1.52/24";
              gateway = "10.0.1.1";
              dns = "10.0.1.1;";
              dns-search = "puff.lan;";
            };
            ipv6 = {
              addr-gen-mode = "stable-privacy";
              dns-search = "puff.lan";
              method = "auto";
            };
            wifi = {
              mode = "infrastructure";
              ssid = "WutangLAN";
            };
            wifi-security = {
              key-mgmt = "wpa-psk";
              psk = "$WUTANGLAN_PSK";
            };
          };
          "c-base-crew" = {
            connection = {
              id = "c-base-crew";
              type = "wifi";
            };
            ipv4 = {
              method = "auto";
            };
            wifi = {
              mode = "infrastructure";
              ssid = "c-base-crew";
              security = "802-11-wireless-security";
            };
            wifi-security = {
              key-mgmt = "wpa-eap";
            };
            "802-1x" = {
              eap = "peap";
              identity = "ndo";
              ca-cert = "/etc/ssl/certs/ca-bundle.crt";
              altsubject-matches = "DNS:radius.cbrp3.c-base.org";
              phase1-peapver = "1";
              phase2-auth = "mschapv2";
              password-flags = 1; # Provided by the secret agent below
            };
          };
        };
      };
    };
    nameservers = [
      "10.0.1.1"
    ];
    timeServers = [
      # "10.0.0.1"
      "time.puff.lan"
      "0.nixos.pool.ntp.org"
      "1.nixos.pool.ntp.org"
    ];
    firewall = {
      enable = true;
      allowedTCPPorts = [
        80
        443
        22000 # Syncthing
      ];
      allowedUDPPorts = [
        21027 # Syncthing discovery
        22000 # Syncthing
      ];
    };
    hosts = {
      "172.18.1.110" = [ "www.iceportal.de" "iceportal.de" ];
    };
  };

  systemd.sleep.settings.Sleep = {
    AllowHibernation = "yes";
    SuspendEstimationSec = "30m";
    HibernateDelaySec = "1h";
    # Currently on s2idle supported; see `cat /sys/power/mem_sleep`
  };

  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver
    intel-compute-runtime
  ];

  users.users.ndo.extraGroups = [ "docker" ];

  home-manager = {
    backupFileExtension = "hm-backup";
    users.ndo = import ./home.nix;
  };

  environment.systemPackages = with pkgs; [
    wirelesstools # iwconfig, iwlist, etc.
    orca-slicer # 3D Printing
    android-tools # adb
  ];

  programs.kdeconnect.enable = false; # TODO: Wasn't connecting to ndo-op9

  services = {
    bootvine.enable = true;
    fprintd.enable = true;
    protonvpn.interface.privateKeyFile = config.age.secrets.pvpn_mx.path;
    resolved.settings.Resolve.LLMNR = "false";
    avahi.settings.server.browse-domains = [ "puff.lan" ];

    tlp.settings = {
      # https://discourse.nixos.org/t/nixos-power-management-help-usb-doesnt-work/9933/2
      # sudo tlp-stat to see current and possbile values
      START_CHARGE_THRESH_BAT0 = 80;

      PLATFORM_PROFILE_ON_AC = "balanced";
      PLATFORM_PROFILE_ON_BAT = "low-power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_HWP_DYN_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;

      # Don't autosuspend USB devices (Dell Monitor -> Input Devices)
      USB_AUTOSUSPEND = 0;
      USB_DENYLIST = "3434:0820 046d:c548"; # Keychron Q2 Max + Logitech Bolt Receiver
    };
  };

  # Wi-Fi can come up long after boot, so wait for working DNS. Started by a
  # timer rather than default.target to keep that wait out of the boot itself.
  systemd.services.flatpak-managed-install = {
    wantedBy = lib.mkForce [ ];
    serviceConfig = {
      TimeoutStartSec = "infinity";
      ExecStartPre = pkgs.writeShellScript "wait-for-flathub-dns" ''
        until ${lib.getExe pkgs.getent} ahosts dl.flathub.org >/dev/null; do
          ${pkgs.coreutils}/bin/sleep 5
        done
      '';
    };
  };
  systemd.timers.flatpak-managed-install = {
    wantedBy = [ "timers.target" ];
    timerConfig.OnActiveSec = "10s";
    # Rerun on rebuild when the declared flatpaks change
    restartTriggers = [ config.systemd.services.flatpak-managed-install.serviceConfig.ExecStart ];
  };

  # TODO: systemd-resolved seems to need restarted after every fresh boot once I make it to `graphical-session.target`.
  # I've noticed that if I run `resolvectl status` at that point, it errors on getting link details for all interfaces other
  # than the primary wlp0s20f3 wifi interface, i.e. tailscale, docker bridge, etc. However, I can't resolve anything from
  # any interface. Even though `Global` and the `wl...` interface seem correctly set up.
}
