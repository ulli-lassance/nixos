# Split secrets by host

Run this one-time migration on a machine that can decrypt the current secrets.
From the repository root on the server:

```sh
sudo env SOPS_AGE_KEY_FILE=/var/lib/sops/keys.txt \
  nix-shell -p python3 sops git --run 'python3 scripts/split-host-secrets.py'
```

The script keeps plaintext in memory and pipes, encrypts each file independently
using `.sops.yaml`, and verifies that all values survive the split. Only after
verification does it replace the shared file, create the server file, and apply
`split-host-secrets.patch` to switch the server's default secrets file. It refuses
to overwrite an existing server secrets file. Until the migration runs, the
original combined file and both host configurations remain usable.

The resulting layout is:

- `system/core/sops/secrets.yaml`: `user_password`, `root_password`, `github_token`.
- `hosts/server/secrets.yaml`: every other entry, including currently unused ones.

The master key and server SSH key are authorized for both files. Add the desktop
SSH public key to `.sops.yaml` and **only the shared-file rule**, then run:

```sh
sudo env SOPS_AGE_KEY_FILE=/var/lib/sops/keys.txt \
  sops updatekeys system/core/sops/secrets.yaml
```

Until then, the desktop still requires the bootstrap master key. Possession of
that master private key grants access to both files; remove it from a host only
after its SSH key has been authorized, and retain a secure offline backup.

Review and stage the migration before rebuilding (flakes exclude untracked files):

```sh
git diff
git add .sops.yaml system/core/sops/default.nix system/core/users.nix \
  system/core/shell.nix system/core/sops/secrets.yaml \
  hosts/server/configuration.nix hosts/server/secrets.yaml scripts
sudo nixos-rebuild switch --flake .#server
```

Once the updated encrypted files are deployed, remove the server's temporary
bootstrap key and rebuild again to verify SSH-only decryption. No Nix configuration
toggle is needed. Sync the migrated repository to the desktop as well.

This split restricts access to the new encrypted files. Old combined ciphertext
remains in Git history; splitting does not revoke access to previously available
secrets. If that matters, rotate the affected credentials too.
