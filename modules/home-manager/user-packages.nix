{ inputs, config, unstablePkgs, pkgs, ... }:
{
  home.packages = with pkgs; [
    # Graphical Applications
    xpipe
    # zed-editor
    mission-center
    # github-desktop
    # unstablePkgs.meld

    # Chromium
    (vivaldi.override {
      # isSnapshot = true;
      proprietaryCodecs = true;
      enableWidevine = true;
      # widevine-cdm = pkgs.widevine-cdm.overrideAttrs (oldAttrs: {
      #   src = pkgs.fetchzip {
      #     url = "https://alien.slackbook.org/slackbuilds/chromium-widevine-plugin/build/4.10.2891.0-linux-x64.zip";
      #     hash = "sha256-ZO6FmqJUnB9VEJ7caJt58ym8eB3/fDATri3iOWCULRI";
      #
      #     ## builds just fine, but fails to play DRM content - PEBCAK?
      #     #url = "https://dl.google.com/widevine-cdm/1.4.9.1088-linux-x64.zip";
      #     #hash = "sha256-AT/LlX1q5LuoB+xxgYRQlEKhhCmw37q7FET3IavSzJo";
      #
      #     stripRoot = false;
      #   };
      # });
      commandLineArgs = [
        "--enable-features=UseOzonePlatform"
        "--ozone-platform=wayland"
        #   "--ozone-platform=wayland"
        #   "--enable-features=VaapiVideoDecoder"
        #   "--use-gl=egl"
        #
        #   "--use-gl=angle"
        #   "--use-angle=gl"
        #   "--ignore-gpu-blacklist"
        #   "--enable-features=VaapiVideoDecodeLinuxGL,VaapiVideoEncoder,RawDraw,CanvasOopRasterization"
        #   "--enable-gpu-rasterization"
        #   "--enable-zero-copy"
        #   "--enable-hardware-overlays"
        #   "--enable-native-gpu-memory-buffers"
        #   "--enable-webrtc-pipewire-capturer"
      ];
    })

    # Experimental
    unstablePkgs.mqttui # MQTT TUI
    # unstablePkgs.zed-editor # IDE
    # unstablePkgs.tabiew # TUI Table Viewer (CSV, TSV, Parquet, etc.)
    testdisk # Data Recovery Tool

    # unstablePkgs.beeper # Universal Chat App
    unstablePkgs.chromium # Browser
    firefox-esr # Firefox
    gnome-boxes # VM Manager
    seahorse # GPG Key Manager
    slack # Chat
    unstablePkgs.vesktop # Discord client w/ better wayland support (see nixcord.nix)
    virt-manager # VM Manager
    gnome-text-editor # Plain Text Editor
    file-roller # GUI Archive Manager
    vlc # Media Player
    loupe # Image Viewer
    mupdf # PDF 
    obsidian # Note Taking

    # TODO: Reenable rustdesk after https://github.com/NixOS/nixpkgs/pull/390171 is merged
    # rustdesk
    # rustdesk-flutter # Remote Desktop
    # unstablePkgs.remmina # RDP

    # System Tools
    qdirstat # Disk Usage Analyzer
    gparted # Partition Manager
    libsecret # Secret Service
    polkit_gnome # Polkit Agent
    unstablePkgs.rclone # cloud storage client
    rsync # file transfer

    # Dev Tools
    # beekeeper-studio # SQL Client
    sqlite # Database
    mitmproxy # Proxy
    # prettier-d-slim # Prettier Daemon
    # unstablePkgs.nodePackages.wrangler
    (builtins.getFlake "github:NixOS/nixpkgs/8dfad603247387df1df4826b8bea58efc5d012d8").legacyPackages.${pkgs.stdenv.hostPlatform.system}.nodePackages.wrangler
    unstablePkgs.tree-sitter
    # unstablePkgs.toolong # CLI to tail log files
    # unstablePkgs.tailspin # Log file highlighter
    unstablePkgs.lnav # Log file navigator
    # git-trim # Trim your branches whose remote refs are merged or gone
    # graphviz # Generate graphs on CLI
    kondo # Multi-language vendor file cleaner (node_modules, vendor, etc)
    just # Command runner
    # unstablePkgs.serie # Git Log output
    # unstablePkgs.mold # Faster Linker
    unstablePkgs.terraformer # Terraform Introspection Tool
    unstablePkgs.terraform # IaaC
    unstablePkgs.awscli2 # aws-cli
    # unstablePkgs.oha # HTML Load Tester
    turso-cli
    rdap # WHOIS replacement domain registration lookup service / CLI from the IETF
    wireshark # Packet Capture
    # rpi-imager # RaspberyPi Flasher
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
    # hyperfine # command-line benchmarking tool
    # gping # ping, but with a graph(TUI)
    doggo # DNS client for humans
    ncdu # analyzer your disk usage Interactively, via TUI(replacement of `du`)
    gpu-viewer # GPU htop

    # Terminal Apps
    unstablePkgs.charm-freeze # Code Screenshots
    lazydocker # TUI Docker
    starship # Terminal Promps
    # hwatch # Interactive 'watch' alternative
    whois
    jq # CLI JSON Client
    cliphist # Clipboard History
    # irssi # IRC Client
    parted # GParted Terminal
    ranger # TUI File Manager
    speedtest-rs # Speedtest CLI
    systemctl-tui # Rust systemd TUI
    rose-pine-hyprcursor # Hyprland rose-pine cursor
    # unstablePkgs.yazi # Terminal File Manager
    # netscanner # TUI Subnet Scanner
    # unstablePkgs.termscp # TUI S3/SFTP/etc client
    # inputs.tsui.packages.${pkgs.stdenv.hostPlatform.system}.tsui # Tailscale TUI Client
    # inputs.superfile.packages.${pkgs.stdenv.hostPlatform.system}.default # TUI File Manager
    # inputs.rose-pine-hyprcursor.packages.${pkgs.stdenv.hostPlatform.system}.default
    # inputs.isd.packages.${pkgs.stdenv.hostPlatform.system}.default # Interactive Systemd
  ];
}
