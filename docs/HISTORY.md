# Earlier releases

This page keeps what I wrote for the earlier milestones. The current release is Preview 2.1: see the [README](../README.md) and [GET_STARTED.md](GET_STARTED.md).

| Release | Date | What it was |
|---|---|---|
| [Milestone 1](../../../releases/tag/milestone-1) | 24 November 2026 | First public image |
| [Milestone 1.1](../../../releases/tag/milestone-1.1) | 26 November 2026 | Live image for QEMU, build 2450. Nothing is kept across a restart. |
| [Milestone 2](../../../releases/tag/milestone-1.2) | 26 December 2026 | Notes on the installed system. No image was attached. |
| [Preview 2.1](../../../releases/tag/preview-2.1) | 29 December 2026 | Installation image, 0.2.18, build 3306. The current release; not described on this page. |

## Milestone 2: installation and updates (December 2026)

Milestone 1.1 was a live image for QEMU. The system now installs to a disk, starts from it and updates itself over the network. This is the state I reached on 29 December 2026 with version 0.2.18 (development build 3304).

I tested the update from 0.2.17 to 0.2.18 in QEMU with KVM, over the network with four cores, on two disks. One was freshly installed with 0.2.17. The other was installed with 0.2.15 and had reached 0.2.17 through an update, like my laptops. Both started build 3304 with its driver domain and started again after a power cut. The update replaced 9 files and kept 127. No files were missing. The first build for this version, 3303, passed on the fresh disk and failed on the updated one: the driver domain refused its new files and the system would have come up without Wi-Fi. I did not publish it. I haven't tested 0.2.18 with one core, from a stick or on either laptop.

- **Installation.** The guided setup covers the disk, keyboard, account and network. In 0.2.17, AureaFS V2 stores your files and settings on the system volume. See [docs/INSTALL_DISK.md](INSTALL_DISK.md).
- **A graphics driver to try.** 0.2.18 contains a universal graphics driver that stays off until I switch it on from an administrator shell with `display driver use universal`. If nobody confirms within 20 seconds, the system returns to the firmware display. In QEMU, in a working build from the day before, it was slower than the firmware display (43.8 against 59.0 frames per second, one run). I have not seen it on hardware.
- **Updates over the network.** The system checks an update against a signed list, writes it to the spare start partition and tries the new build once. If it fails to start, the system returns to the previous build. An update can also replace programs and runtime files on the system volume.
- **Updates from a stick.** I can bring an installed system to a newer build without a network and keep the account, files and settings. I used this on my ASUS X555LA to reach 0.2.8, then updated to 0.2.9 over the network. See [docs/UPDATES.md](UPDATES.md).
- **Windows and Linux programs.** Unmodified programs run in their respective runtimes. On the ASUS laptop I ran 7-Zip, the Windows command prompt and the Visual C++ redistributable setup, with their windows on the Horizon desktop. Chrome for Linux has started there too. The Windows runtime needs a Windows installation medium from Microsoft. No image I publish contains Windows or any part of it. Preparing the runtime from an ISO you download or supply yourself is not in the system yet, so the download image will come without Windows programs.
- **Native programs.** Explorer, Settings, Task Manager, Notepad, Gallery, Calendar, Archive, the Aura terminal and the package installer Crown.
- **Wireless and other hardware.** The Linux driver domain drives the Atheros wireless card on the ASUS laptop, and Aurea OS keeps its own network stack. Since build 3235 the driver domain starts with the system. After a restart the laptop was back on its wireless network without my doing anything. Sound and the touchpad work there with native drivers. USB sticks with FAT32 and exFAT can be read and written.

### What it does not show yet

- Graphics acceleration for Direct3D and OpenGL programs.
- Driver packages from the update server and wider device pass-through through the Linux driver domain.
- Disk encryption, suspend to RAM, printing, Bluetooth or a browser of its own.
- Program package signatures that prove a publisher, or translations beyond English.
- Broad hardware and application compatibility. I have installed and updated the system on one laptop. The way back for program and runtime files is covered by host tests only. There are also faults in the update and Windows runtime paths.

See [docs/LIMITATIONS.md](LIMITATIONS.md) for the known faults and what is missing for daily use.

Diagnostics are off unless switched on. They contain hardware and system data only, no files, account or network names, or network addresses. Details are in the [privacy notice](https://dotrock.eu/privacy.html). I keep the journal and status at [dotrock.info](https://dotrock.info).

## Milestone 1.1: Linux drives its first device (November 2026)

In build 02450 Zero Core assigns a network card to the Linux guest when an Intel IOMMU (VT-d) is present. The unmodified Linux `e1000` driver runs it and frames cross to Aurea's own network stack. Without usable VMX the guest runs on SoftCPU, Aurea's x86-64 binary translator. I verified those paths in QEMU. Build 02450 has not been booted on hardware.

![Aura terminal with the Linux-driven network card](../assets/screenshots/m11-linux-e1000.png)

*Build 02450 in QEMU on Windows (WHPX).*

The 1.1 live image includes Browser, Notepad, Snake Arena and a Freedoom package. Its C: drive is held in memory and nothing persists across a restart. See [docs/LINUX_GUEST.md](LINUX_GUEST.md) and [docs/SOFTCPU.md](SOFTCPU.md).

### GNU Bash and Linux integration

In the Milestone 1.1 image, Linux starts automatically during boot. In the Aura terminal, `bash` opens GNU Bash inside the guest. `exit` or Ctrl+D returns to Aura. Ctrl+] leaves Bash running in the background, and `bash` reattaches.

### Running the Milestone 1.1 live image

The image is `AureaOS-Milestone1.1-build02450.img`, with `AureaOS-Milestone1.1-tools.zip` and `SHA256SUMS.txt` on its release page.

**In QEMU (recommended).** Install QEMU for Windows, put the image and checksums next to the extracted tools and run `Aurea Live VM.cmd`. Log in as `aura` with password `root`. The 1.1 launcher starts a `q35` machine with an Intel IOMMU and an `e1000` card, which is what lets Linux drive the card. Linux hosts and details are in [docs/INSTALL_QEMU.md](INSTALL_QEMU.md).

**On Intel hardware.** Write the image to a USB drive with `Aurea Live boot.cmd`, disable Secure Boot, enable Intel Virtualization Technology and boot the drive in UEFI mode. See [docs/HARDWARE_BOOT.md](HARDWARE_BOOT.md). Build 02450 itself has not been tested on hardware.
