{
  flake.modules.nixos.papers = { lib, pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      (papers.override {
        supportNautilus = false;
        withLibsecret = true;
      })
    ];

    hj.xdg.mime-apps.default-applications = lib.genAttrs [
      "application/pdf"
      "application/x-pdf"
      "image/vnd.djvu"
      "image/vnd.djvu+multipage"
    ] (_: "org.gnome.Papers.desktop");
  };
}
