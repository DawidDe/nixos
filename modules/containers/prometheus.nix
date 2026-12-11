{
  ...
}:


{
  users.groups.prometheus = {
    gid = 2006;
  };

  users.users = {
    prometheus = {
      uid = 2006;
      group = "prometheus";
      isSystemUser = true;
    };
  };

  virtualisation.oci-containers.containers.prometheus = {
    image = "ghcr.io/prometheus/prometheus:v3.17.0@sha256:0826cdba1ebc00f138d93be3bf591da851574527967f7cba7d4f7aa8ccb6488e";
    user = "2006:2006";
    volumes = [
      "prometheus_data:/prometheus"
    ];
    cmd = [
      "--config.file=/etc/prometheus/prometheus.yml"
      "--storage.tsdb.path=/prometheus"
      "--web.enable-remote-write-receiver"
    ];
    networks = [
      "prometheus"
    ];
    autoStart = true;
  };
}