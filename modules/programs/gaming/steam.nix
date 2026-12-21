{ inputs, ... }:
{
  flake.modules.nixos.steam =
    { pkgs, ... }:
    let
      chaoticPackages = inputs.chaotic.packages.${pkgs.stdenv.hostPlatform.system};
      protonGe = chaoticPackages.proton-ge-bin_edge;
      protonCachyos = chaoticPackages.proton-cachyos-bin_edge;
      # XIVLauncher-RB scans this directory inside the FHS, independently of Steam.
      compatToolsDir = "share/steam/compatibilitytools.d";
      compatToolsMountPoint = pkgs.writeTextDir "${compatToolsDir}/.keep" "";
      xivlauncherProtonTools = pkgs.runCommand "xivlauncher-proton-tools" { } ''
        mkdir -p "$out"
        ln -s ${protonGe.steamcompattool} "$out/GE-Proton-Nyx"
        ln -s ${protonCachyos.steamcompattool} "$out/Proton-CachyOS-Nyx"
      '';
    in
    {
      programs.steam = {
        enable = true;
        gamescopeSession.enable = false;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        extraCompatPackages = [
          protonGe
          protonCachyos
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
          compatToolsMountPoint
        ];

        # Give Steam, XLM, and games a fake home so they don't litter the real home
        # with ~/.steam, ~/.steampath, etc.:
        # https://github.com/ValveSoftware/steam-for-linux/issues/1890#issuecomment-2367103614
        package = pkgs.steam.override {
          extraPreBwrapCmds = ''
            mkdir -p "$HOME/.local/share/steam-home" || exit
            # The bind hides directories in the real home, including the caller's cwd.
            cd -- "$HOME" || exit
          '';
          extraBwrapArgs = [
            ''--bind "$HOME/.local/share/steam-home" "$HOME"''
            # Preserve the directory symlinks so UMU can resolve them to the store.
            "--ro-bind ${xivlauncherProtonTools} /usr/${compatToolsDir}"
            "--unsetenv XDG_CACHE_HOME"
            "--unsetenv XDG_CONFIG_HOME"
            "--unsetenv XDG_DATA_HOME"
            "--unsetenv XDG_STATE_HOME"
          ];
        };
      };
    };
}
