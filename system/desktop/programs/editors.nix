{pkgs, ...}: {
  hjem.users.percy.packages = with pkgs; [
    micro
    gram
    nil
    nixd
    alejandra
    (rust-bin.stable.latest.default.override {targets = ["wasm32-wasip2"];})
  ];
}
