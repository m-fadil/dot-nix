# Gaming: Steam native dan Lutris Flatpak

## Pembagian tanggung jawab

Dengan `my.gaming = true;`:

- NixOS mengaktifkan Steam, Protontricks dari `pkgsUnstable`, dan GameMode.
- Home Manager menyediakan `~/.config/MangoHud/MangoHud.conf`, tanpa paket MangoHud native.
- Lutris, runner Wine/Proton, dan ekstensi MangoHud dikelola melalui Flatpak, terpisah dari rebuild dan rollback NixOS.
- Runtime Wine/Proton Lutris tetap dikelola di Flatpak, bukan melalui paket host. Protontricks beserta dependency-nya disediakan untuk prefix Steam. Profil tidak memasang UMU, Samba, ProtonUp-Qt, GOverlay, atau utilitas gaming native tambahan secara terpisah. `file`, `p7zip`, dan `unrar` tetap tersedia melalui modul shell umum.

Terapkan konfigurasi NixOS terlebih dahulu:

```sh
sudo nixos-rebuild switch --flake .#thinkpad
```

## Lutris dan MangoHud

Pasang per pengguna, tanpa `sudo`:

```sh
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub net.lutris.Lutris
```

Lutris yang terpasang saat penyesuaian ini menggunakan GNOME 49 dengan ekstensi Vulkan cabang `25.08`:

```sh
flatpak install --user flathub org.freedesktop.Platform.VulkanLayer.MangoHud//25.08
flatpak run net.lutris.Lutris
```

Saat runtime Lutris berganti, cocokkan cabang MangoHud dengan bagian `Extension org.freedesktop.Platform.VulkanLayer` pada metadata runtime, bukan nomor versi GNOME:

```sh
flatpak info --user --show-runtime net.lutris.Lutris
flatpak info --user --show-metadata org.gnome.Platform//49
```

Gunakan referensi runtime dari perintah pertama jika sudah berbeda dari contoh tersebut.

Tambahkan game melalui Lutris dan pilih runner Wine/Proton yang sesuai di pengaturan runner. Proton/GE-Proton adalah runner, bukan aplikasi Flatpak terpisah yang wajib dipasang. Gunakan pengelolaan runner Lutris; ProtonUp-Qt bukan bagian wajib profil ini.

Untuk memasang dependency Windows pada **prefix game Lutris**, pilih game lalu gunakan menu Winetricks milik Lutris. Paket Winetricks host tidak diperlukan untuk alur ini.

Aktifkan MangoHud dan GameMode melalui pengaturan game Lutris bila dibutuhkan. MangoHud tidak dipaksakan secara global. Manifest Lutris Flatpak menyediakan akses baca ke `~/.config/MangoHud`, sehingga konfigurasi dari Home Manager dapat digunakan oleh ekstensi tersebut.

## Steam

Jalankan game Steam menggunakan Proton yang dikelola Steam. Runner dan prefix Lutris tidak otomatis digunakan oleh Steam.

Protontricks sudah disediakan melalui modul Steam menggunakan `pkgsUnstable.protontricks`, mengikuti revisi `nix-unstable` di `flake.lock`. Gunakan `protontricks -l` untuk melihat game yang terdeteksi sebelum memasang dependency pada prefix game Steam. Protontricks tidak diperlukan untuk penggunaan Proton biasa. Jangan arahkan Wine dari Lutris ke prefix Steam sebagai pengganti otomatis: runner dan lingkungan eksekusinya dapat berbeda.

Port Remote Play, transfer game LAN, dan dedicated server tidak dibuka otomatis oleh profil ini.

## Batas pengelolaan

Menonaktifkan `my.gaming` menonaktifkan integrasi Nix dan konfigurasi overlay yang dikelolanya; aplikasi dan runner Flatpak yang dipasang manual tidak ikut dihapus. Driver grafis host tetap diperlukan.

Rujukan: [Lutris Flatpak](https://github.com/flathub/net.lutris.Lutris#readme).
