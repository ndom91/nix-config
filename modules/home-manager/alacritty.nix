{ input, unstablePkgs, ... }:
{

  programs.alacritty = {
    enable = true;
    package = unstablePkgs.alacritty;
    settings = {
      general = {
        live_config_reload = true;
      };
      font = {
        size = 10;
        bold_italic = {
          family = "Operator Mono";
          style = "Bold Italic";
        };
        italic = {
          family = "Operator Mono";
          style = "Light Italic";
        };
        bold = {
          family = "Operator Mono";
          style = "Regular Bold";
        };
        normal = {
          family = "Operator Mono";
          style = "Light";
        };
      };

      env = {
        TERM = "alacritty";
      };

      scrolling = {
        history = 100000;
      };

      selection = {
        save_to_clipboard = true;
      };

      keyboard = {
        bindings = [
          {
            action = "Paste";
            key = "V";
            mods = "Control|Shift";
          }
          {
            action = "Copy";
            key = "C";
            mods = "Control|Shift";
          }
        ];
      };
      terminal = {
        shell = {
          program = "bash";
          args = [ "-l" "-c" "tmux new-session" ];
        };
      };
      window = {
        dynamic_title = true;
        opacity = 0.8;
        class = {
          general = "Alacritty";
          instance = "Alacritty";
        };
        padding = {
          x = 0;
          y = 0;
        };
      };
    };
  };
}
