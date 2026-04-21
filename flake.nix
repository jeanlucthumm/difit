{
  description = "difit — local web viewer for git diffs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
    forAllSystems = f:
      nixpkgs.lib.genAttrs systems (system:
        f {
          inherit system;
          pkgs = nixpkgs.legacyPackages.${system};
        });
  in {
    packages = forAllSystems ({pkgs, ...}: {
      default = pkgs.callPackage ./nix/package.nix {src = self;};
    });

    devShells = forAllSystems ({pkgs, ...}: {
      default = pkgs.mkShell {
        packages = [
          pkgs.nodejs
          pkgs.pnpm_10
        ];
      };
    });

    overlays.default = _final: prev: {
      difit = prev.callPackage ./nix/package.nix {src = self;};
    };

    formatter = forAllSystems ({pkgs, ...}: pkgs.alejandra);
  };
}
