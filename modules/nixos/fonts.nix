{ inputs, unstablePkgs, pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = false;
    fontDir.enable = true;

    packages = with pkgs; [
      # Sans Serif
      unstablePkgs.fira
      source-serif
      noto-fonts
      noto-fonts-color-emoji
      roboto
      (google-fonts.override { fonts = [ "Inter" ]; })

      # nerdfonts
      nerd-fonts.symbols-only
    ];

    fontconfig = {
      antialias = true;
      defaultFonts = {
        serif = [
          "Source Serif"
          "Noto Serif"
        ];
        sansSerif = [
          "Fira Sans"
          "Noto Sans"
        ];
        monospace = [
          "Operator Mono Book"
        ];
        emoji = [
          "Noto Color Emoji"
        ];
      };
      enable = true;
      hinting = {
        autohint = false;
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
        lcdfilter = "light";
      };
    };
  };
}
