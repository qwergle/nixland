# nixland

- `home-manager/`: user config for `charlotte`
- `nixos/`: athena's system config. **Its files are not in this repo yet**, see below.
- `bell/`: complete system config for bell, a ThinkCentre terminal
- `modules/eac.nix`: Easy Anti-Cheat as a separate boot entry (athena)
- `installer/`: installer ISO, install script and flash script

`trunk` contains everything from both `main` and `master`.

## Getting the real `nixos/` in here

`nixos/` on athena has its own `.git`, so this repo only stored a pointer to
commit `bf5c1c5` and none of the files. On athena, in `~/nixland`:

```sh
cp -a nixos ~/nixos-backup          # full copy, history included
git fetch && git switch trunk
ls nixos/flake.nix                  # stop if this is missing
mv nixos/.git ~/nixos-git-history
git rm --cached nixos
git add nixos
git status                          # check for secrets before committing
git commit -m "Track the real nixos files" && git push
```

## Turning on the EAC entry

1. `cp modules/eac.nix nixos/eac.nix` and `git add nixos/eac.nix`
2. In `nixos/flake.nix`, add `./eac.nix` to athena's `modules`, next to the
   CachyOS modules and overlay that are already there.
3. Use `boot`, not `switch`: the kernel and driver change together.

   ```sh
   sudo nixos-rebuild boot --flake ~/nixland/nixos#athena
   ```
4. Reboot. The menu shows the normal entry and one marked `(eac)`.

**Secure Boot:** EAC needs it on, with the CachyOS key enrolled. The normal
entry's kernel is not signed, so firmware refuses it while Secure Boot is on.
Turn Secure Boot off for the normal entry and on for `eac`, or sign the normal
kernel with a key of your own.

Epic's launcher installs the EAC service itself; approve its prompt once while
booted into `eac`. More: <https://github.com/xddxdd/nix-cachyos-kernel/blob/master/docs/eac.md>

## Installer

```sh
nix build ./installer
sudo ./installer/flash.sh /dev/sdX   # erases the stick
```

Boot the stick with Secure Boot **off** (the ISO is unsigned), connect with
`nmtui`, then:

```sh
sudo install-nixland --dry-run
sudo install-nixland
```

**bell** installs from the config on the stick. Afterwards, on bell, copy
`/etc/nixos/installed-flake/hardware-configuration.nix` over the placeholder in
`bell/` and commit it. For the user environment, clone this repo and run
`home-manager switch --flake ./home-manager#charlotte`.

**athena** is not on the stick. Attach a drive that has `nixland/nixos` on it,
or run `gh auth login`, `gh repo clone qwergle/nixland` and pass
`--flake "$PWD/nixland/nixos"` (works once the real files are in this repo).
