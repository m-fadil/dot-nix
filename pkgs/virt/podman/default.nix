{ pkgs, ... }:

{
  virtualisation.podman = {
    enable = true;
    autoPrune.enable = true;
    autoPrune.dates = "weekly";
  };

  # Grup podman setara root lewat socket.
  users.users.fadil.extraGroups = [ "podman" ];

  environment.systemPackages = with pkgs; [ podman-compose ];
}
