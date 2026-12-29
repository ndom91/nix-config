-- Shared Hyprland config. Host overrides live in hosts/*/home.nix, commands
-- that need Nix store paths in hyprland.nix. Both load after this file.
-- https://wiki.hypr.land/configuring/

local mod = "SUPER"
local home = os.getenv("HOME")
local exec = hl.dsp.exec_cmd

local function run_once(program)
  return exec("pgrep " .. program .. " || uwsm app -- " .. program)
end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("HYPRCURSOR_THEME", "rose-pine-hyprcursor")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

hl.config({
  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
  debug = {
    disable_logs = false,
  },
  input = {
    kb_layout = "us",
    kb_options = "caps:escape",
    follow_mouse = 2,
    accel_profile = "adaptive",
  },
  general = {
    gaps_in = 10,
    gaps_out = 20,
    border_size = 6,
    col = {
      active_border = { colors = { "rgb(11111b)", "rgb(181825)" }, angle = 45 },
      inactive_border = "rgba(f5e0dc20)",
    },
    no_focus_fallback = true,
    layout = "master",
    resize_on_border = true,
  },
  decoration = {
    rounding = 4,
    active_opacity = 0.94,
    inactive_opacity = 0.85,
    fullscreen_opacity = 1.0,
    dim_inactive = true,
    dim_strength = 0.075,
    shadow = {
      enabled = true,
    },
    blur = {
      enabled = true,
      xray = true,
      size = 8,
      passes = 2,
      ignore_opacity = true,
      new_optimizations = true,
    },
  },
  group = {
    col = {
      border_active = "rgb(181825)",
      border_inactive = "rgba(f5e0dc20)",
    },
    groupbar = {
      render_titles = true,
      font_family = "Fira Sans Light",
      font_size = 10,
      height = 24,
      col = {
        active = "rgb(181825)",
        inactive = "rgba(f5e0dc20)",
      },
    },
  },
  animations = {
    enabled = true,
  },
  misc = {
    disable_hyprland_logo = true,
    animate_manual_resizes = true,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = true,
    focus_on_activate = true,
    allow_session_lock_restore = true,
  },
})

hl.curve("linear", { type = "bezier", points = { { 1, 1 }, { 0, 0 } } })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 5, bezier = "linear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 5, bezier = "linear" })

------------------
-- Window rules --
------------------

for _, class in ipairs({
  "(D|d)ev(T|t)ools",
  "(b|B)eeper",
  "(g|G)it-(b|B)utler",
  "gitbutler-tauri",
  "Developer Tools",
  "Winetricks",
  "beekeeper-studio",
  "blueman",
  "lutris",
  "nemo",
  "nm-connection-editor",
  "opensnitch",
  "thunar",
  "org.gnome.Calculator",
  "org.gnome.FileRoller",
  "org.gnome.Loupe",
  "org.gnome.Nautilus",
  "org.gnome.Settings",
  "org.gnome.TextEditor",
  "org.ndom91.rustcast",
  "pavucontrol",
  "xdg-desktop-portal",
  "xdg-desktop-portal-gnome",
}) do
  hl.window_rule({ match = { class = ".*" .. class .. ".*" }, float = true })
end

hl.window_rule({ match = { title = "(S|s)ave (F|f)ile" }, float = true })
hl.window_rule({ match = { title = "(O|o)pen (F|f)ile" }, float = true })

hl.window_rule({ match = { float = true }, animation = "fade" })

hl.window_rule({ match = { title = "wlogout" }, float = true, fullscreen = true })

-- Throw sharing indicators away
for _, title in ipairs({
  "^(Firefox — Sharing Indicator)$",
  "^.*(Sharing Indicator)$",
  "^(.*is sharing (your screen|a window)\\.)$",
}) do
  hl.window_rule({ match = { title = title }, workspace = "special silent" })
end

-- 1Password Quick Access
hl.window_rule({ match = { title = "^(Quick Access - 1Password)" }, stay_focused = true, monitor = "DP-1" })
-- 1Password GUI
hl.window_rule({ match = { class = "^(1Password)$" }, monitor = "DP-1", center = true, float = true })

-- Idle inhibit while watching videos
hl.window_rule({ match = { class = "^(vivaldi)$", title = "^(.*YouTube.*)$" }, idle_inhibit = "focus" })
hl.window_rule({ match = { class = "^(vivaldi)$" }, idle_inhibit = "fullscreen" })

-- Portal / polkit
for _, class in ipairs({ "xdg-desktop-portal-gtk", "polkit-gnome-authentication-agent-1", "gcr-prompter" }) do
  hl.window_rule({ match = { class = "^(" .. class .. ")$" }, dim_around = true, float = true })
end

-- xwaylandvideobridge
hl.window_rule({
  match = { class = "^(xwaylandvideobridge)$" },
  opacity = "0.0 override 0.0 override",
  no_anim = true,
  no_focus = true,
  no_initial_focus = true,
})

--------------
-- Keybinds --
--------------

hl.bind(mod .. " + G", hl.dsp.group.toggle())
hl.bind(mod .. " + U", hl.dsp.group.prev())
hl.bind(mod .. " + I", hl.dsp.group.next())

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind("CTRL + SHIFT + L", run_once("hyprlock"))
hl.bind(mod .. " + Return", run_once("ghostty"))
hl.bind(mod .. " + SHIFT + F", exec("thunar"))
hl.bind(mod .. " + SHIFT + Q", exec("wlogout -b 5 -c 0 -r 0 -m 0 --protocol layer-shell"))
hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + Tab", hl.dsp.window.cycle_next()) -- hack to focus floating windows
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo()) -- dwindle layout
hl.bind(mod .. " + O", hl.dsp.layout("togglesplit")) -- dwindle layout
hl.bind(mod .. " + Space", exec(home .. "/.config/rofi/bin/launcher"))
hl.bind(mod .. " + D", exec(home .. "/.config/rofi/bin/launcher"))
hl.bind(mod .. " + E", exec(home .. "/.config/rofi/bin/emoji"))
hl.bind(mod .. " + C", exec(home .. "/.config/rofi/bin/cliphist"))
hl.bind(mod .. " + S", exec(home .. "/.config/rofi/bin/screenshot"))
-- Start/stop video recording
hl.bind(
  mod .. " + SHIFT + S",
  exec(
    [[pkill --signal SIGINT wf-recorder && notify-send "Stopped Recording" || wf-recorder -g "$(slurp)" -f ~/Videos/wfrecording_$(date +"%Y-%m-%d_%H:%M:%S.mp4") & notify-send "Started Recording"]]
  )
)

-- swaynotificationcenter
hl.bind("CTRL + Space", exec("swaync-client -t -sw"))
hl.bind("CTRL + SHIFT + Space", exec("swaync-client -C -sw"))

for key, direction in pairs({ H = "left", L = "right", K = "up", J = "down" }) do
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction, group_aware = true }))
end

for i = 1, 10 do
  local key = i % 10
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Special keys
hl.bind("XF86MonBrightnessUp", exec("brightnessctl set 5%+"))
hl.bind("XF86MonBrightnessDown", exec("brightnessctl set 5%-"))
hl.bind("XF86SelectiveScreenshot", exec("sleep 1 && flameshot gui"))
hl.bind("XF86AudioPlay", exec("playerctl play-pause"))
hl.bind("XF86AudioNext", exec("playerctl next"))
hl.bind("XF86AudioPrev", exec("playerctl previous"))
hl.bind("XF86AudioStop", exec("playerctl stop"))
hl.bind("XF86AudioRaiseVolume", exec("swayosd-client --output-volume raise"))
hl.bind("XF86AudioLowerVolume", exec("swayosd-client --output-volume lower"))
hl.bind("XF86AudioMute", exec("swayosd-client --output-volume mute-toggle"))
hl.bind("XF86AudioMicMute", exec("swayosd-client --input-volume mute-toggle"))

-- Move/resize windows with mod + LMB/RMB and dragging
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Resize mode
hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
  local function resize(key, x, y)
    hl.bind(key, hl.dsp.window.resize({ x = x, y = y, relative = true }), { repeating = true })
  end
  resize("H", 40, 0)
  resize("L", -40, 0)
  resize("K", 0, -40)
  resize("J", 0, 40)
  hl.bind("escape", hl.dsp.submap("reset"))
end)
