{
  flake.modules.nixos.swayimg = { lib, pkgs, ... }: {
    environment.systemPackages = [ pkgs.swayimg ];

    hj.xdg.mime-apps.default-applications = lib.genAttrs [
      "image/jpeg"
      "image/png"
      "image/gif"
      "image/webp"
      "image/tiff"
      "image/bmp"
      "image/avif"
      "image/heif"
      "image/svg+xml"
      "image/x-icns"
    ] (_: "swayimg.desktop");

    hj.xdg.config.files."swayimg/init.lua".source = ./init.lua;
  };
}
