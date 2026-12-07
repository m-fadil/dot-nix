{ ... }:

{
  # `nix develop` per-project; paket dipasang oleh HM.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;
  };
}
