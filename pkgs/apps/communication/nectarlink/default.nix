{ inputs, lib, pkgs, ... }:

let
  # Flake upstream (pin di ../../../../flake.nix) membangun nectarlink-desktop +
  # CLI `nectarlink` dari source, lengkap dengan .desktop, metainfo, dan ikon.
  nectarlink = inputs.nectarlink.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  home.packages = [ nectarlink ];

  # install.sh upstream menulis ~/.local/share/Nectarlink/firewall_verified
  # setelah membuka port, karena Connection Doctor tidak bisa membaca aturan
  # firewall sendiri. Tanpa marker ini Settings terus melaporkan firewall
  # belum dibuka walau port sudah dibuka di ./nixos.nix.
  #
  # Lewat activation, bukan home.file: aplikasi boleh menulis ulang file ini,
  # sedangkan home.file akan jadi symlink read-only ke /nix/store.
  home.activation.nectarlinkFirewallMarker = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.local/share/Nectarlink"
    run sh -c 'printf "%s\n" 7718 > "$HOME/.local/share/Nectarlink/firewall_verified"'
  '';

  # Matikan self-update. updater.rs mendeteksi jenis instalasi: exe di
  # /opt/nectarlink atau ~/.local/share/nectarlink-app = tarball, selain itu
  # jatuh ke tarball juga. Untuk exe di /nix/store artinya update akan
  # mengekstrak tarball lalu menjalankan install.sh-nya sebagai user:
  # menaruh salinan kedua di ~/.local/share/nectarlink-app dan me-relaunch
  # salinan itu, di luar kontrol Nix.
  #
  # Settings ini milik aplikasi (file JSON di data dir), jadi jangan ditulis
  # penuh lewat home.file: field yang hilang membuat serde gagal parse dan
  # aplikasi mengganti file jadi .json.corrupt + kembali ke default. Yang
  # dilakukan di sini hanya membalik dua key pada file yang sudah ada.
  # Update tetap bisa dengan bump input `nectarlink` di flake.
  home.activation.nectarlinkNoSelfUpdate = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.local/share/Nectarlink/desktop-settings.json"
    if [ -f "$settings" ]; then
      tmp="$settings.hm.tmp"
      if ${pkgs.jq}/bin/jq '.autoUpdate = false | .installUpdates = false' "$settings" > "$tmp"; then
        chmod 600 "$tmp"
        mv -f "$tmp" "$settings"
      else
        rm -f "$tmp"
      fi
    fi
  '';
}
