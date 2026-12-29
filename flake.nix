{
  description = "ndom91 flake";
  inputs = {
    # pkgs2505.url = "github:nixos/nixpkgs/nixos-25.05";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.4.1";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    nixos-needtoreboot.url = "github:thefossguy/nixos-needsreboot";
    nixos-needtoreboot.inputs.nixpkgs.follows = "nixpkgs";

    # Applications
    rose-pine-hyprcursor = {
      url = "github:ndom91/rose-pine-hyprcursor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-colors.url = "github:misterio77/nix-colors";
    catppuccin.url = "github:catppuccin/nix/release-26.11";

    isd.url = "github:isd-project/isd"; # Interactive SystemD TUI
    # superfile.url = "github:MHNightCat/superfile"; # Terminal File Manager
    # tsui.url = "github:guibou/tsui/fix_nix_run"; # Tailsccale TUI
    # nixcord = {
    #   url = "github:kaylorben/nixcord";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # }; # Discord Client
  };

  outputs = { self, unstable, nixpkgs, ... } @inputs:
    let
      stateVersion = "25.11";
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        system = system;
      };

      unstablePkgs = import unstable {
        config = {
          allowUnfree = true;
        };
        localSystem = { inherit system; };
      };
    in
    {
      formatter.${system} = pkgs.nixpkgs-fmt;
      nixosConfigurations = {
        ndo4 = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs unstablePkgs stateVersion;
          };
          modules = [
            ./hosts/ndo4/configuration.nix
            ./packages/protonvpn-wg-quick/default.nix
            inputs.nix-index-database.nixosModules.nix-index
            inputs.agenix.nixosModules.default
            inputs.catppuccin.nixosModules.catppuccin
          ];
        };
        ndo-gb = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs unstablePkgs stateVersion;
          };
          modules = [
            ./hosts/ndo-gb/configuration.nix
            ./packages/protonvpn-wg-quick/default.nix
            inputs.nix-index-database.nixosModules.nix-index
            inputs.agenix.nixosModules.default
            inputs.catppuccin.nixosModules.catppuccin
            inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x1-12th-gen
          ];
        };
        ndo2 = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs unstablePkgs stateVersion;
          };
          modules = [
            ./hosts/ndo2/configuration.nix
            inputs.nix-index-database.nixosModules.nix-index
            inputs.agenix.nixosModules.default
            inputs.catppuccin.nixosModules.catppuccin
          ];
        };
      };
    };
}
