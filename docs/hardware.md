# Hardware per Mesin

Satu-satunya berkas yang **wajib berbeda** untuk setiap mesin adalah
`hosts/<nama>/hardware-configuration.nix`. Sisanya bisa disalin.

## Mengambil konfigurasi asli

Saat instalasi (disk sudah dipartisi dan di-mount ke `/mnt`):

```bash
nixos-generate-config --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix ~/nixos/hosts/<nama>/
```

Mesin yang sudah berjalan, tanpa menyentuh `/etc/nixos`:

```bash
nixos-generate-config --show-hardware-config > ~/nixos/hosts/<nama>/hardware-configuration.nix
```

Repo ini berisi placeholder yang hanya cukup untuk eval. Tanda-tandanya:

```nix
device = "/dev/disk/by-label/NIXOS_SERVER";   # label fiktif
```

File baru harus di-`git add` sebelum `nixos-install --flake` atau
`nixos-rebuild --flake`, karena flake hanya menyalin file yang di-track git.
Tanpa itu, yang dievaluasi tetap placeholder.

Ganti dengan hasil generate; yang asli memakai UUID:

```nix
fileSystems."/" = {
  device = "/dev/disk/by-uuid/11111111-2222-3333-4444-555555555555";
  fsType = "ext4";
};
```

## Yang harus cocok dengan mesin

| Opsi | Sumber | Kalau salah |
|---|---|---|
| `fileSystems."/".device` | UUID/label disk | boot gagal, `stage-1` tidak menemukan root |
| `fileSystems."/boot".device` | partisi ESP | bootloader tidak terpasang |
| `swapDevices` | partisi/swapfile | tidak ada swap; aman diganti `zramSwap` |
| `boot.initrd.availableKernelModules` | driver controller disk/USB | root tidak terdeteksi di initrd |
| `boot.kernelModules` | mis. `kvm-intel`, `thinkpad_acpi` | fitur hardware mati |
| `hardware.cpu.intel.updateMicrocode` | CPU Intel | mikrokode tidak dimuat |
| `hardware.cpu.amd.updateMicrocode` | CPU AMD | idem |
| `nixpkgs.hostPlatform` | `x86_64-linux` / `aarch64-linux` | arsitektur salah |

## Bootloader

`hosts/server/configuration.nix` memakai systemd-boot (UEFI). Untuk mesin BIOS:

```nix
boot.loader.systemd-boot.enable = false;
boot.loader.efi.canTouchEfiVariables = false;
boot.loader.grub = {
  enable = true;
  device = "/dev/sda";   # disk, bukan partisi
};
```

Untuk VM atau firmware yang tidak mengizinkan penulisan variabel EFI:

```nix
boot.loader.efi.canTouchEfiVariables = false;
```

dan salin entri boot secara manual (`efibootmgr`) atau gunakan
`boot.loader.efi.efiSysMountPoint` bila ESP bukan `/boot`.

## Disk selain root

Partisi terpisah cukup dideklarasikan sebagai `fileSystems` tambahan:

```nix
fileSystems."/home" = {
  device = "/dev/disk/by-uuid/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee";
  fsType = "ext4";
};
```

Jangan menyalin UUID dari mesin lain. Cara memeriksa:

```bash
lsblk -o NAME,FSTYPE,UUID,LABEL,MOUNTPOINTS
blkid
```

## Swap

Server memakai `zramSwap.enable = true` (swap terkompresi di RAM, tanpa
partisi). Bila mesin sudah punya partisi swap dari hasil generate, keduanya
boleh hidup bersama; `zramSwap` berdiri sendiri dan tidak mengubah
`swapDevices`.

Hapus `swapDevices` hasil generate bila partisi swap tidak ada lagi. Bila
dibiarkan, `stage-1` menunggu device itu ±20 detik sebelum melanjutkan boot —
tidak fatal, tapi memperlambat setiap boot.

## Kernel

`hardware-configuration.nix` hasil generate biasanya sudah memuat
`boot.initrd.availableKernelModules` yang benar. Tambahan yang umum:

| Kebutuhan | Opsi |
|---|---|
| Virtualisasi | `boot.kernelModules = [ "kvm-intel" ]` atau `kvm-amd` |
| Suhu CPU | `boot.kernelModules = [ "coretemp" ]` |
| Laptop Lenovo | `boot.kernelModules = [ "thinkpad_acpi" ]` |
| WiFi tertentu | `hardware.enableRedistributableFirmware = true;` |

Bila ragu, biarkan hasil generate apa adanya — jangan menambah modul dengan
menebak.

## Menyalin host untuk mesin kedua

Yang **harus** diubah:

- `hardware-configuration.nix` → hasil generate mesin baru
- `networking.hostName`
- `system.stateVersion` → rilis saat mesin itu pertama diinstal
- entri `nixosConfigurations` di `flake.nix`

Yang **boleh** sama: user, paket, NetworkManager, Tailscale, Podman, locale.
