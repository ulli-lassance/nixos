{ inputs, ... }:
{
  flake.modules.nixos.steam = { pkgs, ... }: {
    programs.steam = {
      enable = true;
      gamescopeSession.enable = false;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = [
        pkgs.proton-ge-bin
        (pkgs.callPackage (inputs.self.outPath + "/pkgs/xlm-rb") { })
      ];

      # XIVLauncher-RB is downloaded by XLM and uses Steam's FHS libraries.
      extraPackages = with pkgs; [
        gnutls
        icu
        libdecor
        libsecret
        libunwind
        libxkbcommon
        openssl
        sdl3
        wayland
        zstd
      ];

      package = pkgs.steam.override {
        extraPkgs =
          pkgs: with pkgs; [
          ];
      };
    };
  };
}
