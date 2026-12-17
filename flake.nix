{
  description = "Fightcade flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      fightcadePkg = pkgs.callPackage ./package.nix { };
    in
    {
      packages.x86_64-linux = {
        default = fightcadePkg;
        fightcade = fightcadePkg;
      };
    };
}
