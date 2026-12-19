{
  flake.modules.nixos.base-core = { lib, ... }: {
    documentation.nixos.enable = false;
    environment.defaultPackages = lib.mkForce [ ];
    programs.nano.enable = lib.mkForce false;
    programs.command-not-found.enable = false;
    system.tools.nixos-rebuild.enable = false;
  };
}
