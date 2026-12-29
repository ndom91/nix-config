{
  imports = [ ../../modules/home-manager/profile.nix ];

  wayland.windowManager.hyprland.extraConfig = ''
    hl.monitor({ output = "DP-1", mode = "3440x1440", position = "1080x480", scale = 1 })
    hl.monitor({ output = "DP-2", mode = "1920x1080", position = "0x0", scale = 1, transform = 3 })

    hl.workspace_rule({ workspace = "1", monitor = "DP-2", default = true })
    hl.workspace_rule({ workspace = "2", monitor = "DP-1", default = true })
    hl.workspace_rule({ workspace = "3", monitor = "DP-1" })
  '';
}
