# Nix config maintenance plan

Created: 2026-12-21
Repo: `/home/antoka/.config/nix` (also `/etc/nixos` symlink)
Repo remote: `origin` = `git@github.com:antoka/nix.git`
Umbrella issue: #1 (https://github.com/antoka/nix/issues/1)
Phase 1 PR: #2 (https://github.com/antoka/nix/pull/2) — merged
Phase 2 PR: #3 (https://github.com/antoka/nix/pull/3) — merged
Phase 3 PR: #4 (https://github.com/antoka/nix/pull/4) — merged
Phase 4 PR: #5 (https://github.com/antoka/nix/pull/5) — merged
Phase 5 PR: #6 (https://github.com/antoka/nix/pull/6)
Default branch: `main` (stays at the last configuration verified on both machines)
Workflow: one branch + draft PR per phase (see "GitHub workflow" below), one commit per step
Current machine: `desktop` (root UUID `3b4706a7-…` matches `hosts/desktop/hardware-configuration.nix`)

This file is the source of truth for progress. It lives in the repo as
`docs/refactor-plan.md` after Step 0 so progress is available on both desktop and laptop.
Tick the step box and update the status log when a step is done, then commit + push to the
current phase branch.

Legend: `[ ]` todo · `[~]` in progress · `[x]` done
Runtime tests: `D` = tested on desktop, `L` = tested on laptop. Mark `L` pending if not on laptop.

---

## Ground rules

1. **One step = one commit** (plus the tracker update in the same commit).
2. **Before starting a session:**
   ```bash
   cd /home/antoka/.config/nix
   git status
   git fetch origin
   # on an existing phase branch:
   git switch <phase-branch> && git pull --ff-only
   # starting a new phase (previous phase merged to main):
   git switch main && git pull --ff-only && git switch -c <phase-branch>
   ```
3. **Every step must pass at least:**
   ```bash
   nix build --no-link .#nixosConfigurations.desktop.config.system.build.toplevel
   nix build --no-link .#nixosConfigurations.laptop.config.system.build.toplevel
   ```
   Add `nix flake check` once the formatter/checks are in place (Step 1+).
4. **Runtime test on desktop (for behaviour changes):**
   ```bash
   sudo nixos-rebuild switch --flake .#desktop
   ```
   After Step 6 fixes `networking.hostName` (`desktop` / `laptop`), `nixos-rebuild-ng`
   automatically picks `nixosConfigurations.<current-hostname>` when no `#attr` is given,
   so `sudo nixos-rebuild switch --flake .` (or `--flake /etc/nixos`) works on both hosts.
   Until Step 6 has been switched on a machine its hostname is still `nixos`, so keep
   passing `#desktop` / `#laptop` explicitly.
   For anything touching display manager / greeter / session startup, prefer:
   ```bash
   sudo nixos-rebuild boot --flake .#desktop
   # reboot at a convenient time; old generation remains in boot menu
   ```
   Rollback: `sudo nixos-rebuild switch --rollback` or pick previous generation at boot.
5. **Laptop runtime test** is done when on the laptop:
   ```bash
   sudo nixos-rebuild switch --flake .#laptop
   ```
   If not on the laptop, mark `L pending` in the status log; never skip the
   `nix build` evaluation check above.
6. **Commit + push after each verified step (to the phase branch, never directly to `main`):**
   ```bash
   git add -A
   git commit -m "<type>: <summary>"
   git push -u origin HEAD
   ```
   Conventional prefixes: `chore`, `docs`, `refactor`, `fix`, `feat`.
7. **Merge a phase PR only after its steps are tested on both desktop and laptop**
   (or you explicitly accept and record any `L pending` item). Use **merge commit** or
   **rebase merge** so the per-step commits are preserved — do not squash.
   After merging: `git switch main && git pull --ff-only`, delete the branch (local + remote),
   and start the next phase branch from updated `main`.
8. Keep secrets out of git. `smb-secrets` is currently gitignored and never committed.
9. Pause/resume rule: update the checklist and write the next action at the bottom of
   this file before stopping for the day.

---

## GitHub workflow (phases)

- **One umbrella issue** tracks the overall effort and links `docs/refactor-plan.md`:
  ```bash
  gh issue create --title "Nix config maintenance refactor" \
    --body "Tracking docs/refactor-plan.md. Close when all phases are merged."
  ```
  The detailed checklist stays in the MD file (single source of truth); the issue is for
  visibility and PR linking (`Closes #<n>` on the final phase PR).
- **One branch + draft PR per phase**, created from updated `main`:
  ```bash
  gh pr create --draft --base main --head <phase-branch> \
    --title "<phase title>" --body "Tracks the checklist in docs/refactor-plan.md."
  ```
- One commit per step pushed to the phase branch after local verification. Keep the PR
  draft while work is in progress; mark ready when desktop + laptop checks are complete.
- Do not merge with unverified steps unless explicitly noted in the PR/status log.
- Optional later improvement: GitHub Actions workflow to evaluate/build both hosts on PRs
  (could be a follow-up phase after Step 22).

| Phase | Steps | Branch | PR title | Merge when |
|-------|-------|--------|----------|------------|
| 1 | 0–5 | `refactor/phase-1-cleanup` | `chore: phase 1 - tooling, cleanup and niri config` | all steps build + desktop runtime checked; laptop build checked |
| 2 | 6–10 | `refactor/phase-2-structure` | `refactor: phase 2 - host and home structure, noctalia` | both hosts switched/verified (especially hostnames) |
| 3 | 11–15 | `refactor/phase-3-packages` | `refactor: phase 3 - package ownership, gaming desktop-only, XWayland` | desktop apps + Steam tested; laptop confirms no gaming packages |
| 4 | 16–19 | `refactor/phase-4-maintenance` | `refactor: phase 4 - truenas, secrets, opencode, GC` | mounts work on both; secret moved; opencode version checked |
| 5 | 20–22 | `refactor/phase-5-upgrade` | `chore: phase 5 - docs, lock refresh, 26.11 upgrade` | both hosts rebooted cleanly on 26.11 |
| Optional | 23 | `refactor/optional-followups` (or one branch per item) | chosen per item | depends on item |

When a phase merges, update the issue and the status log with the PR number/merge commit.

---

## Plan overview

| Phase | # | Step | Risk | Desktop test | Laptop test | Commit prefix |
|-------|---|------|------|--------------|-------------|---------------|
| 1 | 0 | Baseline + commit this tracker | none | build | build | `docs` |
| 1 | 1 | Add formatter + format all Nix files | low | build | build | `chore` |
| 1 | 2 | No-behaviour cleanups (comments, dead options, args) | none | build | build | `chore` |
| 1 | 3 | Remove stale packages/env (`mako`, `fuzzel`, `QS_ICON_THEME`) | low | switch + UI check | build | `chore` |
| 1 | 4 | Move niri config to `home/niri/config.kdl` | low | switch + reload | build | `refactor` |
| 1 | 5 | Prune stale niri template bits | low | validate + switch | build | `chore` |
| 2 | 6 | Per-host modules + fix hostnames | low | switch + hostnamectl | switch | `fix` |
| 2 | 7 | De-duplicate `flake.nix` with `mkHost` | medium | build + switch | build | `refactor` |
| 2 | 8 | Split `home.nix` into modules | low | build + switch | build | `refactor` |
| 2 | 9 | Convert noctalia to Home Manager module + prune theme keys | low | switch + shell check | build | `refactor` |
| 2 | 10 | Run noctalia as systemd user service | low | switch + ps check | build | `feat` |
| 3 | 11 | Dedupe HM/system packages; move common user apps to HM | medium | switch + launch apps | build | `refactor` |
| 3 | 12 | Host-specific packages/services; gaming -> desktop only | medium | switch | switch | `refactor` |
| 3 | 13 | `programs.steam.enable` on desktop + Steam test | medium | launch Steam | build | `fix` |
| 3 | 14 | Add XWayland support (`xwayland-satellite`) | medium | X11 app test | switch | `fix` |
| 3 | 15 | GTK cursor/theme consistency (`home.pointerCursor`) | low | cursor check | build | `feat` |
| 4 | 16 | Refactor TrueNAS shares module | low | mount check | build | `refactor` |
| 4 | 17 | Move SMB secret out of repo path | medium | mount check | switch | `fix` |
| 4 | 18 | Clean up opencode subflake | low | `opencode --version` | build | `refactor` |
| 4 | 19 | Nix GC + store optimisation | low | timer check | build | `chore` |
| 5 | 20 | README + build/switch docs | none | n/a | n/a | `docs` |
| 5 | 21 | Refresh flake lock (stay on 26.05) | medium | switch | switch | `chore` |
| 5 | 22 | Upgrade to NixOS/HM 26.11 | high | switch + reboot | switch | `chore` |
| Opt | 23 | Optional decisions (locale, firewall comment, services) | low | as needed | as needed | `chore` |

---

## Detailed steps

### Step 0 — Baseline + tracker (+ start Phase 1 branch/issue/PR)
- **Status:** `[x]`
- **Branch:** `refactor/phase-1-cleanup` (from up-to-date `main`)
- **Change:** verify clean tree and push state; create umbrella GitHub issue; create phase 1 branch; copy this plan to `docs/refactor-plan.md`.
  ```bash
  gh issue create --title "Nix config maintenance refactor" \
    --body "Tracking docs/refactor-plan.md. Close when all phases are merged."
  git switch main && git pull --ff-only
  git switch -c refactor/phase-1-cleanup
  mkdir -p docs && cp /home/antoka/.opencode/plan/nix-config-refactor-plan.md docs/refactor-plan.md
  ```
- **Verify:**
  ```bash
  git status
  nix build --no-link .#nixosConfigurations.desktop.config.system.build.toplevel
  nix build --no-link .#nixosConfigurations.laptop.config.system.build.toplevel
  ```
- **Commit:** `docs: add maintenance plan and progress tracker`
- **Push:** `git push -u origin refactor/phase-1-cleanup`; then open draft PR (Phase 1).
- **Notes:** No config changes in this step. Record issue/PR number in the status log.
- **Result:** `[x] D` `[x] L` (build only; desktop + laptop `toplevel` built)

### Step 1 — Formatter + formatting
- **Status:** `[x]`
- **Change:**
  - Add `formatter` output to `flake.nix`: `formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;` (`nixfmt-rfc-style` is now an alias that emits a deprecation warning).
  - Add `.editorconfig` (utf-8, LF, final newline, 2-space default, 4-space for `.kdl`).
  - Run `nix fmt $(git ls-files '*.nix')` and commit formatting-only changes (fixed mixed tabs/spaces in `flake.nix`, reindented inline niri string). Note: bare `nix fmt` with no file args is deprecated in nixfmt 1.5 and tries to read stdin, so always pass files/paths.
- **Verify:**
  ```bash
  nix fmt $(git ls-files '*.nix')   # idempotent; git diff should not change
  git diff --check
  nix flake check
  ```
  plus both `nix build` commands.
- **Commit:** `chore: add nix formatter and format files`
- **Notes:** Keep formatting diff separate from semantic changes. Also stripped one pre-existing trailing space in the niri inline string (`scale 1.1`).
- **Result:** `[x] D` `[x] L` (build + flake check only; no runtime switch needed)

### Step 2 — No-behaviour cleanups
- **Status:** `[x]`
- **Change:**
  - Removed generated/template comment blocks from `common.nix`; kept short useful section comments and replaced the long `stateVersion` comment with a one-liner.
  - Removed `systemd.tpm2.enable = false;` (default is false).
  - Removed empty `users.users.antoka.packages = with pkgs; [ ];`.
  - Updated flake `description` to `"Adam's NixOS and home-manager configuration"`.
  - Dropped unused `config` args from `common.nix`, `truenas-shares.nix`, and `home.nix`.
  - Left the commented SMB block for Step 16.
- **Verify:** both `nix build` commands; `nix flake check`; `git diff --check`.
- **Commit:** `chore: remove dead config and template comments`
- **Result:** `[x] D` `[x] L` (build + flake check only; no runtime switch needed)

### Step 3 — Remove stale runtime leftovers
- **Status:** `[x]`
- **Change:**
  - Removed `mako` and `fuzzel` from `common.nix` (unused: launcher/notifications come from noctalia).
  - Removed `environment.variables.QS_ICON_THEME = "Tela";` (not referenced by noctalia v5; icon theme is set in HM GTK config).
- **Verify:**
  - Both `nix build` commands; `nix flake check`; `git diff --check`.
  - Desktop: `sudo nixos-rebuild switch --flake .#desktop`; `Mod+D` opens noctalia launcher; notifications still work (confirmed). `mako`/`fuzzel` no longer on PATH; `QS_ICON_THEME` absent from `/etc/set-environment`; `noctalia` process still running.
- **Commit:** `chore: drop unused mako, fuzzel and legacy icon env var`
- **Result:** `[x] D` `[x] L` (laptop build only)

### Step 4 — Extract niri config to a standalone file
- **Status:** `[x]`
- **Change:**
  - Created `home/niri/config.kdl` containing the exact current niri config (354 lines) extracted from the built HM config.
  - Replaced inline `.text = ''…''` with `xdg.configFile."niri/config.kdl".source = ./home/niri/config.kdl;`.
- **Verify:**
  - `niri validate -c home/niri/config.kdl` → valid.
  - Both `nix build` commands + `nix flake check` pass.
  - Desktop switched; symlink `~/.config/niri/config.kdl` points to store copy matching `home/niri/config.kdl`; niri session still running.
- **Commit:** `refactor: move niri config to standalone kdl file`
- **Result:** `[x] D` `[x] L` (laptop build only)

### Step 5 — Prune stale niri template content
- **Status:** `[x]`
- **Change:**
  - Removed WezTerm window-rule (`match app-id=r#"^org\.wezfurlong\.wezterm$"#`).
  - Removed the `pkill orca || exec orca` example bind.
  - Removed commented-out `playerctl` / example binds and all stock template comments (115 deletions, no additions; active binds unchanged apart from removed orca).
- **Verify:** `niri validate -c home/niri/config.kdl` passes; `nix flake check` + both `nix build` pass; desktop switched and hotkeys/session confirmed working; installed config matches `home/niri/config.kdl`.
- **Commit:** `chore: prune stale niri template rules and comments`
- **Result:** `[x] D` `[x] L` (laptop build only)

### Step 6 — Per-host modules + correct hostnames (start Phase 2)
- **Status:** `[x]`
- **Branch:** `refactor/phase-2-structure` (Phase 2 PR #3)
- **Change:**
  - Created `hosts/desktop/default.nix` and `hosts/laptop/default.nix`: each imports `./hardware-configuration.nix` and sets `networking.hostName` to `desktop` / `laptop`.
  - Removed `networking.hostName = "nixos";` from `common.nix`.
  - Updated `flake.nix` host module lists to `./hosts/desktop` / `./hosts/laptop`.
- **Verify:**
  - Both `nix build` commands pass; evaluated hostnames are `desktop`/`laptop`.
  - Desktop: switched explicitly with `--flake .#desktop`, then `--flake .` without attr succeeded; `hostnamectl` shows `desktop`; `/run/current-system` equals `nixosConfigurations.desktop.config.system.build.toplevel` (and differs from laptop path).
  - Laptop: runtime switched with `--flake .#laptop`, then `--flake .` auto-selection verified; `hostnamectl` = `laptop`; noctalia/session working.
- **Commit:** `fix: give each host a distinct hostname via host modules`
- **Result:** `[x] D` `[x] L`

### Step 7 — De-duplicate host definitions in `flake.nix`
- **Status:** `[x]`
- **Change:**
  - Added `mkHost` helper in `flake.nix` (shared modules + HM wiring + `./hosts/${host}` + extra modules).
  - Moved shared Home Manager wiring (`useGlobalPkgs`, `useUserPackages`, `users.antoka = import ./home.nix`) into `mkHost`.
  - Simplified `outputs` destructuring to `{ nixpkgs, home-manager, ... }@inputs`.
  - Kept opencode install as a desktop-only extra module for now (moved in Step 11/12).
- **Verify:** `nix flake check` + both `nix build` pass; evaluated toplevel for desktop is byte-identical to `/run/current-system`, so no runtime switch was needed; laptop build passes.
- **Commit:** `refactor: deduplicate host definitions with mkHost`
- **Result:** `[x] D` `[x] L` (identical derivation; builds only)

### Step 8 — Split `home.nix` into modules
- **Status:** `[x]`
- **Change:**
  - Created `home/default.nix` (username/homeDirectory/stateVersion + imports) and modules `home/alacritty.nix`, `home/git.nix`, `home/gtk.nix`, `home/niri.nix`, `home/vim.nix`, `home/packages.nix` (placeholder for Step 11).
  - Updated `flake.nix` HM entry to `import ./home`; removed old `home.nix`.
  - Moves were verbatim; no behaviour change.
- **Verify:** `nix flake check` + both `nix build` pass; desktop evaluated toplevel identical to `/run/current-system`, so no switch needed; laptop build passes.
- **Commit:** `refactor: split home configuration into modules`
- **Result:** `[x] D` `[x] L` (identical derivation; builds only)

### Step 9 — Convert noctalia to a Home Manager module
- **Status:** `[x]`
- **Change:**
  - Moved `modules/noctalia.nix` to `home/noctalia.nix` as a pure Home Manager module (`{ inputs, ... }: { imports = [ inputs.noctalia.homeModules.default ]; programs.noctalia = ...; }`).
  - Added `home-manager.extraSpecialArgs = { inherit inputs; };` in `flake.nix` so HM modules receive `inputs`.
  - Imported `home/noctalia.nix` from `home/default.nix`; removed NixOS-level module entry and old wrapper/unused `pkgs` arg.
  - Pruned inactive theme keys (`builtin`, `wallpaper_scheme`); generated `config.toml` now has only `community_palette = "Nord Aurora"`, `mode = "dark"`, `source = "community"`.
- **Verify:** `nix flake check` + both builds pass (build-time noctalia config validation); desktop switched via `--flake .`; noctalia process running, bar/launcher/notifications confirmed working.
- **Commit:** `refactor: configure noctalia as a home-manager module`
- **Result:** `[x] D` `[x] L` (laptop build only)

### Step 10 — Run noctalia as a systemd user service
- **Status:** `[x]`
- **Change:**
  - Set `programs.noctalia.systemd.enable = true;` in `home/noctalia.nix`.
  - Removed `spawn-at-startup "noctalia"` from `home/niri/config.kdl`.
- **Verify:**
  - `niri validate`, `nix flake check`, both `nix build` pass; evaluated unit has `WantedBy/PartOf/After = graphical-session.target`, `Restart = on-failure`, `X-Restart-Triggers` for config.toml.
  - Desktop switched + relogged in; `systemctl --user` shows `noctalia` active/running (MainPID 1427), exactly one/systemd-managed instance; bar/launcher/notifications confirmed fine.
  - Laptop: pulled branch, switched, relogged/rebooted; `noctalia` systemd user service and shell verified working.
- **Commit:** `feat: manage noctalia with a systemd user service`
- **Result:** `[x] D` `[x] L`

### Step 11 — Dedupe packages and move common user apps to HM (start Phase 3)
- **Status:** `[x]`
- **Branch:** `refactor/phase-3-packages` (Phase 3 PR #4)
- **Change:**
  - Removed `vim`, `git`, `alacritty` from `environment.systemPackages` (provided by HM programs).
  - Moved user apps/CLIs to `home/packages.nix`: `croc`, `devenv`, `exiftool`, `fastfetch`, `ffmpeg`, `firefox`, `gh`, `gvfs`, `inkscape`, `keepassxc`, `mc`, `nemo-with-extensions`, `obsidian`, `plexamp`, `proton-vpn`, `qimgv`, `signal-desktop`, `thunderbird`, `vscode`, `python3 + libzim`.
  - System packages kept: `wget`, `bibata-cursors`, `brightnessctl`, `parted`, `e2fsprogs`, `dosfstools`, `ntfs3g`, `exfatprogs`, `steam`, `gamescope` (gaming moves desktop-only in Step 12).
- **Verify:**
  - `nix flake check` + both builds pass.
  - Desktop switched; all moved commands resolve from `/etc/profiles/per-user/antoka/bin`; Alacritty/Nemo/Firefox launch fine (user confirmed).
  - Laptop switched to branch; moved apps/commands verified; apps launch fine.
- **Commit:** `refactor: move user applications to home-manager`
- **Result:** `[x] D` `[x] L`

### Step 12 — Host-specific packages and services (gaming desktop-only)
- **Status:** `[x]`
- **Decisions:** opencode, printing/avahi, and ollama stay common.
- **Change:**
  - Moved `steam`, `gamescope`, and `hardware.graphics.enable32Bit = true` from `common.nix` to `hosts/desktop/default.nix` (gaming is desktop-only). `hardware.graphics.enable = true` stays common.
  - Moved `opencode` from desktop-only systemPackages extra module into `home/packages.nix` (HM) using `inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.default`, so both hosts get it; simplified flake desktop to `mkHost "desktop" [ ]`.
  - `services.ollama`, `services.printing`, `services.avahi` remain in `common.nix`.
- **Verify:**
  - `nix flake check` + both builds pass.
  - Evaluated: desktop `enable32Bit = true` + systemPackages steam/gamescope + HM opencode; laptop `enable32Bit = false`, no steam/gamescope, HM opencode present.
  - Desktop switched; `opencode --version` = v2.6.6, `steam`/`gamescope` present.
  - Laptop switched; `opencode --version` = v2.6.6; `steam`/`gamescope` absent as expected; noctalia active; apps fine.
- **Commit:** `refactor: keep gaming packages desktop-only and split host config`
- **Result:** `[x] D` `[x] L`

### Step 13 — Steam proper integration (desktop only)
- **Status:** `[x]`
- **Change:**
  - In `hosts/desktop/default.nix`: removed bare `pkgs.steam` from `environment.systemPackages`, added `programs.steam.enable = true;` (module installs Steam + udev rules/runtime).
  - Kept `gamescope` and `hardware.graphics.enable32Bit = true` on desktop.
- **Verify:**
  - `nix flake check` + both builds pass; evaluated desktop `programs.steam.enable = true` with `steam`/`steam-run`/`gamescope`; laptop `programs.steam.enable = false`, no steam/gamescope.
  - Desktop switched; Steam launches once XWayland added in Step 14 (initial X connection error was missing XWayland, not Steam config).
  - Laptop: build verified; switched + rebooted successfully in Phase 3 catch-up; detailed UI check waived by user (low risk, Steam is desktop-only).
- **Commit:** `fix: enable steam via nixos module on desktop`
- **Result:** `[x] D` `[x] L` (laptop rebuild+reboot; UI check waived)

### Step 14 — XWayland on niri
- **Status:** `[x]`
- **Change:**
  - Added `xwayland-satellite` to common `environment.systemPackages`. Niri 26.04 auto-launches it from PATH, so no `spawn-at-startup` line needed.
- **Verify:**
  - `nix flake check` + both builds pass.
  - Desktop switched + relogged; `pgrep -af xwayland-satellite` shows PID 1434 `xwayland-satellite :0 ...` and `Xwayland :0 ...`; `echo $DISPLAY` = `:0`; Steam launches successfully via XWayland.
  - Laptop: build verified; switched + rebooted successfully; detailed runtime check waived by user (low risk; package is common).
- **Commit:** `fix: add xwayland-satellite for X11 apps on niri`
- **Result:** `[x] D` `[x] L` (laptop rebuild+reboot; UI check waived)

### Step 15 — GTK cursor/theme consistency
- **Status:** `[x]`
- **Change:**
  - `home/gtk.nix`: added `gtk.theme = { package = pkgs.gnome-themes-extra; name = "Adwaita-dark"; };` and `gtk.gtk4.theme = config.gtk.theme;` (silences stateVersion 26.05 migration warning, keeps GTK4 matching).
  - Added `home.pointerCursor` (Bibata-Modern-Classic, `bibata-cursors`, size 24, gtk + x11 enabled).
  - Kept `bibata-cursors` in system packages because niri cursor config references it.
- **Verify:**
  - `nix flake check` + both builds pass with no warnings.
  - Desktop switched; `~/.config/gtk-3.0/settings.ini` has `gtk-theme-name=Adwaita-dark`; `~/.icons/default/index.theme` inherits Bibata; `XCURSOR_THEME=Bibata-Modern-Classic`, size 24; GTK/XWayland/niri cursors consistent (user confirmed).
  - Laptop: build verified; switched + rebooted successfully; detailed UI check waived by user (low risk).
- **Commit:** `feat: configure GTK pointer cursor via home-manager`
- **Result:** `[x] D` `[x] L` (laptop rebuild+reboot; UI check waived)

### Step 16 — Refactor TrueNAS shares module (start Phase 4)
- **Status:** `[x]`
- **Branch:** `refactor/phase-4-maintenance` (Phase 4 PR #5)
- **Change:**
  - Replaced three copied `fileSystems` blocks with `mkShare` helper + `lib.genAttrs'` over `[ "private" "media" "fenykeptar" ]`.
  - Used `config.users.users.antoka.uid` and `config.users.groups.users.gid` instead of hardcoded `1000`/`100`; re-added `config`/`lib` args.
  - Removed commented old block; options list unchanged (still `/etc/nixos/smb-secrets` until Step 17).
- **Verify:**
  - `nix flake check` + both builds pass; generated `/mnt/*` options equal previous (`uid=1000`, `gid=100`, same automount options).
  - Evaluated desktop toplevel byte-identical to `/run/current-system` → no switch needed; `ls /mnt/private`, `/mnt/media`, `/mnt/fenykeptar` all succeeded via automount.
- **Commit:** `refactor: simplify truenas share definitions`
- **Result:** `[x] D` `[x] L` (identical derivation; laptop build only)

### Step 17 — Move SMB credentials out of repo tree
- **Status:** `[x]`
- **Change:**
  - Moved desktop secret from repo working tree (`~/.config/nix/smb-secrets`) to `/etc/smb-secrets`, root:root, mode 600.
  - Updated `credentials=/etc/smb-secrets` in `modules/truenas-shares.nix`.
  - Added `docs/smb-secrets.md` with per-host setup instructions; template kept plain for CIFS parser compatibility.
  - Optional future: migrate to `sops-nix` / `agenix` (not doing now).
- **Verify:**
  - Desktop: `/etc/smb-secrets` is `-rw------- root:root`; file no longer exists in repo; mounts `/mnt/private`, `/mnt/media`, `/mnt/fenykeptar` all accessible after switch.
  - Both `nix flake check` + builds pass.
  - Laptop: secret moved to `/etc/smb-secrets` (root:root 600), switched, all mounts accessible.
- **Commit:** `fix: keep SMB credentials outside the repository`
- **Result:** `[x] D` `[x] L`

### Step 18 — Clean up opencode subflake
- **Status:** `[x]`
- **Choice:** Option B — keep v2.6.6 (pinned nixpkgs `pkgs.opencode` is only 1.15.10).
- **Change:**
  - Converted `modules/opencode/flake.nix` → `modules/opencode/package.nix` as plain `callPackage` derivation (`version = "2.6.6"`, same hashes/assets/unpack/install/meta; dropped unused `apps` output).
  - Removed `modules/opencode/flake.lock`, `modules/opencode/flake.nix`, and the `opencode` flake input from `flake.nix`.
  - Ran `nix flake lock --offline` to drop the `opencode` input nodes from `flake.lock`.
  - `home/packages.nix` now uses `pkgs.callPackage ../modules/opencode/package.nix { }`; removed now-unused `inputs` arg there.
- **Verify:**
  - `nix flake check` + both builds pass; evaluated desktop toplevel byte-identical to `/run/current-system`, so no switch needed; HM opencode package count = 1; `opencode --version` remains `v2.6.6`.
- **Commit:** `refactor: package opencode without a nested flake`
- **Result:** `[x] D` `[x] L` (identical derivation; builds only)

### Step 19 — Nix GC and store maintenance
- **Status:** `[x]`
- **Change:**
  - Added `nix.gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 14d"; };` in `common.nix`.
  - Added `nix.settings.auto-optimise-store = true;`.
- **Verify:**
  - `nix flake check` + both builds pass.
  - Desktop switched; `systemctl list-timers --all | grep nix-gc` shows `nix-gc.timer` next run Mon 2026-12-28 00:00 CET, enabled; `nix show-config` shows `auto-optimise-store = true`.
  - Laptop: switched; `nix-gc.timer` listed, `auto-optimise-store = true`, `opencode v2.6.6`, mounts OK.
- **Commit:** `chore: enable automatic nix garbage collection`
- **Result:** `[x] D` `[x] L`

### Step 20 — README / documentation (start Phase 5)
- **Status:** `[x]`
- **Branch:** `refactor/phase-5-upgrade` (Phase 5 PR #6; use `Closes #1` if this is the final PR)
- **Change:**
  - Added `README.md`: repo layout, host names/auto-selection, build/switch/check/format commands, secrets, maintenance (GC/optimise), desktop-only gaming, noctalia/XWayland notes.
  - Linked `docs/refactor-plan.md` and `docs/smb-secrets.md`; keep the plan as a historical log for now.
- **Verify:** commands are copy-pasteable and match current config; no build impact.
- **Commit:** `docs: add README with build and maintenance instructions`
- **Result:** `[x] D` `[x] L` (docs only)

### Step 21 — Refresh flake lock on current release
- **Status:** `[x]`
- **Change:** `nix flake update` on 26.05/HM 26.05:
  - nixpkgs `fa13731` (2026-10-31) → `9412c28` (2026-12-20)
  - home-manager `24f2190` (2026-10-24) → `8427ce8` (2026-11-30)
  - noctalia `9a20c4a` (2026-11-01) → `454e206` (2026-12-21)
- **Verify:**
  - `nix flake check` + both builds pass.
  - Desktop switched; `/run/current-system` = `nixos-system-desktop-26.05.20261220.9412c28`; niri/noctalia/audio/mounts/apps confirmed working (kernel now 6.18.69, reboot later to boot it).
  - Laptop: build verified; runtime verified via Phase 5 26.11 catch-up (laptop switched straight to the final Phase 5 branch).
- **Commit:** `chore: update flake inputs`
- **Result:** `[x] D` `[x] L`

### Step 22 — Upgrade to NixOS 26.11 / HM 26.11
- **Status:** `[x]`
- **Change:**
  - Updated `flake.nix` input URLs to `nixos-26.11` / `release-26.11`; kept `stateVersion = "25.11"` in system + home.
  - `nix flake update`: nixpkgs `1fbe61b` (26.11, 2026-12-20), home-manager `9119e11` (26.11, 2026-12-19), noctalia unchanged `454e206`.
  - No renamed options or evaluation warnings needed fixing.
- **Verify:**
  - `nix flake check` + both builds pass (`nixos-system-desktop-26.11.20261220.1fbe61b`, laptop likewise); kernel 6.18.70, Steam 1.0.0.87.
  - Desktop: `nixos-rebuild boot` + reboot; login/lightdm, niri, noctalia, networking, mounts, Steam, apps all confirmed working by user.
  - Laptop: caught up to Phase 5 branch, `nix flake check`, `nixos-rebuild boot` + reboot; login/niri/noctalia/mounts/apps verified.
- **Commit:** `chore: upgrade to nixos 26.11 and home-manager 26.11`
- **Result:** `[x] D` `[x] L`

### Step 23 — Optional decisions / polish
- **Status:** `[ ]`
- **Branch:** `refactor/optional-followups` (or one branch per chosen item), created from updated `main`; one PR per chosen item/group.
- **Items (pick as needed):**
  - Locale: set `i18n.defaultLocale = "da_DK.UTF-8"` and remove redundant `extraLocaleSettings`, or document why en_GB + da_DK overrides.
  - Keyboard: align X11 `services.xserver.xkb` layout (`dk, hu`) with niri/console or leave intentional.
  - Firewall: comment why `networking.firewall.checkReversePath = false`; try `"loose"` if sufficient.
  - Noctalia NixOS module `recommendedServices.enable` to replace manual networkmanager/bluetooth/upower/ppd enables.
  - Consider `greetd` + `regreet` to drop X.org/lightdm if desired.
  - Move arch-independent fonts to HM if desired.
  - Add `statix`/`deadnix`/`treefmt-nix` checks if useful.
- **Verify:** per change; build both + runtime on affected host.
- **Commit:** one commit per chosen sub-item.
- **Result:** `[ ] D` `[ ] L`

---

## Decisions

- **Gaming / Steam is desktop-only.** Steam, gamescope, 32-bit graphics (`hardware.graphics.enable32Bit`), `programs.steam.enable`, and any future gaming tools stay in desktop host config (Steps 12–13), never in `common.nix` or common Home Manager packages. XWayland satellite may be common if needed by other X11 apps, otherwise desktop-only.
- **Automatic host selection after Step 6.** `nixos-rebuild-ng` defaults the flake attribute to the current hostname (falling back to `default`) when omitted. Once both machines have distinct `networking.hostName` set and switched (`--flake .#desktop` / `#laptop` once), `sudo nixos-rebuild switch --flake .` selects the right configuration automatically. CI/build commands still name `.#nixosConfigurations.desktop` / `.laptop` explicitly.

## Status log

| Date | Step | Result / notes | Commit |
|------|------|----------------|--------|
| 2026-12-21 | Plan created | Baseline evaluated cleanly; desktop is current machine | — |
| 2026-12-21 | Plan updated | Gaming/Steam constrained to desktop only (Steps 12–13) | — |
| 2026-12-21 | Plan updated | Switched to phase branch + draft PR workflow; main stays known-good | — |
| 2026-12-21 | 0 | Baseline builds passed (desktop + laptop); issue #1; PR #2 opened as draft; tracker added to `docs/refactor-plan.md` | `docs: add maintenance plan and progress tracker` |
| 2026-12-21 | 1 | Added `formatter` (`pkgs.nixfmt`) + `.editorconfig`; formatted all tracked `.nix` files; `nix flake check` + both builds passed | `chore: add nix formatter and format files` |
| 2026-12-21 | 2 | Removed dead template config/comments, default `tpm2`, empty user packages, unused `config` args; updated flake description; checks passed | `chore: remove dead config and template comments` |
| 2026-12-21 | 3 | Removed `mako`, `fuzzel`, `QS_ICON_THEME`; desktop switched and launcher/notifications verified; builds/checks passed | `chore: drop unused mako, fuzzel and legacy icon env var` |
| 2026-12-21 | 4 | Extracted niri config to `home/niri/config.kdl`; validated and desktop switched; generated config matches byte-for-byte | `refactor: move niri config to standalone kdl file` |
| 2026-12-21 | 5 | Pruned stale niri WezTerm rule, orca bind and template comments; validated and desktop switched; **Phase 1 complete** | `chore: prune stale niri template rules and comments` |
| 2026-12-21 | 6 | Added per-host modules and distinct hostnames (`desktop`/`laptop`); desktop switched and `--flake .` auto-selection verified; laptop runtime pending | `fix: give each host a distinct hostname via host modules` |
| 2026-12-22 | 6 (L) | Laptop switched and verified: hostname `laptop`, `--flake .` auto-selection works, session/noctalia fine | — |
| 2026-12-22 | 7 | De-duplicated host config with `mkHost`; shared HM wiring; evaluated desktop toplevel identical to running system; checks/builds pass | `refactor: deduplicate host definitions with mkHost` |
| 2026-12-22 | 8 | Split `home.nix` into `home/` modules (`default`, `alacritty`, `git`, `gtk`, `niri`, `vim`, `packages`); evaluated desktop toplevel unchanged | `refactor: split home configuration into modules` |
| 2026-12-22 | 9 | Converted noctalia to `home/noctalia.nix` HM module; added HM `extraSpecialArgs`; pruned inactive theme keys; desktop switched and shell verified | `refactor: configure noctalia as a home-manager module` |
| 2026-12-22 | 10 | Noctalia now systemd user service (`Restart=on-failure`, graphical-session target); removed niri spawn; desktop relogin verified active, one instance | `feat: manage noctalia with a systemd user service` |
| 2026-12-22 | 10 (L) | Laptop switched to Phase 2 branch and verified noctalia service/shell working; **Phase 2 complete** | — |
| 2026-12-22 | 11 | Deduped HM/system packages; moved user apps to `home/packages.nix`; desktop switched, commands/apps verified; laptop runtime pending | `refactor: move user applications to home-manager` |
| 2026-12-22 | 12 | Gaming packages + 32-bit graphics moved to desktop host; opencode moved to common HM packages; printing/avahi/ollama stay common; desktop verified, laptop runtime pending | `refactor: keep gaming packages desktop-only and split host config` |
| 2026-12-22 | 11–12 (L) | Laptop switched to Phase 3 branch and verified: opencode v2.6.6, no steam/gamescope, noctalia/apps fine | — |
| 2026-12-22 | 13 | Enabled `programs.steam.enable` on desktop (removed bare steam); desktop Steam launches after XWayland added; laptop runtime pending | `fix: enable steam via nixos module on desktop` |
| 2026-12-22 | 14 | Added common `xwayland-satellite`; niri auto-launched it; `DISPLAY=:0`, Steam launches; laptop runtime pending | `fix: add xwayland-satellite for X11 apps on niri` |
| 2026-12-22 | 15 | Added GTK dark theme + `home.pointerCursor` (Bibata), silenced GTK4 migration warning; desktop verified | `feat: configure GTK pointer cursor via home-manager` |
| 2026-12-22 | 13–15 (L) | Laptop switched to Phase 3 branch, rebuild + reboot successful; detailed UI checks explicitly waived by user (low risk); **Phase 3 complete** | — |
| 2026-12-22 | 16 | Refactored TrueNAS shares with `mkShare` + `genAttrs'` and dynamic uid/gid; generated config identical; all mounts accessible; no switch needed | `refactor: simplify truenas share definitions` |
| 2026-12-22 | 17 | Moved SMB secret to `/etc/smb-secrets` (root:root 600), updated credentials path, added `docs/smb-secrets.md`; desktop mounts verified; laptop pending | `fix: keep SMB credentials outside the repository` |
| 2026-12-22 | 18 | Replaced opencode subflake with `modules/opencode/package.nix` (v2.6.6, callPackage); removed input + nested lock; evaluated derivations unchanged | `refactor: package opencode without a nested flake` |
| 2026-12-22 | 19 | Enabled weekly Nix GC (`--delete-older-than 14d`) and `auto-optimise-store`; desktop timer/config verified; laptop runtime pending | `chore: enable automatic nix garbage collection` |
| 2026-12-22 | 17–19 (L) | Laptop moved secret to `/etc/smb-secrets`, switched Phase 4, verified mounts, opencode v2.6.6, nix-gc timer + auto-optimise-store; **Phase 4 complete** | — |
| 2026-12-22 | 20 | Added `README.md` with layout, rebuild/host selection, secrets and maintenance docs; no config changes | `docs: add README with build and maintenance instructions` |
| 2026-12-22 | 21 | Refreshed lock on 26.05 (nixpkgs 2026-12-20, HM 2026-11-30, noctalia 2026-12-21); desktop switched + verified; laptop runtime pending | `chore: update flake inputs` |
| 2026-12-22 | 22 | Upgraded to NixOS/HM 26.11 (stateVersion kept 25.11); no warnings; desktop booted 26.11 and verified; laptop catch-up pending | `chore: upgrade to nixos 26.11 and home-manager 26.11` |
| 2026-12-22 | 21–22 (L) | Laptop caught up to Phase 5 branch, booted 26.11, verified login/niri/noctalia/mounts/apps; **Phase 5 complete** | — |
| | | | |

## Next action

- **Maintenance refactor complete** (PR #6 merged, issue #1 closed). Optional **Step 23** follow-ups remain if desired: centralize `antoka` username references, locale/keyboard consistency decisions, firewall comment/loose mode, lint/CI, fonts to HM, greeter choice. Pick any on its own branch/PR.
