{
  config,
  ...
}:

{
  networking.firewall.allowedUDPPorts = [
    50180
  ];

  sops.secrets.omni-key = {
    sopsFile = ../../secrets/omni.asc;
    key = "";
  };

  sops.secrets.omni-config = {
    sopsFile = ../../secrets/omni.yaml;
    key = "";
  };

  systemd.tmpfiles.rules = [
    "d /opt/omni 0750 root root -"
    "d /opt/omni/sqlite 0750 root root -"
    "d /opt/omni/etcd 0700 root root -"
  ];

  virtualisation.oci-containers.containers.omni = {
    image = "ghcr.io/siderolabs/omni:v1.15.1@sha256:b2a2ce111a75663c37e64f2c2014f3885ce7bdcc7fce4935cb84aed03ebdf94d";
    extraOptions = [
      "--read-only"
      "--cap-drop=ALL"
      "--security-opt=no-new-privileges:true"
      "--tmpfs=/var/run:rw,noexec,nosuid,size=64m"
    ];
    capabilities = {
      NET_ADMIN = true;
    };
    volumes = [
      "${config.sops.secrets."omni-key".path}:/omni.asc:ro"
      "${config.sops.secrets."omni-config".path}:/config.yaml:ro"
      "/opt/omni/sqlite:/_out/sqlite:rw"
      "/opt/omni/etcd:/_out/etcd:rw"
    ];
    cmd = [
      "--config-path=/config.yaml"
    ];
    devices = [
      "/dev/net/tun:/dev/net/tun"
    ];
    ports = [
      "50180:50180/udp"
    ];
    networks = [
      "omni"
    ];
    autoStart = true;
  };
}
