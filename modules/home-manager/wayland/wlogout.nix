{ inputs, pkgs, lib, unstablePkgs, config, ... }:
{
  xdg.configFile."wlogout" = {
    source = ../../../dotfiles/wlogout;
    recursive = true;
  };

  programs.wlogout = {
    enable = true;
    layout = [
      {
        "label" = "lock";
        "action" = "${pkgs.systemd}/bin/loginctl lock-session";
        "text" = "Lock";
        "keybind" = "l";
      }
      {
        "label" = "reboot";
        "action" = "${pkgs.systemd}/bin/systemctl reboot";
        "text" = "Reboot";
        "keybind" = "r";
      }
      {
        "label" = "shutdown";
        "action" = "${pkgs.systemd}/bin/systemctl poweroff";
        "text" = "Shutdown";
        "keybind" = "s";
      }
      {
        "label" = "logout";
        "action" = "${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.exit()'";
        "text" = "Logout";
        "keybind" = "e";
      }
      {
        "label" = "suspend";
        "action" = "${pkgs.systemd}/bin/systemctl suspend";
        "text" = "Suspend";
        "keybind" = "u";
      }
    ];
    style = lib.mkForce ''
      * {
          background-image: none;
          font-size: 32px;
      }

      window {
          background: transparent;
          padding: 128px;
      }

      button {
          color: white;
          background-color: #11111b;
          opacity: 0.9;
          outline-style: none;
          border: none;
          border-width: 0px;
          background-repeat: no-repeat;
          background-position: center;
          background-size: 20%;
          border-radius: 0px;
          box-shadow: none;
          text-shadow: none;
          animation: gradient_f 20s ease-in infinite;
          margin : 384px 0px 384px 0px;
      }

      button:hover {
          color: black;
          background-color: #f5c2e7;
          background-size: 35%;
          opacity: 0.95;
          border-radius: 32px;
          animation: gradient_f 20s ease-in infinite;
          transition: all 0.3s cubic-bezier(.55,0.0,.28,1.682);
          margin : 326px 0px 326px 0px;
      }

      #lock {
          background-image: image(url("./icons/lock.png"));
          margin-left: 256px;
          border-radius: 16px 0px 0px 16px;
      }
      #lock:hover {
          background-image: image(url("./icons/lock-hover.png"));
          border-radius: 32px;
      }

      #logout {
          background-image: image(url("./icons/logout.png"));
      }
      #logout:hover {
          background-image: image(url("./icons/logout-hover.png"));
      }

      #suspend {
          background-image: image(url("./icons/sleep.png"));
          margin-right: 256px;
          border-radius: 0px 16px 16px 0px;
      }
      #suspend:hover {
          background-image: image(url("./icons/sleep-hover.png"));
          border-radius: 32px;
      }

      #shutdown {
          background-image: image(url("./icons/power.png"));
      }
      #shutdown:hover {
          background-image: image(url("./icons/power-hover.png"));
      }

      #reboot {
          background-image: image(url("./icons/restart.png"));
      }
      #reboot:hover {
          background-image: image(url("./icons/restart-hover.png"));
      }
    '';
  };
}
