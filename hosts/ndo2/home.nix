{
  imports = [ ../../modules/home-manager/profile.nix ];

  wayland.windowManager.hyprland.extraConfig = ''
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto-left", scale = 1.6 })
    hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1 })
    hl.env("GDK_SCALE", "1.6")

    hl.config({
      input = { touchpad = { clickfinger_behavior = true } },
      gestures = {
        workspace_swipe_distance = 200,
        workspace_swipe_create_new = false,
      },
    })
    hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

    -- Turn the internal display off while the lid is closed
    hl.bind("switch:on:Lid Switch", function()
      hl.monitor({ output = "eDP-1", disabled = true })
    end, { locked = true })
    hl.bind("switch:off:Lid Switch", function()
      hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.6 })
    end, { locked = true })
  '';

  services = {
    network-manager-applet.enable = true;
  };
}
