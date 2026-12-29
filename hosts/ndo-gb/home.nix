{
  imports = [ ../../modules/home-manager/profile.nix ];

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
    opensnitch-ui.enable = false;
  };
}

