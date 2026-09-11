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
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
