{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../pkgs/virt/podman
    ../../pkgs/virt/docker
    ../../pkgs/system/locale.nix
    ../../pkgs/system/networkmanager.nix
    ../../pkgs/system/tailscale.nix
  ];

  networking.hostName = "server";
  system.stateVersion = "26.05";

  # UEFI. Untuk BIOS, matikan systemd-boot dan pakai
  # boot.loader.grub.device = "/dev/sda".
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 5;
    efi.canTouchEfiVariables = true;
    timeout = 3;
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
  };

  # Login memakai password karena belum ada key. Akun fadil tetap harus
  # punya password (`passwd fadil`); tanpa itu semua login ditolak.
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
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.zsh;
    # initialHashedPassword = "..."; # hash: mkpasswd -m yescrypt
  };

  programs.zsh.enable = true;
  security.sudo.wheelNeedsPassword = true;

  # Tanpa environment.systemPackages: paket per-user lewat Home Manager.

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "fadil" ]; # substituter tanpa sudo
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  zramSwap.enable = true;
  documentation.nixos.enable = false;
}
