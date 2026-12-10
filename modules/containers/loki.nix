{
  ...
}:


{
  users.groups.loki = {
    gid = 2008;
  };

  users.users = {
    loki = {
      uid = 2008;
      group = "loki";
      isSystemUser = true;
    };
  };

  virtualisation.oci-containers.containers.loki = {
    image = "docker.io/grafana/loki:3.7.11-arm64@sha256:a9d83124c7e145c5829ba41899ae369a1d311f65a6eb01f4b4f5a6a09b9c24dc";
    user = "2008:2008";
    volumes = [
      "loki_data:/loki"
    ];
    networks = [
      "loki"
    ];
    autoStart = true;
  };
}