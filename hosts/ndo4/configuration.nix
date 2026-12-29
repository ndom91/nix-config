{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/profiles/workstation.nix
    ../../modules/nixos/services/nginx.nix
    ../../modules/nixos/services/v4l2loopback.nix
  ];

  boot.plymouth = {
    enable = true;
    theme = "breeze";
  };

  # Networking
  networking = {
    hostName = "ndo4";
    useNetworkd = true;
    useDHCP = false;
    domain = "puff.lan";
    firewall = {
      enable = false;
      allowedTCPPorts = [
        80
        443
      ];
    };
    timeServers = [
      "time.puff.lan"
    ];
  };

  systemd.network = {
    enable = true;
    networks."10-wan" = {
      matchConfig.Name = "enp42s0";
      address = [
        "10.0.0.10/24"
      ];
      dns = [ "10.0.0.1" ];
      gateway = [ "10.0.0.1" ];
      ntp = [ "10.0.0.1" ];
      domains = [ "puff.lan" ];
      routes = [
        { Gateway = "10.0.0.1"; }
      ];
      # make the routes on this interface a dependency for network-online.target
      linkConfig.RequiredForOnline = "routable";
      networkConfig = {
        # accept Router Advertisements for Stateless IPv6 Autoconfiguraton (SLAAC)
        IPv6AcceptRA = true;
      };
      ipv6PrefixDelegationConfig = {
        # Let networkd know that we would very much like to use DHCPv6
        # to obtain the "managed" information. Not sure why they can't
        # just take that from the upstream RAs.
        Managed = true;
      };
    };
  };

  systemd.services.flatpak-managed-install = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig.ExecStartPre = "${pkgs.coreutils}/bin/sleep 5";
  };

  systemd.sleep.settings.Sleep.SuspendState = "mem";

  hardware = {
    amdgpu.opencl.enable = true; # ROCM Support
    cpu.amd.updateMicrocode = true;
  };

  home-manager.users.ndo = import ./home.nix;

  environment.systemPackages = with pkgs; [
    nvtopPackages.amd # AMD GPU Top
    amdgpu_top # AMD GPU Top
    lact # AMDGPU Controller
    logitech-udev-rules # Solaar
  ];

  services = {
    protonvpn.interface.privateKeyFile = config.age.secrets.pvpn_uk.path;
    avahi.settings.server.browse-domains = [ "local" "puff.lan" ];

    # My Elan reader still not supported
    fprintd = {
      enable = false;
      tod = {
        enable = true;
        driver = pkgs.libfprint-2-tod1-elan;
      };
    };

    pipewire.wireplumber.extraConfig = {
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.roles" = [ "hsp_hs" "hsp_ag" "hfp_hf" "hfp_ag" ];
      };
    };
  };
}
