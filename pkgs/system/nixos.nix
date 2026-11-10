{ pkgs, ... }:

{
  # Enable flakes dan nix command
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    accept-flake-config = true;
    auto-optimise-store = true;

    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
    ];

    trusted-substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
    ];

    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  # Garbage collection otomatis
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Boot loader
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 5; # max 5 generasi di boot menu
    efi.canTouchEfiVariables = true;
    timeout = 3;
  };

  # Butuh tiga hal sekaligus untuk mengaktifkan:
  #   services.openssh = {
  #     enable = true;
  #     settings.PermitRootLogin = "no";
  #     settings.PasswordAuthentication = false;
  #   };
  #   users.users.fadil.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAA..." ]; -> users.nix
  #   networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ]; -> networking.nix
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "no";
    settings.PasswordAuthentication = true;
  };

  services.dbus.enable = true;

  # Kill process when poweroff
  systemd.services."user@".serviceConfig = {
    KillMode = "mixed";
    KillSignal = "SIGKILL";
    TimeoutStopSec = "10s";
  };

  # Fonts
  fonts = {
    packages = with pkgs; [
      dejavu_fonts
      noto-fonts
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      nerd-fonts.jetbrains-mono

      # Untuk Wine/Proton — banyak installer Windows mengasumsikan metrik
      # Arial/Times. Harus di sini, bukan home.packages, supaya fontconfig
      # sistem melihatnya.
      liberation_ttf
    ];

    fontconfig = {
      enable = true;

      defaultFonts = {
        serif = [ "Noto Serif" "DejaVu Serif" ];
        sansSerif = [ "Noto Sans" "DejaVu Sans" ];
        monospace = [ "JetBrainsMono Nerd Font Mono" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  # System packages (hanya yang benar-benar esensial di level sistem)
  environment.systemPackages = with pkgs; [
    git
    gparted
    # pinentry-curses
  ];

  # Allow unfree packages (jika diperlukan)
  nixpkgs.config.allowUnfree = true;

  # Enable nix-ld to run dynamically linked executables (required by Neovim's Mason, tree-sitter, etc.)
  programs.nix-ld.enable = true;

  # Enable AppImage support
  #
  # `appimage-run`'s default FHS sandbox hanya membawa gst-plugins-base/ugly —
  # cukup untuk AppImage pemutar media biasa, tapi AppImage yang menyertakan
  # binary WebRTC (mis. streamer game-cloud) butuh gst-plugins-bad (sumber
  # libgstwebrtc-1.0.so.0), gst-plugins-good, gst-libav, dan gst-vaapi supaya
  # decode hardware ikut memakai intel-media-driver dari
  # pkgs/hardware/laptop/default.nix (VAAPI driver terlihat lewat bind-mount
  # /run/opengl-driver yang sudah dilakukan appimage-run secara default).
  #
  # Beberapa AppImage (mis. OpenNOW-Qt) membundel libva.so miliknya sendiri
  # yang jauh lebih lama (VA-API 1.20) daripada intel-media-driver sistem
  # (26.1.6) yang cuma mengekspor entrypoint __vaDriverInit_1_23 — tidak ada
  # fallback ke versi lama. Akibatnya va_openDriver() gagal walau
  # LIBVA_DRIVERS_PATH sudah benar (dibuktikan lewat log: "has no function
  # __vaDriverInit_1_0"). Fix: paksa proses appimage-run memuat libva sistem
  # (2.23.0, VA-API 1.23, cocok dengan driver) lewat LD_LIBRARY_PATH.
  # Di-scope ke wrapper binary appimage-run saja (bukan
  # environment.sessionVariables) supaya AppImage lain yang membundel
  # library sendiri (openssl/ICU/dll) tidak ikut ke-shadow oleh /nix/store
  # secara global.
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.symlinkJoin {
      name = "appimage-run";
      meta.mainProgram = "appimage-run";
      paths = [
        (pkgs.appimage-run.override {
          extraPkgs = pkgs: with pkgs.gst_all_1; [
            gst-plugins-good
            gst-plugins-bad
            gst-libav
            gst-vaapi
          ];
        })
      ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/appimage-run \
          --set LIBVA_DRIVERS_PATH /run/opengl-driver/lib/dri \
          --prefix LD_LIBRARY_PATH : ${pkgs.libva.out}/lib
      '';
    };
  };
}
