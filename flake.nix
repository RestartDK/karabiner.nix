{
  description = "Karabiner-Elements rules, presets and Home Manager profiles";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      lib = import ./lib { inherit (nixpkgs) lib; };
      homeManagerModules.default = import ./modules/home-manager.nix;
      formatter = nixpkgs.lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
      packages = nixpkgs.lib.genAttrs systems (system: {
        default = nixpkgs.legacyPackages.${system}.callPackage ./modules/package.nix { };
      });
      checks = nixpkgs.lib.genAttrs systems (
        system:
        import ./tests/checks.nix {
          pkgs = nixpkgs.legacyPackages.${system};
          src = self.outPath;
          k = self.lib;
        }
      );
    };
}
