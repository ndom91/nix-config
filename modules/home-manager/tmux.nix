{ pkgs, unstablePkgs, ... }:
let
  tmux-ai-window-name = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "tmux-ai-window-name";
    version = "0-unstable-2026-06-25";
    src = pkgs.fetchFromGitHub {
      owner = "ndom91";
      repo = "tmux-ai-window-name";
      rev = "94b2f58e84ed7eb5f4b5f65e2c526f29182e16b4";
      hash = "sha256-T6BrxwO8Xl29GhC+hELeDCO53fxiaTxQJBtQpB6VmhM=";
    };
    rtpFilePath = "tmux_ai_window_name.tmux";
    # Patched into the scripts' shebangs, there is no global python3
    buildInputs = [ pkgs.python3 ];
  };
in
{
  home.packages = [ pkgs.sesh ];

  xdg.configFile."tmux/scripts" = {
    source = ../../dotfiles/tmux/scripts;
    recursive = true;
  };

  programs.tmux = {
    enable = true;
    package = unstablePkgs.tmux;
    clock24 = true;
    keyMode = "vi";
    historyLimit = 10000;
    prefix = "C-a";
    plugins = [
      pkgs.tmuxPlugins.sensible
      {
        plugin = tmux-ai-window-name;
        extraConfig = ''
          set -g @ai_window_name_mode 'local'
          set -g @ai_window_name_local_url 'https://llama-dash.puff.lan/v1/chat/completions'
          set -g @ai_window_name_local_model 'gemma-4-26B-A4B'
          set -g @ai_window_name_debug 'off'
          # Not managed by Nix, holds @ai_window_name_local_api_key
          source-file -q ~/.config/tmux/secrets.conf
        '';
      }
      {
        plugin = unstablePkgs.tmuxPlugins.rose-pine;
        extraConfig = ''
          set -g @rose_pine_variant 'main'
          set -g @rose_pine_bar_bg_disable 'on'
          set -g @rose_pine_date_time "%d.%m. %H:%M"
          set -g @rose_pine_directory 'off'

          set -g @rose_pine_disable_active_window_menu 'on'
          set -g @rose_pine_show_current_program 'on'
          set -g @rose_pine_show_pane_directory 'on'

          set -g @rose_pine_left_separator ":"
          set -g @rose_pine_right_separator " "
          set -g @rose_pine_window_status_separator " | "
        '';
      }
      unstablePkgs.tmuxPlugins.mode-indicator
      {
        plugin = pkgs.tmuxPlugins.tmux-thumbs;
        extraConfig = ''
          set -g @thumbs-key F
          set -g @thumbs-command 'echo -n {} | wl-copy'
        '';
      }
    ];
    extraConfig = ''
      # start panes at 1 - 0 is too far away :)
      set -g base-index 1
      set -g pane-base-index 1
      set-option -g renumber-windows on

      # basic settings
      set-window-option -g xterm-keys on # for vim
      set-window-option -g monitor-activity on
      setw -g aggressive-resize on
      set -g mouse on
      set -s escape-time 10
      set -ga terminal-features "*:hyperlinks"
      set -g default-terminal "tmux-256color"
      set -ag terminal-overrides ",xterm-256color:RGB"

      # coding agents
      set -g extended-keys on
      set -g extended-keys-format csi-u

      # Setup 'v' to begin selection as in Vim
      unbind-key -T copy-mode-vi Space     ;   bind-key -T copy-mode-vi v send-keys -X begin-selection
      unbind-key -T copy-mode-vi Enter     ;   bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"
      unbind-key -T copy-mode-vi C-v       ;   bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
      unbind-key -T copy-mode-vi [         ;   bind-key -T copy-mode-vi [ send-keys -X begin-selection
      unbind-key -T copy-mode-vi ]         ;   bind-key -T copy-mode-vi ] send-keys -X copy-selection

      # for nested tmux sessions
      bind-key a send-prefix

      # Titles (window number, program name, active (or not))
      set-option -g set-titles on
      set-option -g set-titles-string '#H #W'

      # Unbinds
      unbind j
      unbind C-b # unbind default leader key
      unbind '"' # unbind horizontal split
      unbind %   # unbind vertical split
      unbind d   # unbind detach

      # Sesh
      bind-key x kill-pane # skip "kill-pane 1? (y/n)" prompt
      set -g detach-on-destroy off  # don't exit from tmux when closing a session
      bind -N "last-session (via sesh) " L run-shell "sesh last"

      unbind s
      bind-key s run-shell "sesh connect \"$(
        sesh list --icons | fzf-tmux -p 80%,70% \
          --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ' \
          --header '  ^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^f find' \
          --bind 'tab:down,btab:up' \
          --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
          --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
          --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
          --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
          --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
          --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
          --preview-window 'right:50%' \
          --preview '~/.config/tmux/scripts/sesh-preview.sh {}'
      )\""

      # reload tmux conf
      bind-key r source-file ~/.config/tmux/tmux.conf \; display-message "~/.config/tmux/tmux.conf reloaded"

      # new split in current pane (horizontal / vertical)
      bind-key c split-window -v # split pane horizontally
      bind-key v split-window -h # split pane vertically

      # windows
      unbind w
      bind-key w run-shell "~/.config/tmux/scripts/tmux-window-picker.sh"
      bind-key m new-window
      bind C-p previous-window
      bind C-n next-window
      bind-key C-a switch-client -l # C-a C-a for last active session
      bind A command-prompt "rename-window %%"

      # Smart pane switching with awareness of Vim splits.
      # See: https://github.com/christoomey/vim-tmux-navigator
      vim_pattern='(\S+/)?g?\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?'
      is_vim="ps -o state= -o comm= -t '#{pane_tty}' \
          | grep -iqE '^[^TXZ ]+ +''${vim_pattern}$'"
      bind-key -n 'C-h' if-shell "$is_vim" 'send-keys C-h'  'select-pane -L'
      bind-key -n 'C-j' if-shell "$is_vim" 'send-keys C-j'  'select-pane -D'
      bind-key -n 'C-k' if-shell "$is_vim" 'send-keys C-k'  'select-pane -U'
      bind-key -n 'C-l' if-shell "$is_vim" 'send-keys C-l'  'select-pane -R'
      bind-key -n 'C-\' if-shell "$is_vim" 'send-keys C-\\' 'select-pane -l'

      bind-key -T copy-mode-vi 'C-h' select-pane -L
      bind-key -T copy-mode-vi 'C-j' select-pane -D
      bind-key -T copy-mode-vi 'C-k' select-pane -U
      bind-key -T copy-mode-vi 'C-l' select-pane -R
      bind-key -T copy-mode-vi 'C-\' select-pane -l

      # Resizing
      bind-key C-h resize-pane -L 5
      bind-key C-j resize-pane -D 5
      bind-key C-k resize-pane -U 5
      bind-key C-l resize-pane -R 5

      # Zoom indicator - "Z" in status-right when pane is zoomed
      set -ga status-right "#{?window_zoomed_flag, Z,}"
    '';
  };
}
