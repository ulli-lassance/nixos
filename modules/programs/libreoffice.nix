{
  flake.modules.nixos.libreoffice = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.libreoffice
      pkgs.hunspellDicts.en_US
      pkgs.hunspellDicts.pt_BR
    ];
  };
}
