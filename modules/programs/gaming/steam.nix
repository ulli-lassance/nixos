{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.steam =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      packages = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
      proton = config.settings.proton;
    in
    {
      imports = [ nixos.proton ];

      programs.steam = {
        enable = true;
        gamescopeSession.enable = false;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;

        # Steam discovers tools through STEAM_EXTRA_COMPAT_TOOLS_PATHS.
        # XIVLauncher finds the same Proton builds via the mount inside Steam's FHS.
        extraCompatPackages = lib.attrValues proton.tools ++ [
          packages.xlm-rb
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
          proton.mountPoint
          packages.mangohud-configured
        ];

        # Give Steam, XLM, and games a fake home so they don't litter the real home
        # with ~/.steam, ~/.steampath, etc.:
        # https://github.com/ValveSoftware/steam-for-linux/issues/1890#issuecomment-2367103614
        package = pkgs.steam.override {
          extraEnv = {
            MANGOHUD = "1";
            MANGOHUD_CONFIGFILE = "${packages.mangohud-configured.configFile}";
            MESA_SHADER_CACHE_MAX_SIZE = "12G";
            __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
          };
          extraPreBwrapCmds = ''
            mkdir -p "$HOME/.local/var/steam-home" || exit
            # The bind hides directories in the real home, including the caller's cwd.
            cd -- "$HOME" || exit
          '';
          extraBwrapArgs = [
            ''--bind "$HOME/.local/var/steam-home" "$HOME"''
            proton.bwrapArg
            "--unsetenv XDG_CACHE_HOME"
            "--unsetenv XDG_CONFIG_HOME"
            "--unsetenv XDG_DATA_HOME"
            "--unsetenv XDG_STATE_HOME"
          ];
        };
      };
    };
}
