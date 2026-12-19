{
  flake.modules.nixos.containers =
    { config, ... }:
    let
      inherit (config.settings.containers) dataDirectory;
    in
    {
      systemd.tmpfiles.rules = [
        "d ${dataDirectory} 0755 ${config.settings.user.username} users -"

        "d ${dataDirectory}/torrents 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/torrents/movies 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/torrents/music 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/torrents/tv 0755 ${config.settings.user.username} users -"

        "d ${dataDirectory}/soulseek 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/soulseek/incomplete 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/soulseek/complete 0755 ${config.settings.user.username} users -"

        "d ${dataDirectory}/media 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/media/movies 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/media/music 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/media/tv 0755 ${config.settings.user.username} users -"
        "d ${dataDirectory}/media/manga 0755 ${config.settings.user.username} users -"
      ];
    };
}
