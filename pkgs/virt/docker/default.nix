{ ... }:

{
  # docker hanyalah nama lain untuk podman. Jangan aktifkan
  # virtualisation.docker: modul podman menolaknya karena socket bentrok.
  virtualisation.podman = {
    dockerCompat = true;
    dockerSocket.enable = true;
  };
}
