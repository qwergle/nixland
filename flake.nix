# the flake that configures the configurations
# also stolen from TLATER, with some minor adjustments
{
  description = "root configuration of The System";

  inputs = {
    # nixos related inputs
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unfree = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-stable.follows = "nixpkgs";
    };
    peerix = {
      url = "github:sophronesis/peerix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cachyos.url = "github:xddxdd/nix-cachyos-kernel";
    epic-games-launcher.url = "github:Hy4ri/epic-games-launcher-flake";

    # home-manager related inputs
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nurpkgs.url = "github:nix-community/NUR";
    nixpkgs.follows = "cachyos/nixpkgs";
  };

  outputs = {
    nixpkgs,
    ...
  } @ inputs: {
    # Every machine is modules/common.nix plus its own hosts/<name> folder.
    nixosConfigurations = nixpkgs.lib.genAttrs [ "athena" "bell" ] (host:
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/common.nix
          ./hosts/${host}
          { networking.hostName = host; }
        ];
        specialArgs.flake-inputs = inputs;
      });
  };
}
