# Installation

Prasyarat: repo sudah di-clone dan `nix flake check --no-build` hijau.
Ganti `<nama>` dengan nama host di `flake.nix` (mis. `server`).

## Instalasi fisik dari ISO

1. Boot ISO NixOS, sambungkan jaringan.
2. Partisi disk (`parted`, `gdisk`, atau `disko` bila dipakai).
3. Format dan mount:

   ```bash
   mkfs.ext4 -L NIXOS_SERVER /dev/nvme0n1p2
   mkfs.fat -F 32 -n BOOT /dev/nvme0n1p1
   mount /dev/disk/by-label/NIXOS_SERVER /mnt
   mkdir -p /mnt/boot
   mount /dev/disk/by-label/BOOT /mnt/boot
   ```

4. Generate hardware config dan salin ke repo:

   ```bash
   nixos-generate-config --root /mnt
   cp /mnt/etc/nixos/hardware-configuration.nix ~/nixos/hosts/<nama>/
   git -C ~/nixos add hosts/<nama>
   ```

   Langkah `git add` wajib: flake hanya menyalin file yang di-track git, jadi
   tanpa itu `nixos-install` tetap memakai placeholder.

5. Instal dari flake:

   ```bash
   sudo nixos-install --flake ~/nixos#<nama>
   ```

   `nixos-install` menanyakan password root di akhir. Untuk melewatinya:
   `--no-root-password` (login root tetap ditolak oleh `PermitRootLogin = "no"`).

   Bila repo tidak tersedia di ISO, salin dulu:

   ```bash
   sudo cp -r ~/nixos /mnt/etc/nixos-repo
   sudo nixos-install --flake /mnt/etc/nixos-repo#<nama>
   ```

6. Set password user sebelum reboot:

   ```bash
   sudo nixos-enter --root /mnt -c 'passwd fadil'
   ```

7. `reboot`.

`nixos-install --flake` **tidak** membaca `/etc/nixos/configuration.nix`.
Jangan menyalin `configuration.nix` hasil generate ke `/mnt/etc/nixos`; yang
dipakai hanya `hosts/<nama>/configuration.nix`.

## Instalasi VPS / remote

Repo ini belum punya konfigurasi disko, jadi `nixos-anywhere --flake` belum
bisa dipakai: perintah itu membangun `.system.build.diskoScript`, yang hanya ada
bila modul disko diimpor.

Jalur yang berlaku sekarang:

1. Boot ISO NixOS lewat console VPS (atau rescue mode), lalu ikuti langkah
   instalasi fisik di atas.
2. Bila VPS sudah menjalankan NixOS atau distro apa pun dengan Nix: clone repo
   di mesin target, lalu
   `sudo nixos-rebuild switch --flake .#<nama> --install-bootloader`.

Kalau nanti provisioning otomatis dibutuhkan, tambahkan input `disko` dan modul
disko di host, lalu `nixos-anywhere --flake .#<nama> root@<ip>`. Perlu diingat
`nixos-anywhere` memanggil `nixos-install --no-root-passwd`, jadi password user
harus diisi lewat `initialHashedPassword` sebelum reboot.

## Password awal user

Host `server` memakai `PasswordAuthentication = true`, tapi password user tidak
disimpan di repo. Tanpa langkah ini semua login ditolak walaupun `sshd` aktif.
Pilih salah satu:

**Setelah instalasi, dari console:**

```bash
sudo passwd fadil
```

**Saat masih di ISO, sebelum reboot** (langkah 6 di atas):

```bash
sudo nixos-enter --root /mnt -c 'passwd fadil'
```

**Reproducible, hash di repo** — tambahkan di host config:

```nix
users.users.fadil.initialHashedPassword = "$y$j9T$...";
```

Buat hash dengan:

```bash
nix run nixpkgs#mkpasswd -- -m yescrypt -s
```

`initialHashedPassword` hanya dipakai saat user pertama kali dibuat; perubahan
nilai setelahnya tidak mengganti password yang sudah ada. Ini juga satu-satunya
cara yang aman untuk `nixos-anywhere`, karena perintah itu memanggil
`nixos-install --no-root-passwd` dan tidak memberi kesempatan menjalankan
`passwd` sebelum reboot.

## Deploy update

### Di mesin target

```bash
cd ~/nixos
git pull
sudo nixos-rebuild switch --flake .#<nama>
```

### Dari mesin lain (build lokal, kirim closure)

```bash
sudo nixos-rebuild switch --flake .#<nama> \
  --target-host fadil@<host> \
  --sudo --ask-sudo-password
```

Build berjalan di mesin lokal, hasilnya dikirim ke target. Target tidak perlu
punya repo. `--sudo` membuat aktivasi di target memakai `sudo`;
`--ask-sudo-password` menanyakan password di awal (dibutuhkan karena
`security.sudo.wheelNeedsPassword = true`). Flag lama `--use-remote-sudo` masih
diterima tapi sudah deprecated.

## Verifikasi setelah instalasi

```bash
# di mesin target
nixos-version
hostname
systemctl --failed
nmcli device status         # interface dikelola NetworkManager
ssh fadil@localhost         # pastikan password auth jalan
sudo tailscale up --accept-dns=true
tailscale status
podman info                 # rootless, berjalan tanpa daemon
systemctl status podman.socket
docker --version            # binary Podman dengan nama docker
```

## Rollback

```bash
# ke generasi sebelumnya
sudo nixos-rebuild switch --rollback

# daftar generasi
sudo nixos-rebuild list-generations

# pilih generasi tertentu
sudo /nix/var/nix/profiles/system-<N>-link/bin/switch-to-configuration switch
```

Menu boot menyimpan 5 generasi terakhir (`systemd-boot.configurationLimit = 5`).
Generasi lama bisa dipilih dari menu bila sistem tidak mau boot.

## Ganti hostname atau stateVersion

- `networking.hostName` aman diubah kapan saja.
- `system.stateVersion` **jangan** diubah setelah instalasi. Nilainya menandai
  rilis asal data stateful. Mengubahnya bisa memicu migrasi database yang tidak
  diinginkan.

## Uninstall / pindah mesin

Repo tidak menyimpan state. Yang perlu dibawa saat pindah:

- `hosts/<nama>/hardware-configuration.nix` (sesuai mesin baru)
- isi `secrets/` bila ada (tidak di-commit)
- backup data di luar Nix: `/home`, `/var/lib/*` yang penting (database,
  container volume)
