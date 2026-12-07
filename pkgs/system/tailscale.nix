{ ... }:

{
  # systemd-resolved jadi pemilik /etc/resolv.conf; Tailscale memasang split
  # DNS per-link di tailscale0 selama accept-dns=true.
  services.resolved.enable = true;

  services.tailscale.enable = true;

  # SSH lewat tailnet. Port 22 publik tetap terbuka (lihat host config);
  # tutup setelah login tailnet terbukti jalan.
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ];
}
