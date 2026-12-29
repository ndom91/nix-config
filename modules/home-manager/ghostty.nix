{ lib, inputs, pkgs, ... }:
let
in
{
  home.packages = with pkgs; [
    ghostty
  ];

  xdg.desktopEntries."com.mitchellh.ghostty" = {
    name = "Ghostty";
    genericName = "Terminal";
    comment = "Modern terminal for the desktop";
    # Run Ghostty with the env var set
    exec = "env GDK_BACKEND=x11 ${lib.getExe pkgs.ghostty}";
    terminal = false;
    type = "Application";
    icon = "com.mitchellh.ghostty";
    categories = [ "Utility" "TerminalEmulator" ];
    # If you like, you can pass extra keys under `settings`:
  };

  xdg.configFile."ghostty/config" = {
    force = true;
    source = ../../dotfiles/ghostty.conf;
  };
}
