"""Split the combined SOPS file using an already-authorized private key."""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHARED = ROOT / "system/core/sops/secrets.yaml"
SERVER = ROOT / "hosts/server/secrets.yaml"
CONFIG = ROOT / "hosts/server/configuration.nix"
PATCH = ROOT / "scripts/split-host-secrets.patch"
SHARED_KEYS = {"user_password", "root_password", "github_token"}


def run(*args, input=None):
    result = subprocess.run(
        args, check=False, input=input, text=True, capture_output=True, cwd=ROOT
    )
    if result.returncode:
        raise RuntimeError(f"{args[0]} failed:\n{result.stderr.strip()}")
    return result.stdout


def decrypt(path):
    return json.loads(run("sops", "decrypt", "--output-type", "json", str(path)))


def apply_patch(*flags):
    # sudo may be needed for the key, while the repository belongs to the user.
    return run("git", "-c", f"safe.directory={ROOT}", "apply", *flags, str(PATCH))


def encrypt(data, path):
    return run(
        "sops",
        "--config",
        str(ROOT / ".sops.yaml"),
        "encrypt",
        "--filename-override",
        str(path.relative_to(ROOT)),
        "--input-type",
        "json",
        "--output-type",
        "yaml",
        "/dev/stdin",
        input=json.dumps(data),
    )


def main():
    if SERVER.exists():
        raise RuntimeError(
            f"{SERVER.relative_to(ROOT)} already exists; refusing to overwrite it"
        )
    apply_patch("--check")

    original_shared = SHARED.read_bytes()
    original_config = CONFIG.read_bytes()
    data = decrypt(SHARED)
    missing = SHARED_KEYS - data.keys()
    if missing:
        raise RuntimeError(f"Missing shared secrets: {', '.join(sorted(missing))}")
    shared = {key: value for key, value in data.items() if key in SHARED_KEYS}
    server = {key: value for key, value in data.items() if key not in SHARED_KEYS}
    if not server:
        raise RuntimeError("No server-only secrets found; refusing to migrate")

    # Plaintext stays in memory and subprocess pipes, never in temporary files.
    with tempfile.TemporaryDirectory(prefix=".sops-split-", dir=ROOT) as tmp:
        staged_shared = Path(tmp) / "shared.yaml"
        staged_server = Path(tmp) / "server.yaml"
        staged_shared.write_text(encrypt(shared, SHARED))
        staged_server.write_text(encrypt(server, SERVER))
        if decrypt(staged_shared) != shared or decrypt(staged_server) != server:
            raise RuntimeError("Encrypted-file verification failed; no changes applied")

        if (
            SHARED.read_bytes() != original_shared
            or CONFIG.read_bytes() != original_config
        ):
            raise RuntimeError(
                "Source files changed during migration; no changes applied"
            )
        if SERVER.exists():
            raise RuntimeError(
                "Server secrets file appeared during migration; no changes applied"
            )
        apply_patch("--check")

        # Keep an encrypted backup for rollback if updating the routing fails.
        backup = Path(tmp) / "original.yaml"
        backup.write_bytes(original_shared)
        backup.chmod(SHARED.stat().st_mode & 0o777)
        staged_shared.chmod(SHARED.stat().st_mode & 0o777)
        staged_server.chmod(0o644)
        # An atomic no-clobber create also protects against a concurrent writer.
        os.link(staged_server, SERVER)
        try:
            os.replace(staged_shared, SHARED)
            apply_patch()
        except Exception:
            os.replace(backup, SHARED)
            SERVER.unlink()
            raise

    print("Split verified: shared passwords/token and server-only secrets.")
    print("Review the diff, then git add hosts/server/secrets.yaml before rebuilding.")
    print(
        "Keep keys.txt until a rebuild without it succeeds; retain an offline backup."
    )


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, ValueError) as error:
        print(f"Migration stopped: {error}", file=sys.stderr)
        sys.exit(1)
