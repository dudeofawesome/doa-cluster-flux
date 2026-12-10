{ config, pkgs, ... }:
let
  kubeContextOverlay = "${config.devenv.state}/kubeconfig-overlay";
in
{
  name = "doa-cluster-flux";

  packages = with pkgs; [
    actionlint
    kustomize
    fluxcd
    kubectl
    kubectx
    mosquitto
    renovate
  ];

  languages = {
    python = {
      enable = true;
      version = "3.13";
      poetry = {
        enable = true;
        package = pkgs.poetry;
        install.enable = true;
        activate.enable = true;
      };
    };
  };

  # ensure doa-cluster is selected
  env.KUBECONFIG = "${kubeContextOverlay}:${builtins.getEnv "HOME"}/.kube/config";
  enterShell = ''
    cat > "${kubeContextOverlay}" <<'EOF'
    apiVersion: v1
    kind: Config
    current-context: doa
    EOF
  '';
}
