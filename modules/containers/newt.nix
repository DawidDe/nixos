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
    image = "ghcr.io/fosrl/newt:1.22.1@sha256:477f1929fc9e2c7180e776d16b0c6b69a6603e5fadf07035ff09e9fa69680a06";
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
