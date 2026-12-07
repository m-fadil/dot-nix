# NixOS Configuration

Konfigurasi NixOS berbasis flake untuk beberapa mesin (`hosts/`), dengan paket
per-user dikelola Home Manager. Saat ini berisi satu host headless:
**server** (TTY-only, tanpa desktop).

## Isi cepat

| Berkas | Fungsi |
|---|---|
| `flake.nix` | input nixpkgs + home-manager, helper `mkSystem`, daftar host |
| `flake.lock` | pin revisi nixpkgs dan home-manager |
| `hosts/<nama>/configuration.nix` | konfigurasi tingkat sistem untuk satu mesin |
| `hosts/<nama>/hardware-configuration.nix` | hasil scan mesin (disk, kernel module) |
| `pkgs/users/<user>.nix` | entry Home Manager: paket & dotfile milik user |
| `pkgs/shell/<paket>/` | satu direktori per paket CLI |
| `pkgs/dev/<paket>/` | tool development |
| `pkgs/editors/<paket>/` | editor |
| `pkgs/virt/<engine>/` | container/virtualisasi |
| `pkgs/system/` | modul lintas host (home, locale, networkmanager, tailscale) |

Modul paket per-user di `pkgs/{shell,dev,editors}/` diimpor ke
`pkgs/users/<user>.nix`. Modul sistem di `pkgs/system/` dan `pkgs/virt/`
diimpor dari `hosts/<nama>/configuration.nix`. Menambah paket = membuat folder
baru di kategori yang tepat lalu menambahkan satu baris import.

## Prasyarat

Nix dengan flake aktif. Cek:

```bash
nix --version
nix eval --raw nixpkgs#hello.name   # memastikan flake + substituter jalan
```

Bila `experimental-features` belum aktif, tambahkan di config NixOS:

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

## Mulai cepat

```bash
git clone <repo-url> ~/nixos
cd ~/nixos

nix flake check --no-build          # eval seluruh host
nix build --no-link .#nixosConfigurations.server.config.system.build.toplevel
```

Build pertama mengunduh nixpkgs; perkirakan beberapa GB di `/nix`.

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [docs/getting-started.md](docs/getting-started.md) | orientasi struktur, cara menambah host dan paket |
| [docs/hardware.md](docs/hardware.md) | mencocokkan hardware per mesin, bootloader, disk |
| [docs/installation.md](docs/installation.md) | instalasi fisik, VPS, deploy update, rollback |
| [docs/operations.md](docs/operations.md) | SSH, Tailscale, Podman/Docker, GC, update flake |
| [docs/troubleshooting.md](docs/troubleshooting.md) | kegagalan eval, build, login, jaringan |

`/etc/nixos/configuration.nix` **tidak dipakai** selama rebuild memakai
`--flake`; jangan mengeditnya sebagai sumber kebenaran.

## Login pertama

Password user tidak disimpan di repo. Set sebelum login SSH:

```bash
# dari console, setelah boot
sudo passwd fadil
```

Atau isi `users.users.fadil.initialHashedPassword` di host config
(`nix run nixpkgs#mkpasswd -- -m yescrypt -s`). Tanpa password, semua login
ditolak meskipun `sshd` aktif. Detail: [docs/installation.md](docs/installation.md).

## Host yang tersedia

| Host | Fungsi | User |
|---|---|---|
| `server` | headless TTY, NetworkManager, Podman, Tailscale | `fadil` |
