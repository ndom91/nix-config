{ lib, osConfig, pkgs, ... }:
let
  # Shared by all bars. Each bar below only sets what it does differently,
  # null removes an inherited option.
  common = {
    layer = "top";
    exclusive = true;
    passthrough = false;
    position = "top";
    fixed-center = true;
    ipc = true;
    margin-left = 20;
    margin-right = 20;
    margin-top = 10;
    margin-bottom = 0;
    modules-left = [
      "clock"
      "battery"
      "cpu"
      "memory"
      "disk"
      "temperature"
      "hyprland/workspaces"
      "hyprland/submap"
    ];
    modules-center = [
      "hyprland/window"
    ];
    modules-right = [
      "idle_inhibitor"
      "custom/weather"
      "network"
      "wireplumber"
      "custom/notification"
      "tray"
    ];

    clock = {
      interval = 60;
      align = 0;
      rotate = 0;
      format = "{:%H:%M | %a %b %d}";
      format-alt = " {:%a %b %d}";
      tooltip-format = "<big>{:%B %Y}</big>\n<tt><small>{calendar}</small></tt>";
    };
    cpu = {
      interval = 2;
      format = "<span font='15' rise='-3pt'>󰻠</span> {usage}%";
    };
    memory = {
      interval = 10;
      format = "<span font='13' rise='-2pt'></span> {percentage}%";
    };
    disk = {
      interval = 120;
      format = "<span font='14' rise='-1pt'>󰋊</span> {free}";
    };
    "hyprland/workspaces" = {
      format = "{icon}";
      on-click = "activate";
      format-icons = lib.genAttrs (map toString (lib.range 1 10)) lib.id // {
        urgent = "";
      };
      on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
      on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
      all-outputs = false;
    };
    "hyprland/submap" = {
      format = "{}";
      max-length = 8;
      tooltip = false;
    };
    "hyprland/window" = {
      format = "{}";
      max-length = 80;
      separate-outputs = true;
    };
    "idle_inhibitor" = {
      format = "{icon}";
      format-icons = {
        activated = "󰛊";
        deactivated = "󰾫";
      };
      tooltip = true;
      tooltip-format-activated = "Idle Inhibitor {status}";
      tooltip-format-deactivated = "Idle Inhibitor {status}";
    };
    "custom/weather" = {
      tooltip = true;
      format = "{}";
      interval = 900;
      exec = "~/.config/waybar/scripts/waybar-wttr.py";
      return-type = "json";
    };
    network = {
      interval = 5;
      format-wifi = " {bandwidthUpBits} |  {bandwidthDownBits}";
      format-ethernet = " {bandwidthUpBits} |  {bandwidthDownBits}";
      format-alt = "<span font='12' rise='-2pt'>󰲐</span> {ipaddr}/{cidr}";
      format-linked = "󰖪 {ifname} (No IP)";
      format-disconnected = "󱛅 Disconnected";
      format-disabled = "󰖪 Disabled";
      tooltip-format = "󰀂 {ifname} via {gwaddr}";
      on-click-right = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor";
    };
    wireplumber = {
      format = "<span font='12' rise='-2pt'></span> {volume}";
      format-muted = "<span font='12' rise='-2pt'></span>";
      on-click = "${pkgs.pamixer}/bin/pamixer -t";
      on-click-right = "${pkgs.pavucontrol}/bin/pavucontrol";
    };
    "custom/notification" = {
      tooltip = false;
      format = "{icon} {}";
      format-icons = {
        notification = "<span foreground='red'><sup></sup></span>";
        none = "";
        dnd-notification = "<span foreground='red'><sup></sup></span>";
        dnd-none = "";
        inhibited-notification = "<span foreground='red'><sup></sup></span>";
        inhibited-none = "";
        dnd-inhibited-notification = "<span foreground='red'><sup></sup></span>";
        dnd-inhibited-none = "";
      };
      return-type = "json";
      exec = "${pkgs.swaynotificationcenter}/bin/swaync-client -swb";
      on-click = "${pkgs.swaynotificationcenter}/bin/swaync-client -t -sw";
      on-click-right = "${pkgs.swaynotificationcenter}/bin/swaync-client -d -sw";
      escape = true;
    };
    tray = {
      icon-size = 16;
      show-passive-items = true;
      spacing = 10;
    };
    battery = {
      interval = 10;
      align = 0;
      rotate = 0;
      full-at = 95;
      design-capacity = false;
      states = {
        good = 95;
        warning = 20;
        critical = 10;
      };
      format = "{icon} {capacity}%";
      format-charging = " {capacity}%";
      format-plugged = " {capacity}%";
      format-full = "{icon} Full";
      format-alt = "{icon} {time}";
      format-icons = [
        "<span font='12' rise='-2pt'>󰁺</span>"
        "<span font='12' rise='-2pt'>󰁻</span>"
        "<span font='12' rise='-2pt'>󰁼</span>"
        "<span font='12' rise='-2pt'>󰁽</span>"
        "<span font='12' rise='-2pt'>󰁾</span>"
        "<span font='12' rise='-2pt'>󰁿</span>"
        "<span font='12' rise='-2pt'>󰂀</span>"
        "<span font='12' rise='-2pt'>󰂁</span>"
        "<span font='12' rise='-2pt'>󰂂</span>"
        "<span font='12' rise='-2pt'>󰂄</span>"
      ];
      format-time = "{H}h {M}min";
      tooltip = true;
    };
    temperature = {
      "hwmon-path" = "/sys/class/hwmon/hwmon2/temp1_input";
      "critical-threshold" = 80;
      format = " {temperatureC}°C";
    };
  };

  ndoGb = {
    modules-right = [ "privacy" ] ++ common.modules-right;

    cpu.format = "<span font='15' rise='-3pt'>󰻠 </span> {usage}%";
    memory.format = "<span font='13' rise='-2pt'> </span> {percentage}%";
    disk.format = "<span font='14' rise='-1pt'>󰋊 </span> {free}";
    network.format-alt = "<span font='12' rise='-2pt'>󰲐 </span> {ipaddr}/{cidr}";
    wireplumber.format = "<span font='12' rise='-2pt'> </span> {volume}";
    battery = {
      format-charging = "  {capacity}%";
      format-plugged = "  {capacity}%";
    };
    privacy = {
      icon-spacing = 4;
      icon-size = 18;
      transition-duration = 250;
      modules = [
        {
          type = "screenshare";
          tooltip = true;
          tooltip-icon-size = 24;
        }
        {
          type = "audio-out";
          tooltip = true;
          tooltip-icon-size = 24;
        }
        {
          type = "audio-in";
          tooltip = true;
          tooltip-icon-size = 2;
        }
      ];
    };
  };

  ndo2 = {
    modules-right = [ "idle_inhibitor" "bluetooth" ] ++ lib.tail common.modules-right;

    bluetooth = {
      format = "";
      format-disabled = "";
      format-connected = " {num_connections}";
      tooltip-format = "{device_alias}";
      tooltip-format-connected = " {device_enumerate}";
      tooltip-format-enumerate-connected = "{device_alias}";
      on-click-right = "${pkgs.blueman}/bin/blueman-manager";
    };
  };

  ndo4 = {
    cpu.format = "<span font='15' rise='-1pt'>󰻠</span>  {usage}%";
    memory.format = "<span font='12' rise='0pt'></span>   {percentage}%";
    disk.format = "<span font='14' rise='-1pt'>󰋊</span>  {free}";
    wireplumber.format = "<span font='12' rise='-2pt'></span>    {volume}";
    network = {
      format-wifi = "<span font='12' rise='-2pt'>󱚿</span> {ipaddr}";
      on-click-right = null;
    };
    "custom/notification" = {
      format = "{icon}   {}";
      format-icons = {
        notification = "<span font='8' foreground='red'> </span>";
        none = "";
        dnd-notification = "<span font='8' foreground='red'> </span>";
        dnd-none = "";
        inhibited-notification = "<span font='8' foreground='red'> </span>";
        inhibited-none = "";
        dnd-inhibited-notification = "<span font='8' foreground='red'> </span>";
        dnd-inhibited-none = "";
      };
    };
    "hyprland/workspaces".persistent-workspaces = {
      "DP-1" = [ 2 3 ];
      "DP-2" = [ 1 ];
    };
  };

  bars = {
    ndo-gb = {
      one = [
        ndoGb
        {
          output = "eDP-1";
          "hyprland/workspaces".persistent-workspaces."eDP-1" = [ 1 2 ];
          clock.format-alt = null;
          wireplumber.format-muted = "<span font='12' rise='-2pt'> </span>";
        }
      ];
      two = [
        ndoGb
        {
          output = "DP-1";
          "hyprland/workspaces".persistent-workspaces."DP-1" = [ 3 4 ];
          "hyprland/window".max-length = 200;
          tray.show-passive-items = null;
        }
      ];
    };
    ndo2 = {
      one = [ ndo2 { output = "eDP-1"; } ];
      two = [
        ndo2
        {
          output = "DP-2";
          modules-left = lib.remove "temperature" common.modules-left;
        }
      ];
    };
    ndo4 = {
      one = [
        ndo4
        {
          output = "DP-1";
          modules-left = lib.subtractLists [ "battery" "temperature" ] common.modules-left;
        }
      ];
      two = [
        ndo4
        {
          output = "DP-2";
          modules-left = [ "clock" "hyprland/workspaces" ];
          modules-right = [ "network" ];
          "hyprland/window" = null;
        }
      ];
    };
  };

  mkBar = overrides:
    let
      bar = lib.foldl' lib.recursiveUpdate common overrides;
      used = bar.modules-left ++ bar.modules-center ++ bar.modules-right;
      # Leave out the settings of modules the bar doesn't show
      isUsed = name: value: !(lib.isAttrs value) || lib.elem name used;
    in
    lib.filterAttrsRecursive (_: value: value != null) (lib.filterAttrs isUsed bar);
in
{

  xdg.configFile."waybar/scripts/waybar-wttr.py".source = ../../../../dotfiles/waybar/scripts/waybar-wttr.py;

  programs.waybar = {
    enable = true;
    systemd.enable = false;
    style = lib.mkForce ./style.css;
    settings = lib.mapAttrs (_: mkBar) bars.${osConfig.networking.hostName};
  };
}
