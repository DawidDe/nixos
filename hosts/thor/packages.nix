{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    nano
    htop
    mergerfs
    mergerfs-tools
    screen
    jdk25
  ];
}
