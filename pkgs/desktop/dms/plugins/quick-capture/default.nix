{ lib, osConfig, pkgs, ... }:

lib.mkIf (osConfig.my.shell == "dms") {
  programs.dank-material-shell = {
    plugins.quickCapture.enable = true;
  };

  # Dependensi untuk Quick Capture plugin (rekam layar, OCR, QR, anotasi, dan ekspor)
  home.packages = with pkgs; [
    # Perekam layar (GPU hardware-accelerated + fallback CPU)
    gpu-screen-recorder
    wf-recorder

    # Image processing, OCR, QR, PDF & thumbnail
    imagemagick
    tesseract
    zbar
    img2pdf
    ffmpeg
  ];
}
