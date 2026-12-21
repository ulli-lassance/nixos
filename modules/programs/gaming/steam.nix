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
        bibata-cursors
        gnutls
        icu
        libdecor
        libsecret
        libunwind
        libxkbcommon
        openssl
        sdl3
        umu-launcher-unwrapped
        wayland
        zstd
      ];

      # Give Steam, XLM, and games a fake home so they don't litter the real home
      # with ~/.steam, ~/.steampath, etc.:
      # https://github.com/ValveSoftware/steam-for-linux/issues/1890#issuecomment-2367103614
      package = pkgs.steam.override {
        extraProfile = ''
          export XCURSOR_PATH="''${XCURSOR_PATH:+$XCURSOR_PATH:}/usr/share/icons"
        '';

        extraPreBwrapCmds = ''
          mkdir -p "$HOME/.local/share/steam-home" || exit
          # The bind hides directories in the real home, including the caller's cwd.
          cd -- "$HOME" || exit
        '';
        extraBwrapArgs = [
          ''--bind "$HOME/.local/share/steam-home" "$HOME"''
          # Steam's web UI can fall back to the default cursor despite XCURSOR_THEME.
          ''--ro-bind ${pkgs.bibata-cursors}/share/icons/Bibata-Modern-Ice "$HOME/.local/share/icons/default"''
          "--unsetenv XDG_CACHE_HOME"
          "--unsetenv XDG_CONFIG_HOME"
          "--unsetenv XDG_DATA_HOME"
          "--unsetenv XDG_STATE_HOME"
        ];
      };
    };
  };
}
