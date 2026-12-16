{
  description = "Fightcade flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      # packages.x86_84-linux.default = pkgs.callPackage ./package.nix { };
			defaultPackage.x86_64-linux = pkgs.callPackage ./package.nix { };
    };
}
