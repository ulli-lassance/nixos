{ inputs, ... }:
{
  flake.modules.nixos.steam =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        ./_mangohud.nix
        ./_proton.nix
      ];

      programs.steam = {
        enable = true;
        gamescopeSession.enable = false;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        extraCompatPackages = lib.attrValues config.settings.proton.tools ++ [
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
          umu-launcher-unwrapped
          config.settings.proton.mountPoint
          config.settings.mangohud.package
        ];

        # Give Steam, XLM, and games a fake home so they don't litter the real home
        # with ~/.steam, ~/.steampath, etc.:
        # https://github.com/ValveSoftware/steam-for-linux/issues/1890#issuecomment-2367103614
        package = pkgs.steam.override {
          extraEnv = {
            MANGOHUD = "1";
            MANGOHUD_CONFIGFILE = "${config.settings.mangohud.package.configFile}";
            MESA_SHADER_CACHE_MAX_SIZE = "12G";
            __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
          };
          extraPreBwrapCmds = ''
            steamCacheDir="''${XDG_CACHE_HOME:-$HOME/.cache}/steam"
            mkdir -p "$HOME/.local/var/steam-home" "$steamCacheDir" || exit
            # The bind hides directories in the real home, including the caller's cwd.
            cd -- "$HOME" || exit
          '';
          extraBwrapArgs = [
            ''--bind "$HOME/.local/var/steam-home" "$HOME"''
            ''--bind "$steamCacheDir" "$HOME/.cache"''
            config.settings.proton.bwrapArg
            "--unsetenv XDG_CACHE_HOME"
            "--unsetenv XDG_CONFIG_HOME"
            "--unsetenv XDG_DATA_HOME"
            "--unsetenv XDG_STATE_HOME"
          ];
        };
      };
    };
}
