"""Split the existing encrypted files using an already-authorized SOPS key."""

import json
import subprocess
import sys
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
CORE = ROOT / "system/core/sops/secrets.yaml"
SERVER = ROOT / "modules/hosts/server/secrets.yaml"
DESTINATION = ROOT / "secrets"
WIREGUARD_KEY = "wg_server_private_key"


def sops(*args, input=None):
    result = subprocess.run(
        ["sops", *args], cwd=ROOT, input=input, text=True, capture_output=True
    )
    if result.returncode:
        # Do not echo subprocess output: it may contain data from a secret file.
        raise RuntimeError(
            f"SOPS {args[0]} failed for {args[-1]} (exit {result.returncode}). "
            "Check the authorized key and .sops.yaml rules."
        )
    return result.stdout


def decrypt(path):
    data = json.loads(sops("decrypt", "--output-type", "json", str(path)))
    if not isinstance(data, dict):
        raise RuntimeError(f"Expected a mapping in {path.relative_to(ROOT)}.")
    return data


def migrate():
    if DESTINATION.exists() or DESTINATION.is_symlink():
        raise RuntimeError("secrets/ already exists; refusing to overwrite it.")

    original = {path: path.read_bytes() for path in (CORE, SERVER)}
    shared = decrypt(CORE)
    server = decrypt(SERVER)
    missing_core = {"user_password", "root_password", "github_token"} - shared.keys()
    if missing_core:
        raise RuntimeError(f"Missing core entries: {', '.join(sorted(missing_core))}.")
    if WIREGUARD_KEY not in server:
        raise RuntimeError(f"Missing server entry: {WIREGUARD_KEY}.")

    migrated = {
        "core.yaml": shared,
        "wireguard.yaml": {WIREGUARD_KEY: server.pop(WIREGUARD_KEY)},
        "containers.yaml": server,
    }
    if not server:
        raise RuntimeError("No container entries found in the old server file.")

    # Only ciphertext is written to disk. Publish the files as a directory
    # after verifying all three, so the flake never sees an incomplete split.
    with tempfile.TemporaryDirectory(prefix=".sops-split-", dir=ROOT) as tmp:
        staged = Path(tmp) / "secrets"
        staged.mkdir()
        for name, data in migrated.items():
            ciphertext = sops(
                "encrypt",
                "--filename-override",
                f"secrets/{name}",
                "--input-type",
                "json",
                "--output-type",
                "yaml",
                "/dev/stdin",
                input=json.dumps(data),
            )
            output = staged / name
            output.write_text(ciphertext, encoding="utf-8")
            if decrypt(output) != data:
                raise RuntimeError(f"Encrypted-file verification failed for {name}.")
            output.chmod(0o644)

        if any(path.read_bytes() != ciphertext for path, ciphertext in original.items()):
            raise RuntimeError("The original files changed during migration.")
        if DESTINATION.exists() or DESTINATION.is_symlink():
            raise RuntimeError("secrets/ appeared during migration; refusing to overwrite it.")
        staged.chmod(0o755)
        staged.rename(DESTINATION)

    for path, ciphertext in original.items():
        if path.read_bytes() == ciphertext:
            path.unlink()
        else:
            print(f"Kept modified legacy file: {path.relative_to(ROOT)}", file=sys.stderr)

    print("Verified the split into secrets/core.yaml, wireguard.yaml, and containers.yaml.")


if __name__ == "__main__":
    try:
        migrate()
    except (OSError, RuntimeError, ValueError) as error:
        sys.exit(f"Migration stopped: {error}")
