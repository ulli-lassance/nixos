# Personal NixOS flake

- Preserve user edits in the index and working tree. Never stage, commit, push, or rewrite history.
- Leave activation to the user. The container cannot verify live host or compositor behavior.
- Edit `secrets/*.yaml` or `.sops.yaml` only when explicitly required.

## Verify from the repository root

Use `path:$PWD` so Nix sees untracked modules without staging them. Choose the narrowest check that exercises the change:

```sh
# One host: replace the host and option with the ones you changed.
nix eval --offline --no-write-lock-file "path:$PWD#nixosConfigurations.desktop.config.settings.user.username"

# A shared option across desktop, server and vm.
nix eval --offline --no-write-lock-file --json "path:$PWD#nixosConfigurations" \
  --apply 'builtins.mapAttrs (_: host: host.config.settings.user.home)'

# Broader flake validation without building systems.
nix flake check --no-build --offline --no-write-lock-file "path:$PWD"
```

Format only edited Nix files with `nix fmt <files…>` (`nixfmt-tree`). An uncached formatter can trigger a large source build with `--offline`.

## Wiring features

- `flake.nix` and `lib/import-tree.nix` load every `.nix` under `modules/` as a flake-parts module unless a path component starts with `_`. Use `_*.nix` for plain NixOS helpers and import them explicitly.
- Publish independently selectable features as `flake.modules.nixos.<name>`. Importing a feature should enable it; avoid a second `enable` switch.
- Files in `modules/base/` and `modules/containers/` normally extend `flake.modules.nixos.base` and `.containers` respectively. Their definitions merge without a registration list.
- `modules/hosts/<host>/configuration.nix` constructs the system and passes `inputs`. Select features in `features.nix` via `<host>-features`. Prefix host-only modules with the host name, e.g. `desktop-vpn`.
- Prefer native NixOS options. For host-specific values without a native option, declare `options.settings.<area>` in the feature and set it in the host.
- **Avoid import recursion:** the inner NixOS `config` shadows flake-parts `config`. Capture `let inherit (config.flake.modules) nixos; in` in the outer scope, then use `imports = with nixos; [ ... ];` as in `modules/hosts/server/features.nix`.

## Packages and user files

- Keep local packages with their feature under `modules/`. Expose standalone packages via `perSystem.packages` and keep derivations in `_package.nix`.
- Install packages via `environment.systemPackages`. Prefer `inputs.<name>.packages.${pkgs.stdenv.hostPlatform.system}` for flake packages; keep cache URLs and keys with the feature.
- Use `inputs.self.outPath` for repo-root paths. For home paths use `config.settings.user.home` and, on hosts importing `xdg`, `config.xdg.userDirs`.
- `hj` aliases `hjem.users.<username>`. Hjem defaults to clobbering existing files here; check ownership before adding a managed path.
- Use `hj.xdg.config.files."app/config.toml".source = ./config.toml;` for static files. For generated TOML set `.source` to `(pkgs.formats.toml { }).generate "config.toml" settings`.
- Set MIME defaults through `hj.xdg.mime-apps.default-applications`.

## Secrets and persistent state

- Desktop and server import `sops-host-credentials`; keep `base` usable on the VM without SOPS.
- Import the `sops` feature to receive `secretFiles` from `modules/system/secrets.nix`. Set `sopsFile = secretFiles.<file>` on each secret; never set a default.
- Password hashes need `neededForUsers = true`. Keep `/etc/ssh` preserved with `inInitrd = true` so SOPS has the host key before user creation.
- Only desktop imports preservation. Keep non-regenerable state with its feature under `/persist`. On other hosts the option is absent, so `mkIf` alone is insufficient. Follow `modules/base/hjem.nix`:

  ```nix
  config = {
    hj.enable = true;
  } // lib.optionalAttrs (options ? preservation) {
    preservation.preserveAt."/persist".directories =
      lib.mkIf (config.preservation.enable && config.hj.enable) [ "/var/lib/hjem" ];
  };
  ```

## Desktop and gaming

- Desktop selects Umbriel; VM selects Plasma without host monitor rules. Mango and Umbriel are separately selectable and each imports Noctalia.
- Declare shared `settings.monitors` options in `modules/desktop/compositors/_monitor-options.nix`. Put host values in `_<host>-monitors.nix` and render them in `_<compositor>-monitors.nix`. Use `connector` for layouts shared across compositors; only Mango currently accepts `make` and `model` without a connector.
- In `modules/desktop/noctalia/default.nix`, derive template IDs from installed packages and enabled compositors. Keep GTK/Qt templates off and the generated TOML source in `restartTriggers`.
- Steam and Heroic both use the `mangohud-configured` package and `nixos.proton` module; check both when changing wrappers or mounts.

## Server containers

- Keep each container, its tmpfiles and its Nginx vhost together in `modules/containers/apps/`. Set `settings.containers` values in `modules/hosts/server/features.nix`.
- Only hostname labels listed in the server's `settings.containers.ingress.publicApps` get Cloudflare tunnel routes. Each label must have a matching LAN Nginx vhost.
- Set `settings.containers.renderDevice` to the host DRI directory for Jellyfin and Immich. Immich always uses OpenVINO for machine learning.
- Put app state requiring backup under `volumeDirectory`. `modules/containers/runtime/backup.nix` rsyncs that tree to `backup.destination` at boot and must succeed before containers start. Paths outside that tree, including the server's Immich uploads, are outside this backup.

Update this guide when architectural changes invalidate an instruction. Keep routine feature changes out of it.
