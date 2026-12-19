{
  flake.modules.nixos.base-zram = { ... }: {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
    };
  };
}
