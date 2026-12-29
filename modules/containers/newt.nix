{
  config,
  ...
}:

{
  sops.secrets."newt-env" = {
    sopsFile = ../../secrets/newt.env;
    format = "dotenv";
  };

  virtualisation.oci-containers.containers.newt = {
    image = "ghcr.io/fosrl/newt:1.23.0@sha256:15e689ad40b9cfea2794430303805b6019ffe946e8be836945b5adb5082dbc56";
    environment = {
      PANGOLIN_ENDPOINT = "https://pangolin.dawidde.de";
    };
    environmentFiles = [
      config.sops.secrets.newt-env.path
    ];
    networks = [
      "pangolin"
      "pocket-id"
      "openbao"
      "omni"
      "prometheus"
      "grafana"
      "loki"
      "supertokens_supertokens"
    ];
    autoStart = true;
  };
}
