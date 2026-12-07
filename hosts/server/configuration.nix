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

  networking.hostName = "ideapad";
  system.stateVersion = "26.11";

  # UEFI. Untuk BIOS, matikan systemd-boot dan pakai
  # boot.loader.grub.device = "/dev/sda".
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 5;
    efi.canTouchEfiVariables = true;
    timeout = 3;
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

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

  programs.nix-ld.enable = true;
  programs.zsh.enable = true;
  security.sudo.wheelNeedsPassword = true;

  # Paket unfree (firmware, driver, aplikasi) butuh allowUnfree.
  nixpkgs.config.allowUnfree = true;

  # Tool admin minimum untuk root dan rescue TTY. Paket harian user tetap
  # lewat Home Manager.
  environment.systemPackages = with pkgs; [ vim git wget ];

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
