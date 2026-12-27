{ config, ... }:
let
  inherit (config.flake.modules.nixos) ssh;
in
{
  flake.modules.nixos.sftp =
    { config, lib, ... }:
    let
      inherit (config.services) openssh;
    in
    {
      imports = [ ssh ];

      services.openssh = {
        allowSFTP = lib.mkDefault true;
        sftpServerExecutable = "internal-sftp";
      };

      services.avahi.extraServiceFiles.sftp =
        lib.mkIf
          (config.services.avahi.enable && openssh.enable && openssh.allowSFTP && openssh.ports != [ ])
          ''
            <?xml version="1.0" standalone="no"?>
            <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
            <service-group>
              <name replace-wildcards="yes">%h</name>
              <service>
                <type>_sftp-ssh._tcp</type>
                <port>${toString (lib.head openssh.ports)}</port>
              </service>
            </service-group>
          '';
    };
}
