{ unstablePkgs, pkgs, input, ... }:
{
  home.packages = with unstablePkgs; [
    rustup
  ];

  home.file.".cargo/config.toml" = {
    force = true;
    source = ../../../dotfiles/programming/cargo/config.toml;
  };
}
