# Aurea OS

Aurea OS is a 64-bit operating system I am building from scratch. It has its own boot loader, its own kernel (Zero Core), its own file system (AureaFS), a desktop (Horizon) and a Shell. It is not a Linux distribution. A Linux kernel runs inside it for two jobs: it drives devices Aurea OS has no driver for, and it runs Linux programs.

I develop Aurea OS alone. I use AI tools the architecture and the decisions are mine.

## Current release: Preview 2.1

| | |
|---|---|
| Version | 0.2.18, build 3306, published 29 December 2026 |
| Download | [Preview 2.1 release page](../../releases/tag/preview-2.1) |
| Install it | [docs/GET_STARTED.md](docs/GET_STARTED.md) |
| Known faults | [docs/LIMITATIONS.md](docs/LIMITATIONS.md) |

Preview 2.1 is an installation image. It starts in a virtual machine or from a USB stick, installs Aurea OS on a disk and asks you to create your own account. It is a preview: do not use it for daily work or on a computer whose data you need.

I installed it from the published file in QEMU, on Linux and on Windows. I have not started this build on a real computer yet.

## What is in it

- Installation on a disk, with a guided setup for keyboard, account and network.
- Signed updates over the network. A build that fails to start is replaced by the previous one.
- The Horizon desktop with Explorer, Settings, Task Manager, Device Manager, Notepad, Calendar, Gallery, Player and the Shell.
- A Shell with a script language: variables, conditions, loops, functions, pipelines and `.script` files. [SHELL.md](docs/SHELL.md) is the guide.
- A Linux driver domain for devices without a driver of their own, such as wireless cards.
- A Linux runtime for unmodified Linux programs, with an installer for `.deb` packages and AppImages. Not every package works.
- Crown, the package installer for native programs.
- A universal graphics driver. It is off until you switch it on.

## What is not

- Windows programs. They need the Windows runtime, which is built from your own Windows installation medium. That step is not in the image. No image I publish contains Windows.
- Graphics acceleration, disk encryption, suspend, printing, Bluetooth, translations.
- Broad hardware support. See the table below.

## Where I have tested it

| Environment | Build | Result |
|---|---|---|
| QEMU with KVM on Linux | Preview 2.1 (3306) | Installed from the published image. Three starts from the disk, one after a power cut. Desktop, network, one Linux program. |
| QEMU on Windows 11 | Preview 2.1 (3306) | Installed with the launcher in `tools/preview-2.1`. First start, account, desktop, Shell scripts. No Linux programs. |
| HP EliteBook 840 G8 | 0.2.18 (3304), by update | Runs. Universal graphics driver confirmed. Open faults: the processor at times drops to a tenth of its clock, the wireless card lost its connection once, sound crackles in Chrome. |
| ASUS X555LA | 0.2.17 (3263), by updates since 0.2.8 | Installed system, updates over the network and from a stick, wireless through Linux, sound, touchpad. |
| AMD processors | | Not tested |

## Documentation

Start here:

- [GET_STARTED.md](docs/GET_STARTED.md): download, virtual machine or stick, installation, first steps
- [LIMITATIONS.md](docs/LIMITATIONS.md): known faults and what is missing
- [UPDATES.md](docs/UPDATES.md): how an installed system updates itself
- [PROGRAMS.md](docs/PROGRAMS.md): the Windows and Linux programs I have tried

Reference:

- [INSTALL_DISK.md](docs/INSTALL_DISK.md): disk layout of an installed system
- [SHELL.md](docs/SHELL.md): the Shell in Preview 2.1. A table to learn it, the complete syntax, twelve example scripts, the commands.
- [COMMANDS.md](docs/COMMANDS.md): Shell commands as they were in Milestone 1.
- [SDK.md](docs/SDK.md) and [`sdk/`](sdk): writing native programs (MIT licence)
- [ARCHITECTURE.md](docs/ARCHITECTURE.md), [LINUX_GUEST.md](docs/LINUX_GUEST.md), [SOFTCPU.md](docs/SOFTCPU.md)
- [RUNTIME_LICENCES.md](docs/RUNTIME_LICENCES.md): Windows installation media and the licences of the Linux parts

Earlier releases: [HISTORY.md](docs/HISTORY.md). The live image of Milestone 1.1 has its own instructions in [INSTALL_QEMU.md](docs/INSTALL_QEMU.md) and [HARDWARE_BOOT.md](docs/HARDWARE_BOOT.md).

The journal and the status page are at [dotrock.info](https://dotrock.info).

## Next

- 0.2.19: a clearer confirmation for the graphics driver, the wireless reconnect on the HP, error messages that name their cause.
- Start Preview 2.1 from a real stick on both laptops.
- A hardware graphics driver. That build will be Preview 3.

## Diagnostics

Diagnostics are off unless you switch them on. They contain hardware and system data only: no files, no account or network names, no network addresses. See the [privacy notice](https://dotrock.eu/privacy.html).

## Developer

Aurea OS is designed and developed by 66773. The SDK is MIT-licensed; the documentation, tools and images are © 66773. The image contains third-party software under its own licences; see `THIRD_PARTY_NOTICES.txt` and the source archive on the release page, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the Milestone 1.1 image.

---

**with love by 66773**
