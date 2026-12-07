{
  ...
}:

{
  mySystem.users = {
    dawid.enable = true;
    media.enable = true;
    longhorn.enable = true;
    immich.enable = true;
  };

  networking = {
    useDHCP = false;

    bridges.br0 = {
      interfaces = [ "eno1" ];
    };

    interfaces = {
      eno1.useDHCP = false;
      br0 = {
        useDHCP = true;
        macAddress = "54:9f:35:14:1d:30";
      };
    };
  };

  ########
  # Pool #
  ########

  # Unlock disk1
  environment.etc."crypttab".text = ''
    disk1 UUID=cc60fc5c-96d9-4dbe-bee4-8cc916609068 /run/secrets/keyfile luks,nofail,x-systemd.device-timeout=15s
  '';

  # Mount Btrfs
  fileSystems."/mnt/disks/disk1" = {
    device = "/dev/mapper/disk1";
    fsType = "btrfs";
    options = [
      "subvol=@data"
      "compress=zstd:3"
      "noatime"
      "nofail"
      "x-systemd.device-timeout=15s"
    ];
  };

  # Pool disks via mergerfs
  fileSystems."/mnt/pool" = {
    device = "/mnt/disks/disk*";
    fsType = "fuse.mergerfs";
    options = [
      "defaults"
      "allow_other"
      "use_ino"
      "cache.files=partial"
      "dropcacheonclose=true"
      "category.create=mfs"
      "moveonenospc=true"
      "minfreespace=20G"
      "fsname=mergerfs_pool"
      "nofail"
      "x-systemd.requires=/mnt/disks/disk1"
      "x-systemd.after=/mnt/disks/disk1"
    ];
  };

  # Monthly scrub
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/mnt/disks/disk1" ];
  };

  ##########
  # Shares #
  ##########

  # Open Firewall for smb
  networking.firewall = {
    allowedTCPPorts = [
      445
    ];
  };

  # Define 3 smb shares
  services.samba.settings = {
    media = {
      path = "/mnt/pool/media";
      browseable = "yes";
      "read only" = "yes";
      "guest ok" = "yes";
    };

    backups = {
      path = "/mnt/pool/backups";
      "read only" = "no";
      "guest ok" = "no";
      "valid users" = "longhorn";
      "hosts allow" = "192.168.178.4 192.168.178.5";
      "hosts deny" = "0.0.0.0/0";
    };

    immich = {
      path = "/mnt/pool/immich";
      "read only" = "no";
      "guest ok" = "no";
      "valid users" = "immich";
      "force user" = "immich";
      "force group" = "immich";
      "create mask" = "0664";
      "directory mask" = "0775";
      "hosts allow" = "192.168.178.4 192.168.178.5";
      "hosts deny" = "0.0.0.0/0";
    };
  };

  # Set mount dependency for smb service
  systemd.services.samba-smbd = {
    after = [ "mnt-pool.mount" ];
    requires = [ "mnt-pool.mount" ];
  };
}
