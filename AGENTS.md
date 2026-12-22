# AGENTS.md

Repository-specific guidance for the personal NixOS flake. Keep changes small and idiomatic; preserve the existing architecture.

## Git workflow (mandatory)

- Never create commits, stage changes, push, or rewrite Git history.
- Preserve existing user modifications in the working tree and index.
- Avoid unrelated changes and unnecessary refactoring.
- Leave all edits for manual review; the user stages and commits.
- Treat encrypted secrets in `secrets/*.yaml` and `.sops.yaml` as sensitive; only edit them when explicitly required.

## Implementation principles

- Prefer direct, declarative configuration over defensive programming.
- Avoid speculative abstractions, compatibility layers, fallback values, and conditionals for scenarios the repository does not support.
- Do not add options merely to make an implementation configurable.
- Prefer explicit failures over silently masking configuration errors.
- Match the style and complexity of neighboring modules.
- These are preferences, not absolute prohibitions; preserve necessary conditionals, such as shared modules supporting hosts with and without `preservation`.

## Architecture and module conventions

- The flake uses the dendritic pattern with flake-parts. Each feature is a flake module published under `flake.modules.nixos.<name>`.
- `flake.nix` auto-imports every `.nix` file under `modules/` via `lib/import-tree.nix`, except paths containing a component starting with `_` (`/_`). Files such as `_hardware.nix`, `_monitors.nix`, `_mangohud.nix`, and `_proton.nix` are deliberately skipped and must be imported explicitly as plain NixOS modules.
- Organize modules by feature, not by machine. Hosts select features in `modules/hosts/<host>/features.nix`.
- Importing a feature module should enable it. Avoid `lib.mkEnableOption` and custom `enable` options unless conditional activation is genuinely required.
- Avoid lower-level module name proliferation. Related, non-distinct files should contribute to one shared flake module name:
  - Files under `modules/base/` normally define `flake.modules.nixos.base`; flake-parts merges multiple definitions. Only export a distinct module name when independent composition is genuinely necessary, as with `base-sops`.
  - Files under `modules/containers/` normally define `flake.modules.nixos.containers`.
  - Add or edit a file in a shared group instead of extending a central import list.
- `modules/base/sops.nix` exports `base-sops` because modules needing SOPS support and `secretFiles` without the full base profile import it directly.
- Base `core.nix` holds small miscellaneous base settings and imports `base-sops`.
- Host feature lists are named `<host>-features`; host-specific modules are prefixed with the host name (for example `desktop-vpn`).
- Prefer native NixOS options. For values that vary by host/feature, define `options.settings.<area>` and set them from host configuration/features (for example `settings.user`, `settings.monitors`, `settings.wireguard`, `settings.proton`, `settings.mangohud`, `settings.containers`).
- Pitfall when defining a module that needs both flake-parts modules and NixOS `config`: an inner `{ config, ... }:` NixOS module shadows the outer flake-parts `config`. Capture flake modules in the outer scope (`let inherit (config.flake.modules) nixos; in ...`) or use an outer `{ config, ... }: { flake.modules.nixos.foo = { lib, ... }: { imports = [ config.flake.modules.nixos.base-sops ]; }; }`. Referencing `config.flake.modules...` from inside the inner NixOS module causes infinite recursion.
- `imports = with config.flake.modules.nixos; [ ... ]` is the normal way host feature modules select features. Prefer this over duplicating module contents or adding machine-specific conditionals.

## Layout and hosts

- `modules/base/`: shared base profile; files normally contribute to `base`. `settings.user` is defined in `base/settings.nix` and should be reused instead of hardcoding user paths/names.
- `modules/system/`: optional system services/features selected by hosts.
- `modules/programs/`: GUI/CLI/TUI application features, usually adding packages and Hjem config.
- `modules/desktop/`: compositors (`mango`, `umbriel`) and `noctalia`.
- `modules/containers/`: the server container bundle; files normally contribute to `containers`.
- `modules/hosts/<host>/configuration.nix`: creates `flake.nixosConfigurations.<host>` with `specialArgs = { inherit inputs; }` and defines `flake.modules.nixos.<host>`, importing `base`, `<host>-features`, `_hardware.nix`, and optionally `_disko.nix`, `_preservation.nix`, and `_monitors.nix`.
- Desktop and VM both select desktop/compositor features, but keep compositor feature imports independent. VM must not enable Umbriel and has no host `_monitors.nix` (it generates no monitor rules).

## Hjem and user configuration

- User configuration is managed with Hjem (`modules/base/hjem.nix`); `hj` aliases `hjem.users.<username>`.
- Declare user files with `hj.xdg.config.files."<app>/<file>"` using `.source = ./file`, `.text = ...`, or a generator. Use `hj.xdg.mime-apps.default-applications` for MIME associations.
- Generate structured config with `pkgs.formats.toml { }` / `lib.generators` rather than hand-written strings when practical.
- `modules/system/xdg.nix` defines `options.xdg.userDirs` and generates `user-dirs.dirs` through Hjem; reuse `settings.user` and these options for home paths.

## SOPS and secrets

- `modules/base/sops.nix` imports `sops-nix`, configures `/etc/ssh/ssh_host_ed25519_key` as the decryption key, and sets `_module.args.secretFiles` to the encrypted files under `secrets/`.
- Every secret declaration must set `sopsFile = secretFiles.<file>` explicitly. Do not add a default `sopsFile`.
- Account password hashes need `neededForUsers = true` so they load before users are created.
- Modules that need `secretFiles` or SOPS without the full base profile import `base-sops` (capture it from the outer flake-parts `config` to avoid the shadowing recursion above).
- `secrets/*.yaml` are encrypted; `.sops.yaml` controls recipients. Respect each secret's expected format; check the consuming module before editing secrets.
- On preservation hosts, `/etc/ssh` must remain preserved in initrd so SOPS can decrypt before user creation; see `modules/hosts/*/_preservation.nix`.

## Preservation

- Preservation is enabled by hosts that include `_preservation.nix`; shared modules must not assume the `preservation` option exists.
- Add preserved paths with the existing pattern:
  ```nix
  config = { ... } // lib.optionalAttrs (options ? preservation) {
    preservation.preserveAt."/persistant".directories =
      lib.mkIf (config.preservation.enable && config.<feature>.enable) [ ... ];
  };
  ```
- Preserve only runtime state that cannot be regenerated; keep feature-specific paths alongside the feature module. `modules/base/hjem.nix` preserves `/var/lib/hjem`.

## Desktop, compositors, and gaming

- `modules/desktop/compositors/_monitors.nix` defines the shared `settings.monitors` option and validation (each monitor needs a `connector` or both `make` and `model`). Host monitor values live in the host's `_monitors.nix`; never duplicate monitor settings in compositor files.
- Each compositor imports its own `_monitors.nix` (`mango/_monitors.nix`, `umbriel/_monitors.nix`), which imports the shared schema and renders compositor-specific output. Mango and Umbriel are separate feature modules; do not make one enable the other.
- `modules/desktop/noctalia/default.nix` owns Noctalia's package, cache settings, systemd user service, and generated `noctalia/config.toml`. `builtinTemplateIds` is dynamic: `alacritty`/`luciole` when their package is present, `mango`/`umbriel` when the corresponding `programs.*.enable` is true. Do not hardcode template IDs or enable GTK/Qt templates.
- Noctalia's `systemd.user.services.noctalia.restartTriggers` uses the generated config source path, so a rebuild restarts it only when the TOML changes. Preserve that trigger when editing config generation.
- `modules/programs/gaming/_mangohud.nix` defines the read-only wrapped `settings.mangohud.package` (default MangoHud config). `_proton.nix` defines shared `settings.proton` tools/mountPoint/bwrapArg. Steam and Heroic both consume these; keep both working when editing shared gaming helpers.
- Mango/Umbriel config files live next to their `default.nix` and are wired through Hjem (`hj.xdg.config.files`).

## Containers

- `modules/hosts/server/features.nix` imports the `containers` bundle and sets host-specific `settings.containers` values.
- Each app file under `modules/containers/apps/` keeps its container definition, tmpfiles directories, and Nginx virtual host together. Add app options under `settings.containers.<app>` with `lib.mkOption` and set host values in host features.
- Only routes listed in `publicApps` in `modules/containers/ingress/cloudflared.nix` are public; all other Nginx routes are LAN-only.
- Volume backups mirror `settings.containers.volumeDirectory` to `settings.containers.backup.destination`; preserve this contract when adding containers.

## Inputs, packages, and caches

- Install packages system-wide with `environment.systemPackages`, not per-user or Hjem package lists. Hjem manages user configuration files, not packages.
- Inputs are pinned in `flake.nix`. Prefer `inputs.<name>.packages.${pkgs.stdenv.hostPlatform.system}` for flake-provided packages (Mango, Umbriel, Noctalia, Chaotic Proton tools) over nixpkgs equivalents.
- Use `inputs.self.outPath` for repository-local files, secrets, and packages (for example `pkgs.callPackage (inputs.self.outPath + "/pkgs/xlm-rb") { }`).
- If a feature needs a binary cache, configure `nix.settings.extra-substituters` and `extra-trusted-public-keys` alongside the feature that uses it, and keep the cache configuration aligned with the package.

## Formatting and validation

- Formatting uses the flake formatter (`nixfmt-tree`): `nix fmt`.
- Prefer formatting only modified files when possible. Avoid formatting unrelated files or altering existing user modifications.
- Prefer focused evaluation over full repository checks or builds for small changes:
  ```sh
  nix eval --offline --no-write-lock-file "path:$PWD#nixosConfigurations.desktop.config.settings.user.username"
  ```
- Use `"path:$PWD"` when evaluating or checking the working tree so untracked files are included. Add `--offline --no-write-lock-file` to avoid network access and lockfile modifications.
- Full check without building:
  ```sh
  nix flake check --no-build --offline --no-write-lock-file "path:$PWD"
  ```
- Avoid repeatedly running expensive validation commands without meaningful changes.
- Never activate or switch a system configuration (`nixos-rebuild`, `nh os switch`, etc.) without explicit user authorization.
- Live compositor/GUI behavior cannot be reliably runtime-tested in the headless environment; verify evaluation and note what requires the user's desktop session.

## Maintaining this file

Update the affected sections when architectural changes invalidate these instructions. Routine implementation changes should not require edits here; do not turn this file into a changelog or comprehensive architecture report.
