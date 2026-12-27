<div align="center">

# grub-btrfs

**Adds btrfs snapshots to the GRUB menu, so you can boot straight into one.**

![GitHub Release](https://img.shields.io/github/v/release/Antynea/grub-btrfs?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/Antynea/grub-btrfs)

</div>

## About

`/etc/grub.d/41_snapshots-btrfs` adds a submenu to GRUB with an entry for
every btrfs snapshot of the root filesystem (made by hand, snapper,
Timeshift or yabsnap) each time `update-grub` runs. The package runs
`update-grub` on install, upgrade and removal. Settings are in
`/etc/default/grub-btrfs/config`, see `man grub-btrfs`.

`grub-btrfsd` refreshes the submenu whenever a snapshot is created or
deleted. Its unit, `grub-btrfsd.service`, is installed **disabled**: for
snapper run `sudo systemctl enable --now grub-btrfsd`; for Timeshift,
override the command line first as `/usr/share/doc/grub-btrfs/README.Debian`
explains.

**[Read the documentation](https://github.com/Antynea/grub-btrfs#readme)**
