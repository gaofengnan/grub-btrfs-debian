![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/grub-btrfs-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/grub-btrfs-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/grub-btrfs-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/grub-btrfs-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/grub-btrfs-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>grub-btrfs for Debian
   </p>
</h1>
<p align="center">
 Adds btrfs snapshots to the GRUB menu, so you can boot straight into one.
</p>

# grub-btrfs for Debian

> Fork of [dariogriffo/grub-btrfs-debian](https://github.com/dariogriffo/grub-btrfs-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu package (.deb) for [grub-btrfs](https://github.com/Antynea/grub-btrfs/)
hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz)

**The package is `grub-btrfs`; it installs the GRUB script
`/etc/grub.d/41_snapshots-btrfs` and the daemon `grub-btrfsd`.** Neither
Debian nor Ubuntu ships grub-btrfs. Kali's archive has an older
`grub-btrfs` (4.12, without the daemon) with the same file layout in
`/etc`; this package upgrades it in place.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

grub-btrfs is bash scripts, so there is a single `Architecture: all`
package (`grub-btrfs_<version>-<build>~griffo_all.deb`) for every suite and
every architecture the mirror carries. It is made from upstream's source at
the release tag (upstream publishes no release assets) and contains:

- `/etc/grub.d/41_snapshots-btrfs` (conffile): a small wrapper that runs
  upstream's generator, `/usr/lib/grub-btrfs/41_snapshots-btrfs`, while the
  package is installed. dpkg keeps conffiles after `apt remove`, so this is
  what makes the submenu disappear on removal
- `/etc/default/grub-btrfs/config` (conffile): upstream's settings file
- `/usr/bin/grub-btrfsd` and its systemd unit `grub-btrfsd.service`
- man pages `grub-btrfs(8)` and `grub-btrfsd(8)`, upstream's README and
  `/usr/share/doc/grub-btrfs/README.Debian`

Depends: `btrfs-progs`, `grub2-common`. Recommends: `inotify-tools` (the
daemon needs `inotifywait`) and `procps`. Suggests: `snapper | timeshift`.

### GRUB is regenerated on install, upgrade and removal

Like memtest86+, Debian's own `/etc/grub.d` provider, the package runs
`update-grub` when `/boot/grub/grub.cfg` exists and it is not inside a
container. On removal it also deletes the generated
`/boot/grub/grub-btrfs.cfg` first, so no snapshots submenu is left behind.
On a system whose root isn't btrfs, or with no snapshots, the script prints
a message and adds nothing; `update-grub` carries on.

### The daemon is installed disabled

`grub-btrfsd.service` watches `/.snapshots` (snapper's layout). Timeshift
users need a different command line, so the unit is **installed disabled**
and not started. A unit you enabled is restarted on upgrade and stopped on
removal.

snapper:

```sh
sudo systemctl enable --now grub-btrfsd
```

Timeshift (22.06 or newer):

```sh
sudo mkdir -p /etc/systemd/system/grub-btrfsd.service.d
printf '[Service]\nExecStart=\nExecStart=/usr/bin/grub-btrfsd --syslog --timeshift-auto\n' \
  | sudo tee /etc/systemd/system/grub-btrfsd.service.d/timeshift.conf
sudo systemctl daemon-reload
sudo systemctl enable --now grub-btrfsd
```

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the grub-btrfs source code, see
[grub-btrfs](https://github.com/Antynea/grub-btrfs/).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y grub-btrfs
```

### Manual Installation

1. Download the .deb package from
   the [Releases](https://github.com/gaofengnan/grub-btrfs-debian/releases) page.
2. Install it with apt.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

```sh
./build.sh <grub_btrfs_version> <build_version>
# Example: ./build.sh 4.14 1
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates

## Disclaimer

- This repo is not open for issues related to grub-btrfs. This repo is only for _unofficial_ Debian packaging.
