{ pkgs, ... }:

{
  # brightnessctl 0.5.x mengatur backlight lewat API systemd-logind, jadi
  # tidak perlu udev rule atau grup "video" (modul NixOS-nya sudah dihapus).
  # Butuh sesi login lokal yang aktif, bukan SSH.
  home.packages = [ pkgs.brightnessctl ];
}
