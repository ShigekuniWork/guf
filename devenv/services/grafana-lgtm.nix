{ pkgs, ... }:
let
  compose = pkgs.writeText "grafana-lgtm.compose.json" (builtins.toJSON {
    name = "guf-lgtm";

    services = {
      lgtm = {
        image = "grafana/otel-lgtm:0.43.0@sha256:6e5adca86c16a083ab3b0b64a2b023e0edf2ab4aafd2135482fabc2e0e443de2";
        restart = "unless-stopped";
        depends_on = [ "dashboard-sync" ];
        ports = [
          "127.0.0.1:3000:3000"
          "127.0.0.1:4317:4317"
          "127.0.0.1:4318:4318"
        ];
        volumes = [ "lgtm-data:/data" "dashboards:/dashboards:ro" ];
        configs = [
          {
            source = "dashboard-provider";
            target = "/otel-lgtm/grafana/conf/provisioning/dashboards/guf-apps.yaml";
          }
        ];
      };

      dashboard-sync = {
        image = "python:3.13-alpine@sha256:b47659d21a60135f52f162f9a9234784dcef99bdbaf6cd57c8486bfd0eddb29d";
        restart = "unless-stopped";
        init = true;
        network_mode = "none";
        command = [ "python" "-u" "/dashboard-sync.py" ];
        configs = [ { source = "dashboard-sync"; target = "/dashboard-sync.py"; } ];
        volumes = [
          {
            type = "bind";
            source = "./apps";
            target = "/apps";
            read_only = true;
            bind.create_host_path = false;
          }
          "dashboards:/dashboards"
        ];
      };
    };

    configs = {
      dashboard-sync.file = "./devenv/services/grafana-lgtm-sync.py";
      dashboard-provider.content = builtins.toJSON {
        apiVersion = 1;
        providers = [
          {
            name = "GUF project dashboards";
            type = "file";
            disableDeletion = false;
            allowUiUpdates = false;
            # Poll so changes propagate through Docker Desktop bind mounts too.
            updateIntervalSeconds = 15;
            options = {
              path = "/dashboards";
              foldersFromFilesStructure = true;
            };
          }
        ];
      };
    };

    volumes = {
      dashboards = { };
      lgtm-data = { };
    };
  });
in
{
  packages = [
    (pkgs.writeShellScriptBin "grafana-lgtm" ''
      set -euo pipefail
      repo_root="$(${pkgs.gitMinimal}/bin/git rev-parse --show-toplevel)"
      exec docker compose --project-directory "$repo_root" --file ${compose} "$@"
    '')
  ];
}
