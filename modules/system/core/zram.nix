{
  flake.modules.nixos.system-zram = { ... }: {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
    };

    systemd.oomd.enable = true;
  };
}
