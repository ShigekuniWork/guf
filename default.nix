{ pkgs, ... }:
{
  imports = [ ./devenv/services/grafana-lgtm.nix ];

  packages = [
    pkgs.bazel_9
    (pkgs.callPackage ./devenv/packages/bazel-diff.nix { })
    pkgs.just
    pkgs.pnpm
  ];
}
