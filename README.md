# NixOS Configuration - Categorized & Modular

Konfigurasi NixOS yang modular, dikategorikan secara fungsional untuk maintenance yang lebih mudah.

## 📁 Struktur Direktori

```
.
├── flake.nix                      # Entry point, definisi sistem
├── hosts/                         # Konfigurasi per-machine (NixOS)
│   └── thinkpad/
│       ├── configuration.nix      # Config utama untuk machine ini
│       └── hardware-configuration.nix
│
└── pkgs/                          # Modular configurations
    ├── system/                    # Core OS level configs
    ├── shell/                     # CLI, Zsh, Utilities
    ├── editors/                   # Editors & IDEs
    ├── dev/                       # Language runtimes & dev tools
    ├── apps/                      # GUI applications
    │   ├── browsers/
    │   ├── communication/
    │   ├── media/
    │   ├── productivity/
    │   └── networking/
    ├── desktop/                   # DE/WM config
    ├── hardware/                  # Device specific configs
    ├── virt/                      # Virtualisation & Containers
    ├── profiles/                  # Gaming, development, etc.
    └── users/                     # User-specific entry points
```

## 🎯 Mengapa Struktur Ini?

- **Terorganisir**: Semua aplikasi dikelompokkan berdasarkan fungsinya.
- **Granular**: Setiap aplikasi memiliki folder konfigurasinya sendiri di dalam kategori tersebut.
- **Skalabilitas**: Menambah paket baru semudah membuat folder di kategori yang tepat dan meng-import-nya di `pkgs/users/fadil.nix`.

## 🎛️ Knob Utama: opsi `my.*`

Tiga opsi ini dideklarasikan di `pkgs/system/desktop.nix` dan diset per-host di
`hosts/<nama>/configuration.nix`. Modul-modul DE mengecek nilainya lewat
`config.my.*` (level NixOS) atau `osConfig.my.*` (level Home Manager), jadi
semua modul selalu diimpor dan yang aktif ditentukan di sini — bukan dengan
menambah/menghapus baris import.

| Opsi | Nilai | Default | Arti |
|---|---|---|---|
| `my.desktop` | `hyprland` \| `plasma` \| `gnome` | `plasma` | Compositor/DE |
| `my.displayManager` | `sddm` \| `gdm` \| `none` | `sddm` | Login screen |
| `my.shell` | `dms` \| `noctalia` \| `none` | `none` | Bar, launcher, notifikasi |
| `my.gaming` | `true` \| `false` | `false` | Steam, gamemode, tooling Wine/Proton |

`my.shell` adalah sumbu **terpisah** dari `my.desktop`, karena hyprland hanya
compositor dan tidak bawa bar/launcher/notifikasi sendiri. Plasma dan GNOME
sudah punya, jadi `my.shell != "none"` dengan desktop selain hyprland ditolak
lewat assertion — bukan didiamkan, supaya salah ketik di `my.desktop` tidak
berujung sesi tanpa bar tanpa keterangan apa pun.

Contoh isi `hosts/thinkpad/configuration.nix`:

```nix
my.desktop = "hyprland";
my.displayManager = "sddm";
my.shell = "dms";        # ganti ke "noctalia" untuk tukar shell
my.gaming = false;
```

`my.gaming` menyalakan dua modul sekaligus — `pkgs/profiles/gaming/default.nix`
(paket & config user) dan `pkgs/profiles/gaming/nixos.nix` (`programs.steam` +
`programs.gamemode`) — karena Steam di level sistem tanpa tooling Wine/Proton di
level user, atau sebaliknya, cuma setengah jalan.

Yang dipusatkan (jangan diduplikasi di modul DE): display manager dan audio
stack di `pkgs/system/desktop.nix`, graphics/OpenGL di
`pkgs/hardware/laptop/default.nix`. `xdg.portal` hampir seluruhnya sudah
dikerjakan modul upstream masing-masing DE.

## 🛠️ Tips Maintenance

Untuk mengubah setting salah satu aplikasi, cukup cari kategorinya di `pkgs/`. Misalnya, konfigurasi `helix` ada di `pkgs/editors/helix/default.nix`.

Sebelum `nixos-rebuild switch`, biasakan `nixos-rebuild build --flake .#thinkpad`
lebih dulu. Workflow `.github/workflows/flake.yml` juga meng-eval config setiap
push, jadi kesalahan nama opsi dan assertion yang gagal ketahuan tanpa harus
membangun apa pun.

## 🔄 Sinkronisasi `dms/settings.nix` dari GUI

`pkgs/desktop/dms/settings.nix` di-generate dari state live DMS (v1.6.2+ cuma
menyimpan yang beda dari default). Kalau ada perubahan lewat GUI DMS yang mau
ikut ter-commit, jalankan (`dms.service` harus aktif):

```bash
dms ipc call settings dump > /tmp/settings-dump.json \
  && nix eval --impure --expr 'builtins.fromJSON (builtins.readFile /tmp/settings-dump.json)' \
     | nix run nixpkgs#nixfmt -- - \
     > /home/fadil/nixos/pkgs/desktop/dms/settings.nix
```

Review hasilnya sebelum commit (pastikan tidak ada data mesin-spesifik yang
tidak seharusnya ikut ter-track), lalu validasi dengan
`nixos-rebuild build --flake .#thinkpad`.
