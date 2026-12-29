{ osConfig, ... }:
let
  font_family = "Fira Sans Light";
in
{
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        disable_loading_bar = true;
        immediate_render = true;
      };

      auth.fingerprint.enabled = osConfig.services.fprintd.enable;

      background = [
        {
          monitor = "";
          path = "screenshot";
          blur_passes = 2;
          blur_size = 5;
          brightness = 0.5;
        }
      ];
    };
  };
}
