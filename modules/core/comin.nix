{
  ...
}:

{
  services.comin = {
    enable = true;
    repositorySubdir = "nixos";
    remotes = [
      {
        name = "origin";
        url = "https://github.com/dawidde/homelab.git";
        branches.main.name = "main";
      }
    ];
  };
}
