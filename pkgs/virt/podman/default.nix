{ pkgs, ... }:

{
  virtualisation.podman = {
    enable = true;
    autoPrune.enable = true;
    autoPrune.dates = "weekly";
  };

  # Anggota grup podman bisa memakai socket sistem (setara root).
  users.users.fadil.extraGroups = [ "podman" ];

  environment.systemPackages = with pkgs; [ podman-compose ];
}
