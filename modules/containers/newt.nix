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
    image = "ghcr.io/fosrl/newt:1.22.2@sha256:811c1b8c383f344b60e9a264bcc4b087496de9b4a56637e7fc78e3b43c587f34";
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
