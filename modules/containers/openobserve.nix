{
  ...
}:

{
  users.groups.openobserve = {
    gid = 2008;
  };

  users.users = {
    openobserve = {
      uid = 2008;
      group = "openobserve";
      isSystemUser = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d /opt/openobserve 0750 openobserve openobserve"
    "d /opt/openobserve/data 0750 openobserve openobserve"
  ];

  virtualisation.oci-containers.containers.openobserve = {
    image = "public.ecr.aws/zinclabs/openobserve:v1.2.0-arm64-pi";
    user = "2008:2008";
    volumes = [
      "/opt/openobserve/data:/data"
    ];
    environment = {
      ZO_DATA_DIR = "/data";
      ZO_ROOT_USER_EMAIL = "test.test@test.com";
      ZO_ROOT_USER_PASSWORD = "Test123456789@";
    };
    networks = [
      "openobserve"
    ];
    autoStart = true;
  };
}