{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../pkgs/virt/podman
    ../../pkgs/virt/docker
    ../../pkgs/system/locale.nix
    ../../pkgs/system/tailscale.nix
  ];

  networking.hostName = "server";
  system.stateVersion = "26.05";

  # UEFI. Untuk BIOS: boot.loader.grub = { enable = true; device = "/dev/sda"; };
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 5;
    efi.canTouchEfiVariables = true;
    timeout = 3;
  };

  networking.useDHCP = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
  };

  # Password auth aktif karena belum ada key. Akun fadil wajib punya
  # password (`passwd fadil`), kalau tidak semua login ditolak.
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = true;
    };
  };

  users.users.fadil = {
    isNormalUser = true;
    description = "Fadil";
    extraGroups = [ "wheel" ];
    shell = pkgs.zsh;
    # initialHashedPassword = "..."; # mkpasswd -m yescrypt
  };

  programs.zsh.enable = true;
  security.sudo.wheelNeedsPassword = true;

  # Tidak ada environment.systemPackages: core NixOS sudah cukup, sisanya
  # per-user lewat Home Manager.

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "fadil" ]; # akses substituter tanpa sudo
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  zramSwap.enable = true;
  documentation.nixos.enable = false;
}
