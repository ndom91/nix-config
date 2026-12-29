{ inputs, config, unstablePkgs, pkgs, ... }:
{
  home.packages = with pkgs; [
    # Graphical Applications
    xpipe
    mission-center

    # Chromium
    (vivaldi.override {
      proprietaryCodecs = true;
      enableWidevine = true;
      commandLineArgs = [
        "--enable-features=UseOzonePlatform"
        "--ozone-platform=wayland"
      ];
    })

    # Experimental
    unstablePkgs.mqttui # MQTT TUI
    testdisk # Data Recovery Tool

    unstablePkgs.chromium # Browser
    firefox-esr # Firefox
    gnome-boxes # VM Manager
    seahorse # GPG Key Manager
    slack # Chat
    unstablePkgs.vesktop # Discord client w/ better wayland support
    virt-manager # VM Manager
    gnome-text-editor # Plain Text Editor
    file-roller # GUI Archive Manager
    vlc # Media Player
    loupe # Image Viewer
    mupdf # PDF 
    obsidian # Note Taking

    # System Tools
    qdirstat # Disk Usage Analyzer
    gparted # Partition Manager
    libsecret # Secret Service
    polkit_gnome # Polkit Agent
    unstablePkgs.rclone # cloud storage client
    rsync # file transfer

    # Dev Tools
    sqlite # Database
    mitmproxy # Proxy
    wrangler # Cloudflare Workers CLI
    unstablePkgs.tree-sitter
    unstablePkgs.lnav # Log file navigator
    kondo # Multi-language vendor file cleaner (node_modules, vendor, etc)
    just # Command runner
    unstablePkgs.terraformer # Terraform Introspection Tool
    unstablePkgs.terraform # IaaC
    unstablePkgs.awscli2 # aws-cli
    turso-cli
    rdap # WHOIS replacement domain registration lookup service / CLI from the IETF
    wireshark # Packet Capture
    unstablePkgs.claude-code # Anthropic LLM TUI Client
    unstablePkgs.opencode # LLM TUI Client

    # Nix Tools
    nvd # Nix Visual Diff
    comma # Run commands in a nix-shell with comma prefix

    # Hardware Tools
    btop # system process monitor
    bottom # not top
    procs # process viewer
    bandwhich # network monitor
    doggo # DNS client for humans
    ncdu # analyzer your disk usage Interactively, via TUI(replacement of `du`)
    gpu-viewer # GPU htop

    # Terminal Apps
    unstablePkgs.charm-freeze # Code Screenshots
    lazydocker # TUI Docker
    starship # Terminal Promps
    whois
    cliphist # Clipboard History
    parted # GParted Terminal
    ranger # TUI File Manager
    speedtest-rs # Speedtest CLI
    systemctl-tui # Rust systemd TUI
    rose-pine-hyprcursor # Hyprland rose-pine cursor
  ];
}
