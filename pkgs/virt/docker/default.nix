{ config, pkgsUnstable, ... }:

let
  userHome = config.users.users.fadil.home or "/home/fadil";
in
{
  virtualisation.docker = {
    enable = true;
    package = pkgsUnstable.docker;
    autoPrune.enable = false;

    daemon.settings = {
      "data-root" = "${userHome}/.local/share/docker";
      "log-driver" = "local";

      # Tanpa override `dns`: container mewarisi resolver host
      # (systemd-resolved + split DNS tailscale0 dari Tailscale).
      # dns = [
      #   "1.1.1.1"
      #   "8.8.8.8"
      # ];
    };
  };
}
