{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, devenv, flake-utils, ... }@inputs:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        mkShell = name: projectModules: devenv.lib.mkShell {
          inherit inputs pkgs;
          modules = [
            ./default.nix
            {
              _module.args.name = name;
              # Use the flake output so evaluation does not build target-platform inputs.
              task.package = pkgs.lib.getBin devenv.packages.${system}.devenv-tasks;
            }
          ] ++ projectModules;
        };
      in
      {
        devShells = builtins.mapAttrs mkShell {
          default = [ ];
          guf = [ ./apps/guf/devenv.nix ];
        };
      });
}
