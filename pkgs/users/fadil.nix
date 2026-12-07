{ ... }:

{
  imports = [
    ../system/home.nix

    ../shell/zsh
    ../shell/bat
    ../shell/eza
    ../shell/fd
    ../shell/ripgrep
    ../shell/fzf
    ../shell/tree
    ../shell/wget
    ../shell/curl
    ../shell/unzip
    ../shell/zip
    ../shell/p7zip
    ../shell/lsof
    ../shell/openssl
    ../shell/htop
    ../shell/jq
    ../shell/file
    ../shell/git
    ../shell/delta
    ../shell/tmux
    ../shell/zellij
    ../shell/direnv
    ../shell/brightnessctl

    ../dev/gh
    ../dev/lazygit
    ../dev/nodejs
    ../dev/bun
    ../dev/python3

    ../editors/neovim
    ../editors/vim
  ];

  programs.git.settings.user = {
    name = "Fadil";
    email = "fadhilaikhsani@yahoo.com";
  };
}
