{ lib, osConfig, ... }:

{
  config = lib.mkIf osConfig.my.gaming {
    # Lutris, runner Wine/Proton, dan ekstensi MangoHud dikelola lewat Flatpak.
    # Simpan konfigurasi overlay tanpa memasang MangoHud native.
    xdg.configFile."MangoHud/MangoHud.conf".text = ''
      fps=1
      frametime=1
      cpu_stats=1
      gpu_stats=1
      ram=1
      vram=1
      cpu_temp=1
      gpu_temp=1
      position=top-right
      font_size=24
      background_alpha=0.4
    '';
  };
}
