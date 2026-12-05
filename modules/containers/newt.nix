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
    image = "ghcr.io/fosrl/newt:1.21.0@sha256:f73152e6397df90f399878ed980405e4c4d22cb69d241cb5fb14f8a3b129c84f";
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
