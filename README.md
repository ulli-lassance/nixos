# NixOS configurations

`flake.nix` uses flake-parts and discovers modules under `modules/`. Files named
`default.nix` or starting with `_` are not discovered. Discovery registers
features; it does not enable them on either host.

- `modules/base/` holds the `base` profile and the shared `base-*` modules it imports.
- `modules/system/` holds system services that hosts select individually.
- `modules/programs/` holds GUI apps, with CLI and TUI configs under `terminal/`.
- `modules/hosts/desktop/features.nix` selects the compositor, session, programs,
  and system services for the desktop.
- `modules/hosts/server/features.nix` selects the `containers` bundle, other
  server features, and deployment settings.
- Each host keeps its filesystems, kernel, and hardware settings in
  `modules/hosts/<host>/hardware.nix`. For a new host, use the generated
  hardware config as a reference for the platform, boot modules, and
  filesystems (including `/` and `/boot`), and copy any other machine-specific
  settings it needs, such as swap or encrypted disks.

Import a feature to enable it. Use options for values that vary between
deployments, such as mount paths, listen addresses, or the LAN domain. Prefer
native NixOS options for installation and system integration. Use Hjem for
the per-user config files you want to share across hosts.

### Containers

Everything under `modules/containers/` contributes to the same `containers`
module: Podman, backups, updates, apps, and ingress. Each app keeps its Nginx
route alongside the container definition. Only the routes listed in
`modules/containers/ingress/cloudflared.nix` are exposed publicly.
The host sets container paths, ingress, and app-specific values under
`settings.containers`. Volume backups mirror `volumeDirectory` to
`backup.destination`.

### Switching from Home Manager or Stow

Use `hj.xdg.config.files` to declare Hjem files for the primary user. Hjem
manages `git/config`, `micro/settings.json`, and `fastfetch/config.jsonc` under
`~/.config` and replaces existing files at managed paths by default. If you
use Stow for Git, Fastfetch, mpv, Swayimg, Mango, Noctalia, Alacritty, GTK, or
Qt6ct, unstow those packages before switching. Unstow `xdg-desktop-portal` too if it
provides your Mango portal preferences. To keep your local mpv playback history,
save `memo-history.log` and copy it back under `~/.config/mpv/` after unstowing.

Hjem generates Vesktop Quick CSS and the default MangoHud config from their
modules. Unstow `vesktop` and `MangoHud` before switching so Hjem can create
links outside Stow-managed directories.

### Secrets

`modules/base/sops.nix` provides flake-root paths for the encrypted
files. Each consumer sets `sopsFile` explicitly:

- `secrets/core.yaml`: account password hashes and the GitHub token.
- `secrets/wireguard.yaml`: the WireGuard gateway private key.
- `secrets/containers.yaml`: credentials for the container bundle.
- `secrets/samba.yaml`: `samba_password` for hosts that import Samba.
  Use the actual password here, not the Unix password hash from `core.yaml`.

sops-nix decrypts the declared entries on the host using its SSH host key.
Account hashes are loaded early, before users are created. Other secrets are
available under `/run/secrets`, and rendered service environment files are
under `/run/secrets/rendered`. `.sops.yaml` controls who can decrypt each
encrypted file.

To check the working tree, including any untracked module files:

```sh
nix flake check --no-build "path:$PWD"
```
