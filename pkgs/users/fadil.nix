{ inputs, pkgs, ... }:

{
  imports = [
    # Core System/Home
    ../system/home.nix
    
    # Profiles
    ../desktop/gnome/default-home.nix
    ../desktop/hyprland/default-home.nix
    # Shell Wayland — keduanya diimpor, yang aktif dipilih lewat my.shell
    ../desktop/dms/default.nix
    ../desktop/noctalia/default.nix
    ../desktop/plasma/default-home.nix
    ../profiles/development
    ../profiles/gaming

    # GUI Apps (Categorized)
    ../apps/browsers/firefox
    ../apps/browsers/brave
    ../apps/communication/telegram-desktop
    ../apps/communication/vesktop
    ../apps/communication/nectarlink
    ../apps/media/vlc
    ../apps/media/obs-studio
    ../apps/media/spicetify
    # bitwarden-desktop depends on electron-39.8.10, which is insecure/EOL in nixpkgs 26.05
    # ../apps/productivity/bitwarden
    ../apps/productivity/obsidian
    ../apps/productivity/libreoffice

    # Editors
    # neovim, helix, vscode datang dari ../profiles/development
    ../editors/vim

    # Shell & CLI
    ../shell/zsh
    ../shell/fzf
    ../shell/bat
    ../shell/eza
    ../shell/ripgrep
    ../shell/fd
    ../shell/file
    ../shell/zellij
    ../shell/herdr
    ../shell/nload
    ../shell/wget
    ../shell/curl
    ../shell/htop
    ../shell/tree
    ../shell/unzip
    ../shell/zip
    ../shell/p7zip
    ../shell/unrar
    ../shell/usbutils
    ../shell/lsof
    ../shell/openssl

    # Dev tooling (git, gh, lazygit, delta, nodejs, python3, android-tools,
    # scrcpy, sourcegit, bruno, dbeaver) dimiliki ../profiles/development —
    # jangan didaftarkan ulang di sini.

    # Networking
    ../apps/networking/openvpn
  ];

  # Personal git config (specific to this user)
  programs.git = {
    settings = {
      user = {
        name = "Fadil";
        email = "fadhilaikhsani@yahoo.com";
      };
    };
  };
}
