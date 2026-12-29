# Installing Aurea OS on a disk

This page describes the installed system as of version 0.2.9 (development build 3236). I have installed and updated the system on my ASUS X555LA and in QEMU. The HP EliteBook 840 G8 has run earlier builds only.

The installation image for download will be Preview 2.1. It does not exist yet. I will attach the image, its checksums, the instructions for writing it to a stick and the third-party source archive once the exact files have passed an installation test. The Milestone 1.1 live image available today has its own instructions in [INSTALL_QEMU.md](INSTALL_QEMU.md) and [HARDWARE_BOOT.md](HARDWARE_BOOT.md).

## Disk layout

The installed system has these partitions on its disk.

| Partition | Size | Contents |
|---|---|---|
| EFI | 64 MiB | A small start selector and the start record. The selector decides which start partition is used. |
| Start A | 480 MiB | A complete build: boot loader, kernel and what the system needs before the system volume is available |
| Start B | 480 MiB | The other build. One of the two runs, the other is the way back or the target of the next update. |
| Recovery | 480 MiB | The build that was replaced at the last update, started when neither start partition can be used |
| Log | 512 MiB | Boot and system logs, readable from another computer |
| System volume | the rest | AureaFS V2. Holds accounts, files, settings, programs and runtimes. |

AureaFS V3 is still in testing. Since 0.2.18 the system can read V3 volumes. Updating keeps the existing volume format.

An update writes to the spare start partition and leaves the running build in place. See [UPDATES.md](UPDATES.md).

On my laptop the system volume does not use the whole disk yet.

## The three choices on the stick

The installation stick starts Aurea OS and then asks what to do.

| Choice | What it does | Checked |
|---|---|---|
| Update AureaOS on this computer | Copies the stick's build to the spare start partition of an installed system. Account, files and settings stay. It needs no network. | QEMU and the ASUS laptop |
| Install AureaOS | Installs the system on a disk in this computer. You choose the disk and confirm before anything is erased. | QEMU and the ASUS laptop |
| Try AureaOS without installing | Runs Aurea OS from the stick. It can still be installed later from Settings. | Not rechecked with build 3236 |

If the new build from a stick update does not reach the login screen, the previous build starts again.

## Guided setup

The guided setup covers the disk, the keyboard, your account and the network. You create your own account there. The Preview 2.1 image will come without a preset account; the stick I use today still signs in with a development account before it shows the three choices.

The known faults and missing features are in [LIMITATIONS.md](LIMITATIONS.md).
