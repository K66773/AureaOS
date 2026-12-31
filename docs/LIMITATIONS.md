# Limitations

**Aurea OS is an experimental developer preview. It is not suitable for daily use.**

## Preview 2.1 (version 0.2.18, build 3306)

Preview 2.1 is the installation image for download. I checked it in QEMU with KVM on four cores. Build 3306 has not been started on a physical machine; what I saw on my laptops was build 3304, the same version with a differently built driver kernel.

**Added on 31 December 2026: QEMU on Windows.** The line “Not tested with this image: … QEMU on Windows” below was written before I ran that test, and it stayed in after I had. On 29 December 2026 I installed build 3306 with the launcher in [`tools/preview-2.1`](../tools/preview-2.1) in QEMU 11 on Windows 11: installation, first start, my own account, the desktop and Shell scripts. That much is tested. Not tested on the Windows host: Linux programs, repeated starts and the network. Windows is the host in that test. The image contains no Windows runtime, so no Windows program runs inside Aurea OS there. Every record is in [RESULTS.md](RESULTS.md).

| Fault | Effect |
|---|---|
| Graphics driver trial | `display driver use universal` asks for a confirmation with F5 within 20 seconds and shows no countdown. On laptops F5 may need the Fn key. The picture does not visibly change. After three trials without confirmation the driver is locked until `display driver use basic`. |
| Device page | Settings still shows "Basic display" while the universal driver is active. |
| Disk that answers too late | If a disk does not answer for about 30 seconds, drive C: stays read-only until the next restart, without a message. A running update then ends with "permission was not granted". |
| Shutdown | Can be refused with "busy" shortly after the start, while the volume is being checked. |
| Wireless on the HP EliteBook 840 G8 | The Intel card lost its carrier after about eleven minutes and did not reconnect by itself. Disconnecting and connecting again in Settings, or a restart, brings it back. The cause of the drop is not known. |
| Chrome for Linux on the HP | Sound crackles and video stutters. |
| Linux programs from scripts | `run --runtime linux` and `jobs start linux` do not work in 0.2.18. A script that uses them waits until its time limit and ends with `timeout`. Typing `linux-app` into the Shell window works. |
| Clock card | Shows the date in German in an otherwise English system. |
| Processor clock on the HP EliteBook 840 G8 | At times the processor runs at 400 MHz instead of about 3,900, and everything stays slow, also across a restart. The system does not report it. Seen with several builds since 0.2.11; cause unknown. |
| Desktop pauses | The desktop stops for 0.3 to 0.4 seconds now and then while the program list waits for the file system. New in 0.2.18. |

Not tested with this image: one core, a real USB stick, AMD processors, and on a Windows host everything beyond installation, account, desktop and Shell scripts.

Not in this image: a Windows runtime, a hardware graphics driver, graphics acceleration and the newer DirectFS launch path.

## Earlier state: Milestone 2 (version 0.2.9)

This is the state I reached on 27 December 2026 with version 0.2.9 (development build 3236). I have installed and updated the system on my ASUS X555LA. The HP EliteBook 840 G8 has run earlier builds only. Everything else was checked in QEMU.

### Known faults

| Fault | Effect and current state |
|---|---|
| Slow downloads | About 200 KB/s in a virtual machine, below what the line allows. |
| Previous build lost after a damaged download | The spare start partition is emptied before the download is checked. The running system is not touched, but the previous build as the way back is lost. I have corrected the order in the source. The correction is not in a build yet. |
| First press of "Update" on the installation stick | Can answer "The disk could not be read. Try again in a moment." The second press works. |
| Windows stops responding | In one of two runs in a virtual machine, Windows stopped responding after its start. Aurea OS stayed usable. |
| Name resolution in the Windows runtime | Setups that need it fail (Office setup). |

Taking program and runtime files back when a new build does not start is covered by host tests only. See [UPDATES.md](UPDATES.md) for what I have verified.

### What is still missing for daily use

- **Graphics acceleration.** Everything is drawn in software. Direct3D and OpenGL programs have to wait for acceleration.
- Driver packages from the update server and device pass-through for more than the wireless card.
- Disk encryption, suspend to RAM, printing and Bluetooth.
- The Windows runtime for everyone. It needs a Windows installation medium from Microsoft, and no image I publish contains one. The step that takes an ISO you download or supply and prepares the runtime from it is not built yet.
- A browser of its own.
- Package signatures that prove a publisher. The two program package formats in use check a keyed checksum whose key is in the source and the SDK. It detects a damaged file. Every publisher is shown as unknown. The next format checks a real signature against publisher keys, but is not the default yet. System updates have their own signing key, which is not in the source.
- Translations. The system is English only.

## Milestone 1.1 (build 02450)

**Aurea OS Milestone 1.1 is an experimental developer preview. It is not suitable for daily use.**

**Build 02450 has been tested in QEMU only.** Nothing in this section, good or bad, has been checked on a physical machine for this build. UI bugs, latency and missing functionality are expected. This section lists what I know about. There are certainly more defects.

### Known defects

Seen with build 02450:

| Defect | Effect | Workaround |
|---|---|---|
| Driver-service messages in Bash | The first `bash` shows the guest driver service's start-up lines (module requests, bound devices, an `aurea-i2c` probe error) above the prompt. | Ignore them, or press Enter. |
| `http get` into protected folders | Writing to the root of C: fails with `http get FAIL status=-4 http=200`: the download worked, the file could not be written there. | Save into your user folder, for example `C:/Users/Aura/file.html`. |
| The guest's I2C module fails to load in QEMU | `aurea_driver_i2c` finds no touchpad controller and reports `No such device`. | Expected without an I2C touchpad. |

Seen with Milestone 1 (build 02416) and not rechecked:

| Defect | Effect | Workaround |
|---|---|---|
| Occasional freeze shortly after login | In one of about ten sessions of build 02416 the system stopped responding within a minute of login. It did not happen in twelve sessions of 02450, but the cause was never found, so I can't rule it out. | Close QEMU and start again. |
| Loader rejects ELF segments that share a page | Programs not linked with the SDK's `linker/user.ld` can fail with `EXEC-0x0120`. | Link with the SDK linker script. |
| `mount` does not attach file systems | `mount <device> <letter>` only records an entry; the drive cannot be browsed. | None. |
| `power shutdown` under KVM | In one test the VM did not power off. | Close the QEMU window. |
| Dropped keystrokes | Fast typing into the Run dialog lost characters. | Start programs from the terminal. |

### Boot performance

With the 1.1 launcher on one Windows 11 host (QEMU 11.0, WHPX, one virtual CPU), the desktop's main loop started about 34 seconds after QEMU started, in every one of ten sessions. The Linux guest on SoftCPU was ready 2.5–2.7 seconds after the domain started. Under nested KVM, Linux on VMX was ready 11–17 seconds after boot. These are single-host observations, not benchmarks.

The shipped configuration logs at trace level to the serial port, which costs time.

### Graphics and frame pacing

- Everything is drawn in software into the UEFI framebuffer. There is no GPU driver and no acceleration.
- The resolution is whatever the firmware (or QEMU's EDID) provides; it cannot be changed at runtime.
- Window dragging, resizing and full-screen redraws are slow, and frame pacing is uneven.
- Visual glitches and inconsistent window behaviour are expected.

### Input

- German QWERTZ is the default layout; US QWERTY is available per session with `keyboard layout set ENG`. No other layouts, no IME, no dead keys.
- Input latency is noticeable, especially while the desktop redraws.
- Laptop touchpads (I2C-HID) do not work.

### Programs

- Native applications run in Ring 3. Browser, Notepad, Snake Arena and the Freedoom package (install and start) were exercised with build 02450.
- Only one native program runs at a time.
- The desktop and system applications run in kernel mode.

### File systems and storage

- The release image keeps C: in memory. Nothing survives a shutdown, including installed packages.
- AureaFS is implemented but not used by the release image.
- USB mass storage is detected but no file system on it is mounted.
- File system performance has not been measured for this release.

### Drivers

- **Through Linux:** network only. In 02450 the Linux guest drives an assigned network card when an Intel IOMMU (VT-d) is present; verified with QEMU's `e1000` under WHPX and KVM. Wi-Fi, storage, input and audio do not go through Linux yet.
- **Native:** the UEFI framebuffer, PS/2 keyboard, USB UHCI and xHCI with HID and mass-storage devices, Intel e1000 Ethernet (used when no IOMMU is present), AHCI, NVMe (detection), AC97 and HD Audio, and ACPI power control. Audio was not verified for this release.
- There is no support for GPUs, Wi-Fi, Bluetooth devices, webcams or card readers, even where commands or settings for those areas exist.

### SMP

The release configuration starts one CPU (`boot.cores=1`). Milestone 1 ran on four virtual CPUs in QEMU with `boot.cores=all`; I have not retested that with 02450. Multi-core operation has not been tested on hardware or in long runs.

### SoftCPU

Included since 1.1, used for the Linux guest when VMX is not usable. Its translation cache is not W^X, and its isolation has not been audited. See [SOFTCPU.md](SOFTCPU.md).

### Memory management

1 GiB of guest memory is the tested configuration. Memory released by applications is not returned to the system until they exit.

### Crash handling

A kernel fault stops the system with a red error screen that shows the error name, fault address and registers. Details are written to the serial log. There is no automatic restart and no crash dump file.

### Security

Milestone 1.1 is not a hardened operating system. Do not store sensitive data in it, and do not use it as your primary computing environment.

| Area | State in Milestone 1.1 |
|---|---|
| Ring 0 / Ring 3 separation | Exists for external applications. The desktop and system applications run in Ring 0. |
| Memory isolation | Per-process address spaces and NX for user stacks. Protection of kernel memory from user code has not been systematically tested. |
| Process permissions | Processes have roles, integrity levels and protection flags. Not audited. |
| Accounts | The development account `aura` is an administrator, with a public password (`root`). |
| Password storage | Salted SHA-256, a single iteration. Not a password-hashing function such as Argon2 or bcrypt. |
| Encryption | None. No storage encryption. |
| Package integrity | Packages carry an integrity check with a development key. It detects damaged files, not untrusted authors. |
| Linux guest | Runs on VMX with EPT, or on SoftCPU. An assigned device's DMA is confined by the IOMMU. None of it has been audited or tested against a hostile guest. |
| Boot | Unsigned boot loader and kernel; Secure Boot must be off. |
| Network | No firewall. `http get` uses plain HTTP. TLS was not verified for this release. |

No malware resistance is claimed, and the planned architecture does not make the current build secure.
