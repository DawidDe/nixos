{
  config,
  ...
}:

{
  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  networking.firewall.allowedUDPPorts = [
    21820
    51820
  ];

  users.groups.pangolin = {
    gid = 2000;
  };

  users.users = {
    pangolin = {
      uid = 2000;
      group = "pangolin";
      isSystemUser = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d /opt/pangolin                     0750 pangolin pangolin"
    "d /opt/pangolin/config              0750 pangolin pangolin"
    "d /opt/pangolin/config/db           0750 pangolin pangolin"
    "d /opt/pangolin/config/letsencrypt  0750 pangolin pangolin"
    "d /opt/pangolin/config/traefik      0750 pangolin pangolin"
    "d /opt/pangolin/config/traefik/logs 0750 pangolin pangolin"
    "d /opt/pangolin/config/traefik/plugins 0750 pangolin pangolin"
  ];

  sops.secrets = {
    pangolin-config = {
      sopsFile = ../../secrets/pangolin-config.yml;
      format = "yaml";
      key = "";
    };
    traefik-dynamic_config = {
      sopsFile = ../../secrets/traefik-dynamic_config.yml;
      format = "yaml";
      key = "";
    };
    traefik-traefik_config = {
      sopsFile = ../../secrets/traefik-traefik_config.yml;
      format = "yaml";
      key = "";
    };
  };

  systemd.services.pangolin-config = {
    description = "Initialize Pangolin configuration";

    wantedBy = [ "multi-user.target" ];
    after = [ "sops-nix.service" ];
    wants = [ "sops-nix.service" ];
    before = [
      "docker-pangolin.service"
      "docker-traefik.service"
    ];

    restartTriggers = [
      config.sops.secrets.pangolin-config.sopsFile
      config.sops.secrets.traefik-dynamic_config.sopsFile
      config.sops.secrets.traefik-traefik_config.sopsFile
    ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      install -o pangolin -g pangolin -m 0640 \
        ${config.sops.secrets.pangolin-config.path} \
        /opt/pangolin/config/config.yml

      install -o pangolin -g pangolin -m 0640 \
        ${config.sops.secrets.traefik-dynamic_config.path} \
        /opt/pangolin/config/traefik/dynamic_config.yml

      install -o pangolin -g pangolin -m 0640 \
        ${config.sops.secrets.traefik-traefik_config.path} \
        /opt/pangolin/config/traefik/traefik_config.yml
    '';
  };

  virtualisation.oci-containers.containers = {
    pangolin = {
      image = "ghcr.io/fosrl/pangolin:ee-1.28.3@sha256:be03171a2f79f0d925a389dd6169eb321fd99f3702d6b49c74f180253381ad82";
      user = "2000:2000";
      volumes = [
        "/opt/pangolin/config:/app/config"
      ];
      networks = [
        "pangolin"
      ];
      autoStart = true;
    };

    gerbil = {
      image = "ghcr.io/fosrl/gerbil:1.6.1@sha256:03f61662b13d711e2c5f54238deaafe898a718d72dcec38cf0041ad4b932d9d2";
      volumes = [
        "/opt/pangolin/config:/var/config"
      ];
      cmd = [
        "--reachableAt=http://gerbil:3004"
        "--generateAndSaveKeyTo=/var/config/key"
        "--remoteConfig=http://pangolin:3001/api/v1/"
      ];
      capabilities = {
        NET_ADMIN = true;
        SYS_MODULE = true;
      };
      ports = [
        "80:80"
        "443:443"
        "21820:21820/udp"
        "51820:51820/udp"
      ];
      networks = [
        "pangolin"
      ];
      dependsOn = [
        "pangolin"
      ];
      autoStart = true;
    };

    traefik = {
      image = "ghcr.io/traefik/traefik:v3.8.3@sha256:06107e29a84b949f5c194b49407c5d09370ebc7e43d4fb1ae2b4652231cf7fb7";
      user = "2000:2000";
      volumes = [
        "/opt/pangolin/config/traefik:/etc/traefik:ro"
        "/opt/pangolin/config/letsencrypt:/letsencrypt"
        "/opt/pangolin/config/traefik/logs:/var/log/traefik"
        "/opt/pangolin/config/traefik/plugins:/plugins-storage"
      ];
      cmd = [
        "--configFile=/etc/traefik/traefik_config.yml"
      ];
      extraOptions = [
        "--network=container:gerbil"
      ];
      dependsOn = [
        "pangolin"
      ];
      autoStart = true;
    };
  };
}
