{ inputs, pkgs, ... }:

{
  # Paket `herdr` (TUI) dari flake input; update lewat flake, bukan `herdr update`.
  home.packages = [
    inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.herdr
  ];
}
