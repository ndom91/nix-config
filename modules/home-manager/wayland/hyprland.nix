{ pkgs, lib, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # Installed by the NixOS module
    package = null;
    portalPackage = null;
    xwayland.enable = true;
    # Session is managed by uwsm
    systemd.enable = false;

    extraLuaFiles.common = ./hyprland.lua;

    # Everything that needs Nix store paths
    extraConfig = lib.mkBefore ''
      hl.on("hyprland.start", function()
        hl.exec_cmd("uwsm finalize")
        hl.exec_cmd("uwsm app -- ${lib.getExe pkgs.waybar}")
        hl.exec_cmd("uwsm app -- ${lib.getExe pkgs.swaybg} -m fill -i ~/.config/hypr/wallpaper.png")
        hl.exec_cmd("uwsm app -- ${lib.getExe' pkgs.swayosd "swayosd-server"}")
        hl.exec_cmd("uwsm app -- ${lib.getExe pkgs._1password-gui} --enable-features=WaylandWindowDecorations --ozone-platform-hint=auto --silent")
      end)

      -- 1Password Quick Search
      hl.bind(
        "CTRL + SHIFT + Period",
        hl.dsp.exec_cmd("${lib.getExe pkgs._1password-gui} --enable-features=WaylandWindowDecorations --ozone-platform-hint=auto --quick-access"),
        { non_consuming = true }
      )
    '';
  };
}
