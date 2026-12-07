{ ... }:

{
  # systemd-resolved mengelola /etc/resolv.conf. Tailscale menambahkan split
  # DNS di tailscale0 selama accept-dns=true.
  services.resolved.enable = true;

  services.tailscale.enable = true;

  # SSH lewat tailnet. Port 22 publik tetap dibuka host config; tutup setelah
  # akses tailnet terbukti.
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ];
}
