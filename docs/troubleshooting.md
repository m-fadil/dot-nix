# Troubleshooting

## Eval gagal

```bash
nix flake check --no-build
```

| Gejala | Penyebab umum |
|---|---|
| `error: flake '...' does not provide attribute` | nama host salah; cek `nixosConfigurations` di `flake.nix` |
| `The option '...' does not exist` | nama opsi salah atau modulnya tidak diimpor |
| `undefined variable 'pkgsUnstable'` | modul mengharapkan `specialArgs` yang tidak diberikan `mkSystem` |
| `infinite recursion` | dua modul saling mengimpor, atau membaca `config` di `imports` |
| `error: file '...' was not found` | path import salah setelah folder dipindah |

Host yang tidak di-commit bisa tidak terlihat flakes bila repo kotor. Tambahkan
ke git (`git add -N` untuk intent-to-add) lalu eval ulang. Warning
`Git tree is dirty` aman selama eval.

## Build gagal

| Gejala | Penyebab |
|---|---|
| `error: path '/nix/store/...' is not valid` | substituter mati; coba `nix build` ulang |
| `No space left on device` | `/nix` penuh; `sudo nix-collect-garbage -d` |
| assertion `dockerCompat` / `virtualisation.docker` | jangan nyalakan keduanya; pakai modul podman |
| `cannot build ... unfree` | tambahkan `nixpkgs.config.allowUnfree = true;` di host config |

Cek hasil build tanpa mengaktifkan:

```bash
nix build --no-link .#nixosConfigurations.<nama>.config.system.build.toplevel
```

## Boot gagal

### `stage-1` tidak menemukan root

UUID di `hardware-configuration.nix` tidak cocok dengan disk. Boot ke generasi
lama dari menu, lalu perbaiki:

```bash
lsblk -o NAME,FSTYPE,UUID,LABEL
```

`swapDevices` yang menunjuk partisi hilang memperlambat boot (±20 detik menunggu
device), bukan menggantung. Hapus entrinya atau ubah ke `zramSwap`.

### Bootloader tidak muncul

- BIOS dipasang dengan config UEFI → tidak ada entri. Gunakan GRUB
  (`boot.loader.grub.device`) atau boot ulang dengan UEFI.
- `efi.canTouchEfiVariables = true` di VM/firmware terkunci → gagal saat
  instalasi. Set `false` dan daftarkan entri manual.

### Rollback

```bash
sudo nixos-rebuild switch --rollback
```

Atau pilih generasi lama di menu boot (5 generasi terakhir tersimpan).

## SSH

| Gejala | Periksa |
|---|---|
| `Permission denied (publickey,password)` | password user kosong → `sudo passwd fadil` |
| `Connection refused` | `systemctl status sshd`; `allowedTCPPorts` tidak memuat 22 |
| `Connection timed out` | firewall jaringan/VPS, atau host tidak mendapat IP (`ip a`) |
| Login sebagai root ditolak | disengaja (`PermitRootLogin = "no"`) |

Debug dari console: `journalctl -u sshd -n 50`.

## Jaringan

| Gejala | Periksa |
|---|---|
| Tidak dapat IP | `nmcli device status`; state harus `connected`, bukan `unmanaged` |
| `unmanaged` | interface tidak cocok dengan profil NM; buat profil atau cek `networking.networkmanager.unmanaged` |
| Kabel tersambung tapi mati | `nmcli device show <if>`; cek `carrier`, `ip4.address` |
| Perubahan `nmcli` hilang setelah reboot | profil ad-hoc tersimpan di `/etc/NetworkManager/system-connections`; kalau perlu reproducible, deklarasikan di `ensureProfiles` |
| Eval error `networking.useDHCP` konflik | jangan set `useDHCP` di host saat NM aktif; modul NM sudah mematikannya |
| DNS tidak jalan | `resolvectl status`; NM harus memakai `dns=systemd-resolved` |
| Interface `unmanaged` setelah migrasi ke NM | buat profil NM atau daftar di `networking.networkmanager.unmanaged` |
| SSH putus saat switch dari dhcpcd ke NM | jalankan rebuild di `tmux`, atau dari mesin lain dengan `--target-host`; reboot mengembalikan generasi lama |

```bash
systemctl status NetworkManager
nmcli general status
nmcli connection show
journalctl -u NetworkManager -n 50
```

## Tailscale

| Gejala | Perbaikan |
|---|---|
| `tailscale status` → `Logged out` | `sudo tailscale up --accept-dns=true` |
| Tidak muncul di admin panel | login belum selesai; ulangi dan buka URL |
| MagicDNS tidak resolve | `resolvectl status tailscale0`; pastikan `services.resolved` aktif |
| DNS terganggu setelah tailscale | `sudo tailscale set --accept-dns=false` |
| Port tailnet tertutup | cek `networking.firewall.interfaces."tailscale0"` |

Tailscale bukan pengganti firewall: trafik dari tailnet tetap dianggap datang
dari interface `tailscale0`.

## Container

| Gejala | Penyebab |
|---|---|
| `Cannot connect to the Docker daemon` | API client butuh socket: `systemctl status podman.socket` |
| `permission denied` pada `/run/docker.sock` | user belum di grup `podman`; login ulang |
| Port tidak bisa diakses dari luar | bind ke `0.0.0.0`, bukan `127.0.0.1` |
| Port terbuka padahal firewall ketat | DNAT melewati INPUT; bind eksplisit |
| Container tidak resolve DNS | `sudo tailscale set --accept-dns=false` atau set `dns` di `/etc/resolv.conf` container |

## Home Manager

Home Manager di repo ini **embedded** ke sistem (`home-manager.useGlobalPkgs`),
bukan instalasi standalone, sehingga tidak ada perintah `home-manager` maupun
generasi Home Manager terpisah. Generasi, rollback, dan GC mengikuti profil
sistem:

```bash
sudo nixos-rebuild list-generations
sudo nixos-rebuild switch --rollback
```

Bila file dotfile bentrok, Home Manager membuat `*.backup`
(`home-manager.backupFileExtension = "backup"`). Hapus backup setelah yakin.

## Melaporkan masalah

Sertakan:

```bash
nixos-version
git -C ~/nixos rev-parse --short HEAD
nix flake metadata
journalctl -b -p warning
```

Jangan sertakan isi `secrets/` atau private key.
