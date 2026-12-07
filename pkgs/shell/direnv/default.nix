{ ... }:

{
  # Muat environment `nix develop` per direktori.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;
  };
}
