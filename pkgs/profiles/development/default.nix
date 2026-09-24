{ inputs, pkgs, pkgsUnstable, ... }:

{
  imports = [
    # Dev packages from categories
    ../../dev/git
    ../../dev/gh
    ../../shell/delta
    ../../dev/lazygit
    ../../dev/nodejs
    ../../dev/bun
    ../../dev/python3
    ../../dev/android-tools
    ../../dev/scrcpy
    ../../dev/bruno
    
    # Editors from categories
    ../../editors/neovim
    ../../editors/vscode

    # Virt tools
  ];
}
