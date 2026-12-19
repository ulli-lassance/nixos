{
  flake.modules.nixos.graphics-intel = { pkgs, ... }: {
    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
        intel-compute-runtime
        vpl-gpu-rt
      ];
    };

    environment.systemPackages = with pkgs; [
      nvtop
      intel-gpu-tools
    ];
  };
}
