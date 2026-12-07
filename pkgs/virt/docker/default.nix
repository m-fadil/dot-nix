{ ... }:

{
  # "Docker" di sini = Podman. Jangan nyalakan virtualisation.docker:
  # modul podman menolaknya lewat assertion (socket bentrok).
  virtualisation.podman = {
    dockerCompat = true;
    dockerSocket.enable = true;
  };
}
