# Introducing Aurea OS

Aurea OS is a 64-bit operating system I am building from scratch. It has its own UEFI boot loader and its own kernel, Zero Core, with a scheduler, memory management, a desktop (Horizon) and a command environment (Shell). It is not a Linux distribution. Linux appears in two roles, both started and controlled by Zero Core: as a driver domain for devices Aurea has no driver of its own for, and as the runtime for Linux programs. Windows programs run in a runtime of their own.

I develop Aurea alone. I use AI-assisted tools throughout; the architecture and the decisions are mine.

## Milestone 2 — Installation and updates

Milestone 1.1 was a live image for QEMU. The system now installs to a disk, starts from it and updates itself over the network. This is the state I reached on 29 December 2026 with version 0.2.18 (development build 3304).

I tested the update from 0.2.17 to 0.2.18 in QEMU with KVM, over the network with four cores, on two disks. One was freshly installed with 0.2.17. The other was installed with 0.2.15 and had reached 0.2.17 through an update, like my laptops. Both started build 3304 with its driver domain and started again after a power cut. The update replaced 9 files and kept 127. No files were missing. The first build for this version, 3303, passed on the fresh disk and failed on the updated one: the driver domain refused its new files and the system would have come up without Wi-Fi. I did not publish it. I haven't tested 0.2.18 with one core, from a stick or on either laptop.

- **Installation.** The guided setup covers the disk, keyboard, account and network. In 0.2.17, AureaFS V2 stores your files and settings on the system volume. See [docs/INSTALL_DISK.md](docs/INSTALL_DISK.md).
- **A graphics driver to try.** 0.2.18 contains a universal graphics driver that stays off until I switch it on from an administrator shell with `display driver use universal`. If nobody confirms within 20 seconds, the system returns to the firmware display. In QEMU, in a working build from the day before, it was slower than the firmware display (43.8 against 59.0 frames per second, one run). I have not seen it on hardware.
- **Updates over the network.** The system checks an update against a signed list, writes it to the spare start partition and tries the new build once. If it fails to start, the system returns to the previous build. An update can also replace programs and runtime files on the system volume.
- **Updates from a stick.** I can bring an installed system to a newer build without a network and keep the account, files and settings. I used this on my ASUS X555LA to reach 0.2.8, then updated to 0.2.9 over the network. See [docs/UPDATES.md](docs/UPDATES.md).
- **Windows and Linux programs.** Unmodified programs run in their respective runtimes. On the ASUS laptop I ran 7-Zip, the Windows command prompt and the Visual C++ redistributable setup, with their windows on the Horizon desktop. Chrome for Linux has started there too. The Windows runtime needs a Windows installation medium from Microsoft. No image I publish contains Windows or any part of it. Preparing the runtime from an ISO you download or supply yourself is not in the system yet, so the download image will come without Windows programs.
- **Native programs.** Explorer, Settings, Task Manager, Notepad, Gallery, Calendar, Archive, the Aura terminal and the package installer Crown.
- **Wireless and other hardware.** The Linux driver domain drives the Atheros wireless card on the ASUS laptop, and Aurea OS keeps its own network stack. Since build 3235 the driver domain starts with the system. After a restart the laptop was back on its wireless network without my doing anything. Sound and the touchpad work there with native drivers. USB sticks with FAT32 and exFAT can be read and written.

### What it does not show yet

- Graphics acceleration for Direct3D and OpenGL programs.
- Driver packages from the update server and wider device pass-through through the Linux driver domain.
- Disk encryption, suspend to RAM, printing, Bluetooth or a browser of its own.
- Program package signatures that prove a publisher, or translations beyond English.
- Broad hardware and application compatibility. I have installed and updated the system on one laptop. The way back for program and runtime files is covered by host tests only. There are also faults in the update and Windows runtime paths.

See [docs/LIMITATIONS.md](docs/LIMITATIONS.md) for the known faults and what is missing for daily use.

Diagnostics are off unless switched on. They contain hardware and system data only, no files, account or network names, or network addresses. Details are in the [privacy notice](https://dotrock.eu/privacy.html). I keep the journal and status at [dotrock.info](https://dotrock.info).

## Run Aurea OS

**Preview 2.1** is the first installation image for download: version 0.2.18 (build 3306), on the [Preview 2.1 release page](../../releases/tag/preview-2.1) with its checksums, the licence notices and the third-party source archive. It starts from a USB stick or in a virtual machine, has no preset account and contains no Windows. I installed it from exactly these files in QEMU with KVM and started the disk three times, the last time after cutting the power. Build 3306 has not been started on a physical machine. The release page has the QEMU command, how to write a stick and the known faults. Preview 3 is reserved for the build in which a hardware graphics driver takes over the display.

The older live image from the [Milestone 1.1 release](../../releases/tag/milestone-1.1) is still there: `AureaOS-Milestone1.1-build02450.img`, `AureaOS-Milestone1.1-tools.zip` and `SHA256SUMS.txt`. The following instructions apply to that image only.

**In QEMU (recommended).** Install QEMU for Windows, put the image and checksums next to the extracted tools and run `Aurea Live VM.cmd`. Log in as `aura` with password `root`. The 1.1 launcher starts a `q35` machine with an Intel IOMMU and an `e1000` card, which is what lets Linux drive the card. Linux hosts and details are in [docs/INSTALL_QEMU.md](docs/INSTALL_QEMU.md).

**On Intel hardware.** Write the image to a USB drive with `Aurea Live boot.cmd`, disable Secure Boot, enable Intel Virtualization Technology and boot the drive in UEFI mode. See [docs/HARDWARE_BOOT.md](docs/HARDWARE_BOOT.md). Build 02450 itself has not been tested on hardware.

The installed system creates your own account during the guided setup. The Preview 2.1 image has no preset account.

## Where I have tested it

| Environment | Build | Result |
|---|---|---|
| QEMU/KVM on Linux | Preview 2.1 (build 3306) | Installation from the published image, three starts from the disk (one after a power cut), Start and the taskbar cards, network, one Linux program in the Shell |
| QEMU | Milestone 2 development builds | Installed system, network and stick updates, program and runtime file updates, recovery partition refresh, damaged download retry |
| ASUS X555LA | Milestone 2 development builds through 3236 | Installed system, network and stick updates, program and runtime file updates, Atheros wireless through Linux, native sound and touchpad, Windows and Linux programs |
| HP EliteBook 840 G8 | 0.2.18 (build 3304), by update | Update over wireless, universal graphics driver switched on and confirmed (35 to 50 frames per second in `display measure`, no comparison with the basic driver yet). Later in the session the processor dropped to 400 MHz, a tenth of its clock, and stayed there across a restart; reports of earlier builds show the same state and I do not know the cause yet. The Intel wireless card lost its connection after about eleven minutes and needed a manual reconnect. Chrome for Linux played a video with crackling sound. |
| QEMU/WHPX on Windows (1.1 launcher) | 02450 | Desktop, Linux and Bash on SoftCPU, `e1000` driven by Linux with an Intel IOMMU |
| QEMU/KVM on Linux, nested VMX | 02450 | Desktop, Linux and Bash on VMX, `e1000` driven by Linux with an Intel IOMMU |
| AMD processors | | Not tested |

## Milestone 1.1 — Linux drives its first device

In build 02450 Zero Core assigns a network card to the Linux guest when an Intel IOMMU (VT-d) is present. The unmodified Linux `e1000` driver runs it and frames cross to Aurea's own network stack. Without usable VMX the guest runs on SoftCPU, Aurea's x86-64 binary translator. I verified those paths in QEMU. Build 02450 has not been booted on hardware.

![Aura terminal with the Linux-driven network card](assets/screenshots/m11-linux-e1000.png)

*Build 02450 in QEMU on Windows (WHPX).*

The 1.1 live image includes Browser, Notepad, Snake Arena and a Freedoom package. Its C: drive is held in memory and nothing persists across a restart. See [docs/LINUX_GUEST.md](docs/LINUX_GUEST.md) and [docs/SOFTCPU.md](docs/SOFTCPU.md).

### GNU Bash and Linux integration

In the Milestone 1.1 image, Linux starts automatically during boot. In the Aura terminal, `bash` opens GNU Bash inside the guest. `exit` or Ctrl+D returns to Aura. Ctrl+] leaves Bash running in the background, and `bash` reattaches.

## SDK & documentation

- [docs/INSTALL_DISK.md](docs/INSTALL_DISK.md) and [docs/UPDATES.md](docs/UPDATES.md) describe the installed system and updates in Milestone 2.
- [docs/PROGRAMS.md](docs/PROGRAMS.md) lists every Windows and Linux program I have tested, sorted by how well it works.
- [docs/LIMITATIONS.md](docs/LIMITATIONS.md) describes the current state and keeps the earlier Milestone 1.1 results.
- [docs/LINUX_GUEST.md](docs/LINUX_GUEST.md) and [docs/SOFTCPU.md](docs/SOFTCPU.md) describe the guest, device assignment, network path and running the guest without VMX in Milestone 1.1.
- [docs/INSTALL_QEMU.md](docs/INSTALL_QEMU.md) and [docs/HARDWARE_BOOT.md](docs/HARDWARE_BOOT.md) cover the Milestone 1.1 live image.
- [docs/SDK.md](docs/SDK.md) and [`sdk/`](sdk): native applications (MIT licence)
- [docs/APPLICATIONS.md](docs/APPLICATIONS.md), [docs/COMMANDS.md](docs/COMMANDS.md), [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) were written for Milestone 1, with some sections updated for 1.1.

## Next

- 0.2.19: a clearer confirmation for the graphics driver, the wireless reconnect on the HP, error messages that name their cause, and the faults listed on the Preview 2.1 release page.
- Start Preview 2.1 from a real stick on both laptops.
- A hardware graphics driver. That build will be Preview 3.

## Runtime licences

[Windows installation media, activation and Linux component licences](docs/RUNTIME_LICENCES.md)

## Developer

Aurea OS is designed and developed by 66773. The SDK is MIT-licensed; the documentation, tools and images are © 66773. The image contains third-party software under its own licences (Linux, GNU Bash, BusyBox, the GNU C Library, the DOOM engine, Freedoom, BearSSL, IBM Plex fonts); see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Their source code is on the release page.

---

**with love by 66773**
