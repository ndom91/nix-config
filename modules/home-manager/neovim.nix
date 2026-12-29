{ inputs, config, lib, pkgs, unstablePkgs, ... }:
{
  # TODO: Upgrade to config via nix: https://github.com/nix-community/nixvim
  # kickstart-nix.nvim: https://github.com/mrcjkb/kickstart-nix.nvim
  # Example with LSP installs via nix: https://github.com/ryan4yin/nix-config/blob/main/home/base/desktop/editors/neovim/astronvim_user/init.lua
  # https://github.com/b-src/lazy-nix-helper.nvim
  # https://github.com/mrjones2014/dotfiles/blob/master/home-manager/modules/nvim.nix

  xdg.configFile."nvim/" = {
    source = lib.cleanSourceWith {
      src = ../../dotfiles/nvim;
      filter = path: _: baseNameOf path != "lazy-lock.json";
    };
    recursive = true;
  };
  # lazy.nvim writes to its lockfile, so link it to the writable copy in this repo
  xdg.configFile."nvim/lazy-lock.json".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/dotfiles/nvim/lazy-lock.json";

  # https://github.com/BirdeeHub/nixCats-nvim
  programs.neovim = {
    enable = true;
    package = pkgs.neovim-unwrapped;

    viAlias = true;
    vimAlias = true;

    withRuby = true;
    withNodeJs = true;
    withPython3 = true;

    # plugins = [ ];
    # extraConfig = ''
    # '';
    initLua = ''
      vim.opt.runtimpath = vim.opt.runtimepath + "${unstablePkgs.vimPlugins.nvim-treesitter.withAllGrammars}"
    '';
    extraPython3Packages = ps: [
      ps.libtmux
      ps.pynvim
    ];
    extraPackages = with pkgs; [
      nixfmt
      # prettierd
      eslint_d
      typescript # tsc 7+, used as the TypeScript LSP
      unstablePkgs.rustywind

      shellcheck
      unstablePkgs.vscode-langservers-extracted # eslint, css, html, json, markdown
      unstablePkgs.shfmt
      unstablePkgs.charm-freeze # code screenshots
      unstablePkgs.stylua
      unstablePkgs.lua-language-server
      unstablePkgs.typescript-language-server

      vimPlugins.telescope-fzf-native-nvim
      unstablePkgs.vimPlugins.nvim-treesitter.withAllGrammars

      # # for compiling Treesitter parsers
      # gcc
      #
      # # debuggers
      # lldb # comes with lldb-vscode
      #
      # # formatters and linters
      # nixfmt
      # rustfmt
      # shfmt
      # cbfmt
      # stylua
      # codespell
      # statix
      # luajitPackages.luacheck
      # prettierd
      #
      # # LSP servers
      # efm-langserver
      # nil
      # rust-analyzer
      # taplo
      # gopls
      # lua
      # shellcheck
      # marksman
      # sumneko-lua-language-server
      # nodePackages_latest.typescript-language-server
      # yaml-language-server
      #
      # # this includes css-lsp, html-lsp, json-lsp, eslint-lsp
      # nodePackages_latest.vscode-langservers-extracted

    ];
  };
}
