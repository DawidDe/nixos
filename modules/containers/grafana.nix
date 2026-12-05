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
    image = "docker.io/grafana/grafana:13.3.2-distroless-slim@sha256:1725b68be6b62d7e81c8bee7829b26775b74126647c3d1b19029add4050cb8c5";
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