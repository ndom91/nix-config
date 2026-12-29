{ lib, config, pkgs, ... }: {
  services.greetd = {
    enable = true;
    # Keeps boot messages from being drawn over the login screen
    useTextGreeter = true;
    # Keep this on one line, greetd can't parse multi-line TOML strings
    settings.default_session.command = lib.concatStringsSep " " [
      "${pkgs.tuigreet}/bin/tuigreet"
      "--time"
      "--remember"
      "--asterisks"
      "--sessions ${pkgs.hyprland}/share/wayland-sessions"
      "--cmd '${lib.getExe config.programs.uwsm.package} start hyprland-uwsm.desktop'"
    ];
  };

  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.hyprland.enableGnomeKeyring = true;
}
