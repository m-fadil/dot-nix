{ config, pkgs, ... }:

{
  # Phone sebagai keyboard/mouse. Modul NixOS membuat /dev/uinput dengan
  # MODE=0660 GROUP=uinput, jadi user harus masuk grup "uinput"
  # (lihat ../../system/users.nix). install.sh upstream pakai TAG+="uaccess";
  # hasilnya sama untuk user yang sedang login.
  hardware.uinput.enable = true;

  # Phone sebagai webcam. NectarLink mencari video device dengan label
  # "NectarLink Webcam"; opsi ini sama persis dengan yang ditulis
  # /etc/modprobe.d/nectarlink-vcam.conf oleh install.sh upstream.
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
  boot.extraModprobeConfig = ''
    options v4l2loopback exclusive_caps=1 card_label="NectarLink Webcam"
  '';

  # Port NectarLink, dibatasi ke LAN seperti install.sh upstream (bukan
  # allowedTCPPorts, yang membuka ke SEMUA interface termasuk tailscale0):
  #   7718  data/pairing, 53317 LocalSend, 5353/udp mDNS discovery.
  # Backend firewall repo ini iptables (networking.nftables.enable = false),
  # jadi pakai extraCommands yang disisipkan sebelum rule refuse terakhir.
  networking.firewall.extraCommands = ''
    for net in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16; do
      for port in 7718 53317; do
        iptables -w -A nixos-fw -s "$net" -p tcp --dport "$port" -j nixos-fw-accept
        iptables -w -A nixos-fw -s "$net" -p udp --dport "$port" -j nixos-fw-accept
      done
      iptables -w -A nixos-fw -s "$net" -p udp --dport 5353 -j nixos-fw-accept
    done
    for port in 7718 53317; do
      ip6tables -w -A nixos-fw -s fe80::/10 -p tcp --dport "$port" -j nixos-fw-accept
      ip6tables -w -A nixos-fw -s fe80::/10 -p udp --dport "$port" -j nixos-fw-accept
    done
    ip6tables -w -A nixos-fw -s fe80::/10 -p udp --dport 5353 -j nixos-fw-accept
  '';
}
