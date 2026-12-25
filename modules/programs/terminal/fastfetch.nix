{
  flake.modules.nixos.fastfetch =
    { pkgs, ... }:
    let
      custom = format: {
        type = "custom";
        inherit format;
      };
      row = type: key: {
        inherit type key;
        keyColor = "blue";
      };
    in
    {
      environment.systemPackages = [ pkgs.fastfetch ];

      hj.xdg.config.files."fastfetch/config.jsonc".source =
        (pkgs.formats.json { }).generate "fastfetch.jsonc"
          {
            display = {
              separator = "› ";
              size.binaryPrefix = "si";
            };
            modules = [
              (custom "{#34}┌──────────── {#35}Software {#34}────────────")
              (row "os" "│ OS")
              (row "kernel" "│ Kernel")
              (row "packages" "│ Packages")
              (row "shell" "│ Shell")
              (row "de" "│ DE")
              (row "terminal" "│ Terminal")
              (row "localip" "│ Local IP")

              (custom "{#34}├──────────── {#35}Hardware {#34}────────────")
              (row "host" "│ Host")
              (row "cpu" "│ CPU")
              (row "gpu" "│ GPU")
              (row "memory" "│ Memory")
              (row "disk" "│ Disk")

              (custom "{#34}├───────────── {#35}Uptime {#34}─────────────")
              (row "uptime" "│")
              (custom "{#34}└──────────────────────────────────")
              "colors"
              (custom " ")
              (custom " ")
            ];
          };
    };
}
