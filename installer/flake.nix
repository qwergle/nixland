{
  description = "Installer ISO for bell and athena";

  # Same nixpkgs revision athena was built from on 2026-12-20.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/de52ceba598cb0d952d4f712aa23b8b0f3dff8b2";

  outputs =
    { self, nixpkgs }:
    {
      nixosConfigurations.installer-iso = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ ./installer.nix ];
      };
      packages.x86_64-linux.default =
        self.nixosConfigurations.installer-iso.config.system.build.isoImage;
    };
}
