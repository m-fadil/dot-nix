{ lib, config, inputs, pkgs, pkgsUnstable, ... }:

{
  imports = [ inputs.silentSDDM.nixosModules.default ];

  config = lib.mkIf (config.my.desktop == "hyprland") {
    # Enable Hyprland
    programs = {
      hyprland = {
        enable = true;
        package = pkgs.hyprland;
        xwayland.enable = true;

        # uwsm mengikat Hyprland ke graphical-session-pre/graphical-session/
        # xdg-desktop-autostart.target. Jangan setel `programs.uwsm.package`
        # untuk menukar versinya — sesi hyprland-uwsm datang dari paket
        # pkgs.hyprland dan path uwsm di dalamnya sudah dibakar ke Exec=.
        withUWSM = true;
      };

      silentSDDM = {
        enable = config.my.displayManager == "sddm";
        theme = "silvia";
      };
    };

    # Nama sesi valid berasal dari providedSessions paket hyprland: "hyprland"
    # dan "hyprland-uwsm". sddm/gdm sendiri diatur di ../../system/desktop.nix.
    services.displayManager.defaultSession = "hyprland-uwsm";

    # Urutan preferensi backend portal. Sisanya sudah diurus programs.hyprland
    # lewat wayland-session.nix: xdg.portal.enable, extraPortals (termasuk
    # portal-gtk), configPackages, wlr.enable, dan security.polkit.enable.
    xdg.portal.config.common.default = [
      "hyprland"
      "gtk"
    ];

    # termfilechooser 1.4.0 mengabaikan opsi `filters` dari app dan tidak
    # pernah mengembalikan `current_filter` pada hasil SaveFile. WordCraft
    # 0.19.1 membatalkan save bila format tidak dilaporkan dan ekstensi file
    # sama dengan nama saran (mis. Document1.docx -> current_filter tidak ada).
    # Patch memetakan ekstensi file yang dipilih di yazi ke filter yang cocok
    # (hanya bila unik); hasil lain tetap persis seperti sebelumnya.
    nixpkgs.overlays = [
      (final: prev: {
        xdg-desktop-portal-termfilechooser =
          prev.xdg-desktop-portal-termfilechooser.overrideAttrs (old: {
            patches =
              (old.patches or [ ])
              ++ [ ./termfilechooser-current-filter.patch ];
          });
      })
    ];

    # Dialog FileChooser (upload/download) dijalankan lewat terminal:
    # termfilechooser memanggil kitty + yazi, lalu yazi mengembalikan pilihan
    # via --chooser-file. Config wrapper-nya di default-home.nix.
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
    xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" = [
      "termfilechooser"
    ];

    # Essential Wayland packages
    environment.systemPackages = with pkgs; [
      wayland
      wayland-protocols
      wayland-utils
      xdg-utils
      wl-clipboard
      papirus-icon-theme
      qt5.qtwayland
      qt6.qtwayland
      qt6.qtmultimedia
      kitty
      foot
      # 26.9.1: --chooser-file untuk termfilechooser + DnD (kitty >= 0.47.1).
      # yazi stabil 26.5.6 belum punya DnD.
      pkgsUnstable.yazi
      jq
      thunar
      imv
    ];

    # Session variables
    environment.sessionVariables = {
      MOZ_ENABLE_WAYLAND = "1";
      QT_QPA_PLATFORM = "wayland;xcb";
      GDK_BACKEND = "wayland,x11";
      NIXOS_OZONE_WL = "1";
      LIBVA_DRIVER_NAME = "iHD";
    };
  };
}
