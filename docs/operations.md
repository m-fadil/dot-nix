# Operations

Pemakaian harian host `server`. Ganti `<nama>` sesuai host.

## Akses

### SSH password

```bash
ssh fadil@<host>
```

`PermitRootLogin = "no"` — login root ditolak; gunakan `fadil` lalu `sudo`.

Bila login ditolak padahal password benar: user belum punya password. Set dari
console atau `nixos-enter` (lihat [installation.md](installation.md)).

### SSH key-only

Setelah key terbukti bisa dipakai:

```nix
# hosts/<nama>/configuration.nix
services.openssh.settings = {
  PasswordAuthentication = false;
  KbdInteractiveAuthentication = false;
};
users.users.fadil.openssh.authorizedKeys.keys = [
  "ssh-ed25519 AAAA... fadil@thinkpad"
];
```

Verifikasi tetap bisa login lewat sesi SSH yang masih terbuka sebelum menutup
yang lama.

### Tailscale

```bash
sudo tailscale up --accept-dns=true
tailscale status
tailscale ip -4
ssh fadil@server            # MagicDNS, dari perangkat yang sudah di tailnet
```

Login manual; tidak ada auth key di repo. State tersimpan di
`/var/lib/tailscale` dan bertahan setelah reboot.

`--accept-dns=true` membuat resolusi DNS mengikuti split-DNS tailnet. Bila
mengganggu (mis. container tidak bisa resolve), jalankan
`sudo tailscale set --accept-dns=false`.

Port 22 dibuka di `tailscale0` dan di semua interface. Untuk menutup SSH
publik, hapus `allowedTCPPorts = [ 22 ]` dari host config — akses tailnet tetap
jalan.

## Jaringan

Server memakai kabel LAN. Interface dikelola **NetworkManager**
(`pkgs/system/networkmanager.nix`), yang juga memegang DHCP. Modul NM memaksa
`networking.useDHCP = false`, jadi opsi itu tidak boleh disetel di host —
definisinya bentrok, bukan saling menimpa.

```bash
nmcli device status        # interface harus "connected", bukan "unmanaged"
nmcli connection show
nmtui                      # TUI untuk mengubah koneksi
```

DHCP kabel jalan otomatis lewat profil `Wired connection 1` yang dibuat NM saat
interface muncul. IP statis:

```bash
sudo nmcli connection modify "Wired connection 1" \
  ipv4.method manual \
  ipv4.addresses 192.168.1.10/24 \
  ipv4.gateway 192.168.1.1 \
  ipv4.dns "1.1.1.1 8.8.8.8"
sudo nmcli connection up "Wired connection 1"
```

Perubahan lewat `nmcli`/`nmtui` tersimpan di
`/etc/NetworkManager/system-connections` dan tidak ada di repo. Untuk yang
reproducible, deklarasikan profil di host config:

```nix
networking.networkmanager.ensureProfiles.profiles = {
  wired = {
    connection = { id = "wired"; type = "ethernet"; interface-name = "enp1s0"; };
    ipv4 = { method = "manual"; addresses = "192.168.1.10/24"; gateway = "192.168.1.1"; };
    ipv6 = { method = "auto"; };
  };
};
```

Tanpa adaptor WiFi, `wpa_supplicant.service` tetap ada karena modul NM
mengaktifkannya, tapi tidak melakukan apa pun. `ModemManager` dimatikan.

`/etc/resolv.conf` dimiliki `systemd-resolved`; NM memakai
`dns = "systemd-resolved"` (terlihat di `NetworkManager.conf`), dan Tailscale
memasang split DNS di `tailscale0`. Jangan menyalakan dnsmasq
`resolveLocalQueries` bersamaan.

### Migrasi dari generasi sebelum NetworkManager

Generasi lama memakai DHCP bawaan NixOS: unit yang berjalan `dhcpcd.service`
dan `resolvconf.service`, tanpa NM maupun resolved. Pada `nixos-rebuild switch`
ke generasi baru, `switch-to-configuration` menghentikan `dhcpcd`/`resolvconf`
lalu menyalakan `NetworkManager`/`systemd-resolved`.

Di mesin yang tersambung kabel, NM langsung meminta lease dan IP kembali dalam
hitungan detik. Yang perlu diperhatikan:

- Sesi SSH bisa putus saat IP dilepas sesaat. Jalankan rebuild di dalam `tmux`,
  atau dari mesin lain dengan `--target-host`.
- Kalau switch gagal, reboot kembali ke generasi lama (5 generasi terakhir
  tersimpan di menu boot).
- Setelah switch, pastikan `nmcli device status` menunjukkan `connected`.
  Kalau interface tertulis `unmanaged`, buat profil NM untuk interface itu.
- Rollback: `sudo nixos-rebuild switch --rollback`.

## Container

Podman adalah engine tunggal; `docker` adalah symlink ke binary Podman yang sama.

```bash
podman ps
podman run --rm -it alpine sh     # rootless, sebagai fadil
docker run --rm hello-world       # binary sama, tetap rootless
podman-compose up -d
```

Dua jalur akses yang perlu dibedakan:

| Jalur | Container berjalan sebagai | Socket |
|---|---|---|
| CLI `podman` / `docker` sebagai `fadil` | rootless (user namespace) | tidak dipakai |
| API client yang menunjuk `/run/docker.sock` | **rootful** (service sistem) | `podman.socket`, grup `podman` |

`/run/docker.sock` adalah socket Podman sistem dengan `SocketGroup = podman`.
Siapa pun di grup `podman` bisa mengontrol container rootful lewat socket itu —
setara akses root. CLI tanpa `--remote`/`DOCKER_HOST` tidak menyentuh socket
tersebut dan tetap rootless.

Jangan menyalakan `virtualisation.docker`; modul podman menolaknya lewat
assertion karena keduanya berebut socket.

### Port container dan firewall

`networking.firewall` hanya memfilter chain INPUT. DNAT container
(`-p 8000:8000`) melewati chain itu, jadi port terbuka di **semua** interface.
Batasi dengan bind eksplisit:

```bash
-p 127.0.0.1:8000:8000      # hanya lokal
-p 100.x.y.z:8000:8000      # hanya tailscale
```

Untuk membuka port host biasa (bukan container), tetap perlu
`networking.firewall.allowedTCPPorts`.

## Update

```bash
cd ~/nixos
git pull
nix flake check --no-build
sudo nixos-rebuild switch --flake .#<nama>
```

Naikkan input:

```bash
nix flake update                    # semua input
nix flake update nixpkgs            # satu input
```

`flake.lock` di-commit agar semua mesin memakai revisi yang sama; input yang
sudah dipin tidak berubah sampai `nix flake update` dijalankan manual.

## Penyimpanan

```bash
df -h /
sudo nix store gc                   # buang store yang tak dirujuk
sudo nix-collect-garbage -d         # + hapus generasi lama
sudo nixos-rebuild list-generations
```

GC otomatis mingguan aktif dengan `--delete-older-than 7d`. Setelah
`nix-collect-garbage -d`, rollback ke generasi lama tidak tersedia lagi.
`trusted-users = [ "fadil" ]` membuat user diperlakukan sebagai trusted oleh
daemon Nix (bisa memakai substituter dan mengubah setting lewat daemon);
perintah di atas tetap ditulis `sudo` agar tidak bergantung pada detail itu.

`/nix` adalah direktori terbesar. Batas aman: sisakan ≥10% disk agar
`nixos-rebuild` tidak gagal saat menulis closure baru.

## Layanan

```bash
systemctl status sshd
systemctl status tailscaled
systemctl status podman.socket
systemctl --failed
journalctl -u tailscaled -f
journalctl -u sshd -f
```

## User dan grup

| Grup | Akses |
|---|---|
| `wheel` | `sudo` (password diminta) |
| `podman` | kontrol container rootful lewat `/run/docker.sock` — setara root |

Menambah user baru = modul user baru di `pkgs/users/` + entri
`home-manager.users` lewat `mkSystem`, atau definisi `users.users.<nama>` di
host config untuk akun sistem.

## Log dan audit

```bash
journalctl -b -p warning      # peringatan boot ini
journalctl --since "1 hour ago"
last                          # riwayat login
```

## Yang tidak boleh

- Mengedit `/etc/nixos/configuration.nix` lalu berharap perubahan terpakai
  (rebuild memakai `--flake`).
- Mengubah `system.stateVersion` pada mesin yang sudah terinstal.
- Meng-commit `hardware-configuration.nix` placeholder ke mesin nyata.
- Menyalakan `virtualisation.docker` bersama modul podman.
- Menyalin UUID disk dari mesin lain.
