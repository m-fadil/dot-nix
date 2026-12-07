{ ... }:

{
  # Menyediakan alias ls/ll/la/lt.
  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    git = true;
    icons = "auto";
  };
}
