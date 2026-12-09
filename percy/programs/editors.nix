{pkgs, ...}: {
  home.packages = with pkgs; [
    micro
    gram
    nil
    nixd
    alejandra
    clang
    rustup
  ];
}
