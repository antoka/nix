# SMB credentials

The TrueNAS mounts in `modules/truenas-shares.nix` read credentials from
`/etc/smb-secrets` on each host. The file lives outside the repository and is
not managed by NixOS activation.

Create it as root with mode `600`:

```bash
sudo install -m 600 -o root -g root /dev/null /etc/smb-secrets
sudoedit /etc/smb-secrets
```

Contents (see `smb-secrets-template`):

```ini
username=<your TrueNAS username>
password=<your TrueNAS password>
```

The CIFS mounts run as root, so the user account does not need access to this
file. If you later want encrypted, declarative secret management, this can be
migrated to `sops-nix` or `agenix` pointing at a `/run/secrets/...` path.
