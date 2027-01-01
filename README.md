# nixland

- `home-manager/`: user config for `charlotte`
- `nixos/`: athena's system config, with Easy Anti-Cheat as a separate boot entry (`eac.nix`)
- `bell/`: complete system config for bell, a ThinkCentre terminal
- `installer/`: installer ISO, install script and flash script

`trunk` contains everything from both `main` and `master`.

## The EAC boot entry

`nixos/eac.nix` keeps the default entry on an ordinary kernel and adds one
marked `(eac)` with the signed kernel, its NVIDIA driver and the Epic service.
Use `boot`, not `switch`, when this changes, since the kernel and driver change
together:

```sh
sudo nixos-rebuild boot --flake ~/nixland/nixos#athena
```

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
`--flake "$PWD/nixland/nixos"`.
