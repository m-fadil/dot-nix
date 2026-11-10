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

Utilitas `usbutils`, `unrar`, dan `file` masing-masing memiliki modul
`pkgs/shell/<nama>/default.nix`, diimpor oleh `pkgs/users/fadil.nix`, dan
dipasang melalui Home Manager. Modulnya tidak digabung dengan `android-tools`
atau daftar paket inti sistem.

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
| `my.gaming` | `true` \| `false` | `false` | Steam, Protontricks unstable, GameMode, konfigurasi MangoHud |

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
my.gaming = true;
```

`my.gaming` mengontrol `pkgs/profiles/gaming/nixos.nix` (Steam,
Protontricks dari `pkgsUnstable` + GameMode) dan `pkgs/profiles/gaming/default.nix` (konfigurasi
MangoHud tanpa paket native). Keduanya sudah diimpor; profil aktif pada host
ThinkPad.

Lutris, runner Wine/Proton, dan ekstensi MangoHud dipasang melalui Flatpak,
bukan paket Nix. Runtime Wine/Proton untuk Lutris tidak dipasang native;
Protontricks beserta dependency-nya disediakan khusus untuk prefix Steam.
`file`, `p7zip`, dan `unrar` tetap tersedia lewat modul shell umum. Petunjuk pemasangan dan batas pengelolaannya ada di
[`pkgs/profiles/gaming/HOWTO.md`](pkgs/profiles/gaming/HOWTO.md).

Yang dipusatkan (jangan diduplikasi di modul DE): display manager dan audio
stack di `pkgs/system/desktop.nix`, graphics/OpenGL di
`pkgs/hardware/laptop/default.nix`. `xdg.portal` hampir seluruhnya sudah
dikerjakan modul upstream masing-masing DE.

## Flatpak

Flatpak diaktifkan di `hosts/thinkpad/configuration.nix` sebagai pelengkap Nix
untuk aplikasi GUI. Terapkan konfigurasi, lalu logout/login kembali:

```bash
sudo nixos-rebuild switch --flake .#thinkpad
```

Daftarkan Flathub sekali untuk pengguna saat ini, tanpa `sudo`:

```bash
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub <APP_ID>
```

Ganti `<APP_ID>` dengan ID aplikasi di Flathub. Aplikasi Flatpak yang dipasang
manual tidak dikelola oleh `flake.lock` atau rollback generasi NixOS.
Portal tetap mengikuti konfigurasi desktop yang aktif.

Zen Browser dikelola manual melalui Flathub, bukan melalui konfigurasi Nix.
Repositori ini tidak menyediakan modul maupun input flake untuk Zen Browser.

## 🛠️ Tips Maintenance

Untuk mengubah setting salah satu aplikasi, cukup cari kategorinya di `pkgs/`. Misalnya, konfigurasi `helix` ada di `pkgs/editors/helix/default.nix`.

Sebelum `nixos-rebuild switch`, biasakan `nixos-rebuild build --flake .#thinkpad`
lebih dulu. Workflow `.github/workflows/flake.yml` juga meng-eval config setiap
push, jadi kesalahan nama opsi dan assertion yang gagal ketahuan tanpa harus
membangun apa pun.

Skrip aktivasi memakai PATH terbatas. Untuk tool tambahan, gunakan path paket
absolut seperti `${pkgs.gnused}/bin/sed` pada aktivasi avatar di
`pkgs/system/users.nix`; memasang tool ke profil pengguna saja tidak cukup.

Wrapper `appimage-run` di `pkgs/system/nixos.nix` menetapkan
`meta.mainProgram = "appimage-run"` agar `lib.getExe` tidak menebak nama executable.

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
