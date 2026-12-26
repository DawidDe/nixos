{
  ...
}:

{
  services.comin = {
    enable = true;
    repositorySubDir = "nixos";
    remotes = [
      {
        name = "origin";
        url = "https://github.com/dawidde/homelab.git";
        branches.main.name = "main";
      }
    ];
  };
}
