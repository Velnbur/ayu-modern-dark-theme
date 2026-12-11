{
  description = "ayu-modern-dark: a modern take on the ayu dark theme for Emacs";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems
        (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = import ./shell.nix { inherit pkgs; };
      });

      packages = forAllSystems (pkgs: {
        default = pkgs.emacsPackages.trivialBuild {
          pname = "ayu-modern-dark-theme";
          version = "0.1.0";
          src = ./ayu-modern-dark-theme.el;
        };
      });

      # `nix flake check' runs the same lint/compile/test as CI, offline.
      checks = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          name = "ayu-modern-dark-theme-checks";
          src = self;
          nativeBuildInputs =
            (import ./shell.nix { inherit pkgs; emacs = pkgs.emacs-nox; }).nativeBuildInputs;
          dontConfigure = true;
          buildPhase = "HOME=$TMPDIR make ci";
          installPhase = "touch $out";
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixpkgs-fmt);
    };
}
