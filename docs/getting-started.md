# Getting Started

## Model mental

Ada tiga lapisan, dan masing-masing punya pemilik yang jelas:

1. **Host** (`hosts/<nama>/`) — hal yang menempel pada mesin: hostname, disk,
   bootloader, port firewall, layanan sistem.
2. **User** (`pkgs/users/<user>.nix`) — hal yang menempel pada orang: shell,
   editor, paket CLI, konfigurasi git.
3. **Modul** (`pkgs/**/default.nix`) — potongan kecil yang diimpor oleh lapisan
   di atasnya. Satu folder = satu paket atau satu topik.

Modul tidak saling mengimpor sesama kategori. Entry user menggabungkan modul
per-user (`shell/`, `dev/`, `editors/`) plus `system/home.nix` yang menyetel
`home.stateVersion`; host menggabungkan modul sistem (`system/`, `virt/`).

## Alur evaluasi

```
flake.nix
  └─ mkSystem { hostname; username; home ? pkgs/users/<username>.nix }
       ├─ hosts/<hostname>/configuration.nix
       │    └─ imports: hardware-configuration.nix, pkgs/system/*, pkgs/virt/*
       └─ home-manager.users.<username> = pkgs/users/<username>.nix
            └─ imports: pkgs/{shell,dev,editors}/*
```

`system.stateVersion` dan `home.stateVersion` adalah versi rilis saat data
stateful (database, format konfigurasi) mulai dipakai. Nilai ini **tidak** ikut
naik saat update dan tidak boleh diubah tanpa membaca catatan rilis.

## Menambah paket

```bash
mkdir -p pkgs/shell/ncdu
```

```nix
# pkgs/shell/ncdu/default.nix
{ pkgs, ... }:
{
  home.packages = [ pkgs.ncdu ];
}
```

Lalu satu baris di `pkgs/users/<user>.nix`:

```nix
imports = [
  ...
  ../shell/ncdu
];
```

Konvensi yang dipakai repo ini:

- Paket tanpa konfigurasi → `home.packages = [ pkgs.<nama> ];`
- Paket dengan konfigurasi → gunakan modul Home Manager
  (`programs.<nama>.enable = true;`), misalnya `bat`, `eza`, `fzf`, `direnv`.
- Kategori: `shell/` (CLI umum), `dev/` (toolchain), `editors/`, `virt/`.
  Modul sistem (`locale`, `networkmanager`, `tailscale`, container) masuk
  `system/` atau `virt/` dan diimpor dari host. Pengecualian: `system/home.nix`
  diimpor oleh entry user karena menetapkan `home.stateVersion`.

## Menambah host

1. Buat folder `hosts/<nama>/`.
2. Salin `configuration.nix` dari host yang paling mirip.
3. Ganti `networking.hostName` dan sesuaikan bootloader/port.
4. Isi `hardware-configuration.nix` dari hasil scan mesin (lihat
   [hardware.md](hardware.md)).
5. Daftarkan di `flake.nix`:

```nix
nixosConfigurations = {
  server = mkSystem { hostname = "server"; username = "fadil"; };
  lab = mkSystem { hostname = "lab"; username = "fadil"; };
};
```

6. Verifikasi:

```bash
git add hosts/lab             # flake hanya melihat file yang di-track git
nix flake check --no-build
nix eval --raw .#nixosConfigurations.lab.config.system.build.toplevel.drvPath
```

File baru yang belum di-`git add` tidak terlihat flake meski ada di disk.

## Mengganti entry Home Manager

Default `mkSystem` memakai `pkgs/users/<username>.nix`. Untuk mesin yang butuh
set paket berbeda (mis. tanpa toolchain bahasa):

```nix
lab = mkSystem {
  hostname = "lab";
  username = "fadil";
  home = ./pkgs/users/fadil-minimal.nix;
};
```

## Perintah yang sering dipakai

```bash
nix flake check --no-build                    # eval semua host, cepat
nix flake update                              # naikkan semua input
nix flake update nixpkgs                      # naikkan satu input
nix build --no-link .#nixosConfigurations.<host>.config.system.build.toplevel
sudo nixos-rebuild switch --flake .#<host>    # terapkan
sudo nixos-rebuild switch --rollback          # kembali ke generasi sebelumnya
```

Lihat [installation.md](installation.md) untuk deploy ke mesin lain dan
[operations.md](operations.md) untuk pemakaian harian di server.
