{ ... }:

{
  # NetworkManager mengelola interface dan DHCP. Modulnya menetapkan
  # networking.useDHCP = false, jadi opsi itu tidak boleh disetel di host.
  networking.networkmanager.enable = true;

  # Server memakai kabel LAN dan tidak punya modem seluler. Modul NM
  # menyalakan ModemManager lewat mkDefault, jadi false di sini menang.
  networking.modemmanager.enable = false;
}
