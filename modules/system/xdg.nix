{
  flake.modules.nixos.xdg =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.settings.user.username;
      home = config.users.users.${user}.home;

      dirOption =
        name:
        lib.mkOption {
          type = lib.types.nullOr (lib.types.coercedTo lib.types.path toString lib.types.str);
          default = "${home}/${name}";
          defaultText = lib.literalExpression ''"''${config.users.users.<user>.home}/${name}"'';
          description = "The XDG ${name} user directory.";
        };

      cfg = config.xdg.userDirs;

      # Exclude disabled user directories.
      dirs = lib.filterAttrs (_: v: v != null) {
        DESKTOP = cfg.desktop;
        DOCUMENTS = cfg.documents;
        DOWNLOAD = cfg.download;
        MUSIC = cfg.music;
        PICTURES = cfg.pictures;
        PROJECTS = cfg.projects;
        PUBLICSHARE = cfg.publicShare;
        TEMPLATES = cfg.templates;
        VIDEOS = cfg.videos;
      };

      # Quote and escape values for user-dirs.dirs.
      quote = value: ''"${lib.escape [ ''"'' "\\" "$" "`" ] value}"'';

      bindings = lib.mapAttrs' (key: value: lib.nameValuePair "XDG_${key}_DIR" (quote value)) dirs;
    in
    {
      options.xdg.userDirs = {
        desktop = dirOption "Desktop";
        documents = dirOption "Documents";
        download = dirOption "Downloads";
        music = dirOption "Music";
        pictures = dirOption "Pictures";
        projects = dirOption "Projects";
        publicShare = dirOption "Public";
        templates = dirOption "Templates";
        videos = dirOption "Videos";
      };

      config = {
        # Export XDG_{CACHE,CONFIG,DATA,STATE}_HOME.
        xdg.directories.enable = true;

        # Autostart desktop applications.
        xdg.autostart = {
          enable = true;
          install = true;
        };

        environment.systemPackages = with pkgs; [
          xdg-user-dirs
          xdg-utils
        ];

        assertions = [
          {
            assertion = lib.all (
              path:
              lib.hasPrefix "${home}/" path
              && lib.all (part: part != "" && part != "." && part != "..") (
                lib.splitString "/" (lib.removePrefix "${home}/" path)
              )
              && !lib.hasInfix "\n" path
              && !lib.hasInfix "\r" path
            ) (lib.attrValues dirs);

            message = "xdg.userDirs paths must be normalized absolute paths inside ${home}.";
          }
        ];

        # Create the XDG user directories.
        systemd.tmpfiles.rules = lib.mapAttrsToList (
          _: path: "d ${path} 0755 ${user} ${config.users.users.${user}.group} - -"
        ) dirs;

        hj.xdg.config.files = {
          # Disable automatic user directory updates.
          "user-dirs.conf".text = "enabled=False\n";

          # Generate the XDG user directory mappings.
          "user-dirs.dirs" = {
            generator = lib.generators.toKeyValue { };
            value = bindings;
          };
        };
      };
    };
}
