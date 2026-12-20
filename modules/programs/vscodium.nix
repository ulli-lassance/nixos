{
  flake.modules.nixos.vscodium = { lib, pkgs, ... }: {
    environment.systemPackages = [ pkgs.vscodium ];

    hj.xdg.mime-apps.default-applications = lib.genAttrs [
      "text/plain"
      "text/markdown"
      "text/x-script.python"
      "text/x-python"
      "application/json"
      "application/x-shellscript"
    ] (_: "codium.desktop");
  };
}
