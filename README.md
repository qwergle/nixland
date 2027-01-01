# nixland

One system, two machines. Everything shared lives in one place, and each
machine only adds its own hardware and extras.

- `flake.nix`, `flake.lock`: define both machines, so they update together
- `modules/common.nix`: the shared system (sway, audio, fonts, user, services)
- `hosts/athena/`: NVIDIA, gaming, VR, local models, Easy Anti-Cheat
- `hosts/bell/`: a ThinkCentre terminal; compressed swap and the Caps Lock keys
- `home-manager/`: user config for `charlotte`
- `installer/`: installer ISO, install script and flash script
- `keyboard/`: Corne layout and the script that loads it

## Rebuilding

On either machine; it picks the config that matches the hostname:

```sh
cd ~/nixland && git pull
sudo nixos-rebuild switch --flake .
```

If the shared files changed, rebuild both. To update packages, run
`nix flake update`, rebuild, and commit `flake.lock`.

For the user environment: `home-manager switch --flake ./home-manager#charlotte`

## The EAC boot entry (athena)

`hosts/athena/eac.nix` keeps the default entry on an ordinary kernel and adds
one marked `(eac)` with the signed kernel, its NVIDIA driver and the Epic
service. Use `boot`, not `switch`, when this changes, since the kernel and
driver change together:

```sh
sudo nixos-rebuild boot --flake ~/nixland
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

The stick carries both machines' configs as they were when it was built. To
install a newer one, clone this repo and pass `--flake "$PWD/nixland"`. Sticks
made before `hosts/` existed can't install from this layout; reflash them.

Afterwards, copy `hardware-configuration.nix` from
`/etc/nixos/installed-flake/hosts/<name>/` into `hosts/<name>/` and commit it.

**Forgot a password?** Don't reinstall. Boot the stick, mount the root partition
on `/mnt`, run `sudo nixos-enter --root /mnt`, then `passwd charlotte`.
