{ pkgs, lib, ... }:

{
  # User configuration
  users.users.fadil = {
    isNormalUser = true;
    description = "Fadil";
    extraGroups = [
      "wheel"           # sudo access
      "networkmanager"  # network management
      "video"           # video devices
      "render"          # GPU render nodes (/dev/dri/renderD*)
      "audio"           # audio devices
      "docker"
      # "libvirtd"       # kelola VM qemu/kvm tanpa root
      "dialout"
      "plugdev"
      "uinput"          # /dev/uinput untuk NectarLink (phone as keyboard/mouse)
    ];
    shell = pkgs.zsh;

    # Password saat ini diset manual lewat `passwd`; hash-nya hidup di
    # /etc/shadow dan TIDAK ada di repo ini. Tanpa baris di bawah, install
    # baru akan membuat akun terkunci ("!" di /etc/shadow) — tidak ada
    # prompt password saat first boot.
    #
    # initialHashedPassword hanya dipakai saat user belum ada di /etc/passwd.
    # Di mesin yang sudah jalan baris ini diabaikan total, termasuk kalau
    # hash-nya diganti. Gunakan `hashedPassword` (bukan initial-) hanya jika
    # ingin repo yang menang atas `passwd` setiap rebuild.
    #
    # Generate: mkpasswd -m yescrypt
    # Initial password: Ping@123
    initialHashedPassword = "$y$j9T$EI/43KLlhHXF9O1bymHft1$nR2OXeLsAt/Cea4UMK0WXwyDQLBkbh9lmLYfCzkPkB6";
  };

  users.groups.plugdev = { };

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", MODE="0660", GROUP="plugdev", TAG+="uaccess"
  '';

  # Sudo dengan password untuk wheel group
  security.sudo.wheelNeedsPassword = true;

  # Foto profil (avatar login/SDDM/Plasma User Settings) via AccountsService.
  # Gambar disimpan di repo supaya reproducible; disalin ke /var/lib saat
  # activation karena AccountsService selalu baca dari path itu, tidak bisa
  # dikonfigurasi lewat opsi module.
  services.accounts-daemon.enable = true;

  system.activationScripts.fadilAvatar = lib.stringAfter [ "users" ] ''
    mkdir -p /var/lib/AccountsService/icons /var/lib/AccountsService/users
    install -m 0644 ${./assets/fadil-avatar.png} /var/lib/AccountsService/icons/fadil

    userIni=/var/lib/AccountsService/users/fadil
    if [ -f "$userIni" ] && grep -q '^Icon=' "$userIni"; then
      ${pkgs.gnused}/bin/sed -i 's#^Icon=.*#Icon=/var/lib/AccountsService/icons/fadil#' "$userIni"
    elif [ -f "$userIni" ]; then
      ${pkgs.gnused}/bin/sed -i '/^\[User\]/a Icon=/var/lib/AccountsService/icons/fadil' "$userIni"
    else
      cat > "$userIni" <<'EOF'
[User]
Icon=/var/lib/AccountsService/icons/fadil
SystemAccount=false
EOF
    fi
  '';
}
