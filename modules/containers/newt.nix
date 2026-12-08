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
    image = "ghcr.io/fosrl/newt:1.22.0@sha256:047ca00209592ea711a430c7858d8ef2164f3ccbb2edc8472e4a93abb0f188ca";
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
