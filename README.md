# NixOS + Home Manager configuration

Flake-based configuration for the `desktop` and `laptop` machines.

## Layout

| Path | Purpose |
|------|---------|
| `flake.nix` | Inputs, formatter, and `mkHost` (both hosts) |
| `common.nix` | Shared NixOS settings, services, system packages |
| `hosts/desktop/` | Desktop-only config (`hostName`, Steam/gaming, 32-bit graphics, hardware) |
| `hosts/laptop/` | Laptop-only config (`hostName`, hardware) |
| `home/` | Home Manager modules (`niri`, `noctalia`, `gtk`, `git`, `vim`, `alacritty`, `packages`) |
| `modules/truenas-shares.nix` | TrueNAS CIFS automounts |
| `modules/opencode/package.nix` | Locally packaged opencode v2.6.6 |
| `docs/refactor-plan.md` | Incremental maintenance plan + progress log |
| `docs/smb-secrets.md` | SMB credential setup |

Gaming (Steam, gamescope, 32-bit graphics) is desktop-only. Printing, Ollama, and
opencode are available on both hosts. Noctalia runs as a systemd user service;
niri auto-starts `xwayland-satellite` for X11 apps.

## Build and switch

`nixos-rebuild-ng` selects `nixosConfigurations.<current-hostname>` when no
attribute is given, so after the initial per-host switch the short form works on
both machines:

```bash
sudo nixos-rebuild switch --flake /etc/nixos
# or, from this repo:
sudo nixos-rebuild switch --flake .
```

Explicit host selection (needed for the first switch on a machine, or when
targeting another host):

```bash
sudo nixos-rebuild switch --flake .#desktop
sudo nixos-rebuild switch --flake .#laptop
```

Build without activating, and run checks/formatting:

```bash
nix build --no-link .#nixosConfigurations.desktop.config.system.build.toplevel
nix build --no-link .#nixosConfigurations.laptop.config.system.build.toplevel
nix flake check
nix fmt $(git ls-files '*.nix')
```

For display-manager/session-level changes, prefer `nixos-rebuild boot` and
reboot; the previous generation remains available for rollback.

## Secrets

SMB credentials are read from `/etc/smb-secrets`, outside this repository.
Create the file as root with mode `600`; see
[`docs/smb-secrets.md`](docs/smb-secrets.md) for details and the template.

## Maintenance

- Nix garbage collection runs weekly and keeps 14 days of history.
- The store uses `auto-optimise-store`.
- Commit and push flow, phase branches/PRs, and the step-by-step checklist are
  documented in [`docs/refactor-plan.md`](docs/refactor-plan.md).
