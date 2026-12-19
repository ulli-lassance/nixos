# NixOS configurations

`flake.nix` uses flake-parts and discovers modules under `modules/`. Files named
`default.nix` or starting with `_` are not discovered. Discovery registers
features; it does not enable them on either host.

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
native NixOS and Home Manager options when they already exist.

Everything under `modules/containers/` contributes to the same `containers`
module: Podman, backups, updates, apps, and ingress. Each app keeps its Nginx
route alongside the container definition. Only the routes listed in
`modules/containers/ingress/cloudflared.nix` are exposed publicly.
The host sets container paths, ingress, and app-specific values under
`settings.containers`. Volume backups mirror `volumeDirectory` to
`backup.destination`.

### Secrets

The modules use encrypted SOPS files under `secrets/`: `core.yaml` for account
password hashes and the GitHub token, `wireguard.yaml` for the gateway key, and
`containers.yaml` for the container bundle. The file paths are relative to the
flake root.

For a checkout that still has the two old encrypted files, run this one-time
migration on a machine that can decrypt both of them:

```sh
nix shell nixpkgs#python3 nixpkgs#sops -c python3 scripts/split-module-secrets.py
```

Use the same SOPS key configuration you normally use to edit the original
files. For example, set `SOPS_AGE_KEY_FILE=/var/lib/sops/keys.txt` if your
authorized key is there and accessible to the account running the script.
The script verifies the three encrypted files before publishing them and
removing the old copies. It does not stage or commit anything.

To check the working tree, including any untracked module files:

```sh
nix flake check --no-build "path:$PWD"
```
