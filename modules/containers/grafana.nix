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
    image = "docker.io/grafana/grafana:13.4.1-distroless-slim@sha256:abde81c094a37378d47156f47adf24136474622a7797bf5a18bf4aaf9d1b40c2";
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