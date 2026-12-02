{
  description = "Nix system configurations";

  inputs = {
    nixpkgs-unstable.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-darwin.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";
    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs =
    {
      self,
      nixpkgs-unstable,
      nixpkgs-darwin,
      darwin,
    }:
    let
      perSystem = nixpkgs-unstable.lib.genAttrs [
        "aarch64-darwin"
      ];

      defaults = {
        nix = {
          channel.enable = false;
          settings = {
            experimental-features = "nix-command flakes";
            sandbox = true;
          };
        };
        nixpkgs.overlays = [ self.overlays.default ];
        system.configurationRevision = self.rev or self.dirtyRev or null;
      };
    in
    {
      darwinConfigurations.franky = darwin.lib.darwinSystem {
        modules = [
          defaults
          ./franky.nix
        ];
      };

      overlays.default = final: _: {
        unstable = nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system};
      };

      formatter = perSystem (system: nixpkgs-unstable.legacyPackages.${system}.nixfmt-tree);
    };
}
