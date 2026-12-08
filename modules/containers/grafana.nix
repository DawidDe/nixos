{
  ...
}:


{
  users.groups.grafana = {
    gid = 2007;
  };

  users.users = {
    grafana = {
      uid = 2007;
      group = "grafana";
      isSystemUser = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d /opt/grafana 0750 grafana grafana"
    "d /opt/grafana/data 0750 grafana grafana"
  ];

  virtualisation.oci-containers.containers.grafana = {
    image = "docker.io/grafana/grafana:13.4.0-distroless-slim@sha256:0f5bd28fe40d19592a66e501317e5b542e8d73a93edb69f78e84127ffd991fcc";
    user = "2007:2007";
    volumes = [
      "/opt/grafana/data:/var/lib/grafana"
    ];
    environment = {
      GF_SERVER_ROOT_URL = "https://grafana.dawidde.de/";
    };
    networks = [
      "grafana"
    ];
    autoStart = true;
  };
}