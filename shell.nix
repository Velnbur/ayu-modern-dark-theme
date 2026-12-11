# Development shell: Emacs with the lint dependencies preinstalled, so
# `make ci' works offline.  Also used by flake.nix.
{ pkgs ? import <nixpkgs> { }, emacs ? pkgs.emacs }:

let
  emacsWithDeps = (pkgs.emacsPackagesFor emacs).emacsWithPackages
    (epkgs: [ epkgs.package-lint ]);
in
pkgs.mkShell {
  packages = [ emacsWithDeps pkgs.gnumake pkgs.nixpkgs-fmt ];
}
