# Aurea OS

I’m Roman. I’m building a desktop where I’d like to use native, Linux and Windows apps side by side. Aurea boots its own kernel, Zero Core.

**Where’s the source?** I keep the kernel private. This repo has previews, documentation, tools and the SDK. I’m figuring out which parts I could open source.

**Who wrote the code?** AI wrote most of it. I use a lot of different AI tools. I decide how the system should work and test what happens on real machines.

**Preview 2.1 · 0.2.18 · build 3306**  
[Download](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) · [Install in QEMU](docs/GET_STARTED.md) · [Known issues](docs/LIMITATIONS.md)

You can try the desktop and Shell in a fresh VM. The Linux guide includes a small test you can run in the Shell. The Windows apps in my video use a separate runtime that isn’t included here. Use an empty virtual disk. Installation erases the disk you select.

[Try the features](docs/preview-2.1/TRY.md) · [Match the video](https://dotrock.info/video.html) · [How I build Aurea](https://dotrock.info/about.html) · [Report a result](https://github.com/K66773/AureaOS/issues)

## Source

Four different things get called “the source”. Here is which is which.

| What | Where | What it contains |
|---|---|---|
| This repository | [github.com/K66773/AureaOS](https://github.com/K66773/AureaOS) | Documentation, the QEMU launchers in [`tools/`](tools), the SDK in [`sdk/`](sdk) (MIT licence) and the release pages. No kernel, no desktop source. |
| “Source code (zip)” and “Source code (tar.gz)” on a release | Added by GitHub to every release | A copy of this repository at that tag. It is not the source of the operating system. |
| `AureaOS-Preview-2.1-third-party-source.tar` | [Preview 2.1 release](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | Source of the third-party software in the image, such as the Linux kernel of the driver domain. `THIRD_PARTY_NOTICES.txt` names the licences and the points I could not prove. |
| Zero Core, Horizon and the rest of Aurea OS | Private | Not published. I’m looking at which parts I could open source. |

## What is in Preview 2.1

- Installation on a disk, with a guided setup for keyboard, account and network.
- The Horizon desktop with Explorer, Settings, Task Manager, Device Manager, Notepad, Calendar, Gallery, Player and the Shell.
- The Shell with a script language: variables, conditions, loops, functions, pipelines and `.script` files.
- Signed updates over the network. A build that fails to start is replaced by the previous one.
- A Linux driver domain for devices without a driver of their own, such as wireless cards.
- A Linux runtime for unmodified Linux programs, with an installer for `.deb` packages and AppImages. Not every package works.
- Crown, the package installer for native programs.
- A universal display driver. It is off until you switch it on, and it is not a hardware driver.

## What is not

- **Windows programs.** They need a separate Windows runtime built from your own Windows installation medium. That step is not in the image. No image I publish contains Windows. Running QEMU on a Windows PC doesn’t add it.
- A hardware graphics driver and graphics acceleration.
- Disk encryption, suspend, printing, Bluetooth, translations.
- Broad hardware support. Preview 2.1 has not been started on a physical PC.

## Results

Version 0.2.18 exists as two builds: 3304 is the update my HP laptop received, 3306 is the image you can download. A result belongs to a build, a kind of delivery and a test setup together. These are my own reports. [All records with their sources](docs/RESULTS.md).

<!-- results:start (written by the data file, see docs/RESULTS.md) -->
| Build and setup | Reported tests | In short |
|---|---|---|
| Preview 2.1 · 0.2.18 · build 3306 · QEMU with KVM on Linux | 5 passed, 1 passed in part, 2 failed, 1 not tested | Installation, three starts from the disk, desktop panels, virtual network, one Linux command. A Linux program started from a script timed out. |
| Preview 2.1 · 0.2.18 · build 3306 · QEMU on Windows 11 | 2 passed, 3 not tested | Installation with the launcher, account, desktop, Shell scripts. No Linux program was started there. |
| Preview 2.1 · 0.2.18 · build 3306 · everything else | 1 not tested, 3 unavailable in this build | Not started on a physical PC. No Windows runtime, no hardware graphics driver and no DirectFS launch path in this image. |
| 0.2.18 · build 3305 · update test in a virtual machine | 1 passed | The update path. Build 3305 differs from 3306 only in its label. |
| 0.2.18 · build 3304 · update on the HP EliteBook 840 G8 | 2 passed, 1 passed in part, 2 failed | Same version, different build. Wi-Fi dropped after about eleven minutes and did not reconnect by itself. |
| 0.2.17 · build 3263 · ASUS X555LA and HP EliteBook 840 G8 | 2 passed | Both booted with the firmware display. |
| Milestone 1.1 · build 2450 · live image | 2 passed, 1 not tested | The older live image. QEMU only. |
<!-- results:end -->

“Not tested” means nobody ran it on that setup. “Unavailable in this build” means the image doesn’t contain it. Neither is a failure and neither is a pass.

## Documentation by task

| I want to | Read | Written for |
|---|---|---|
| Install it and reach the desktop | [GET_STARTED.md](docs/GET_STARTED.md), [Windows launcher](tools/preview-2.1) | Preview 2.1, build 3306 |
| Check the preview myself, step by step | [preview-2.1/TRY.md](docs/preview-2.1/TRY.md) | Preview 2.1, build 3306 |
| Know what a part does and what I can check | [COMPONENTS.md](docs/COMPONENTS.md) | Preview 2.1, with the build named where it differs |
| Use the Shell and write a script | [SHELL.md](docs/SHELL.md) | Build 3306 |
| See every result with its setup | [RESULTS.md](docs/RESULTS.md), [releases/](docs/releases) as JSON | All public builds |
| Know what is broken or missing | [LIMITATIONS.md](docs/LIMITATIONS.md), [Issues](https://github.com/K66773/AureaOS/issues) | Preview 2.1, then older builds |
| Understand updates and the way back | [UPDATES.md](docs/UPDATES.md) | 0.2.9 to 0.2.18; the current update is 0.2.22 |
| Read about the disk layout and AureaFS | [INSTALL_DISK.md](docs/INSTALL_DISK.md) | 0.2.9 and later |
| Read about the kernel, the Linux guest and SoftCPU | [ARCHITECTURE.md](docs/ARCHITECTURE.md), [LINUX_GUEST.md](docs/LINUX_GUEST.md), [SOFTCPU.md](docs/SOFTCPU.md) | Milestone 1 and 1.1 |
| See which Windows and Linux programs I tried | [PROGRAMS.md](docs/PROGRAMS.md), [RUNTIME_LICENCES.md](docs/RUNTIME_LICENCES.md) | Development builds, each entry dated |
| Write a native program | [SDK.md](docs/SDK.md), [`sdk/`](sdk) | Milestone 1, build 2416; not rebuilt against 3306 |
| Start the older live image | [INSTALL_QEMU.md](docs/INSTALL_QEMU.md), [HARDWARE_BOOT.md](docs/HARDWARE_BOOT.md), [COMMANDS.md](docs/COMMANDS.md) | Milestone 1.1, build 2450. The command reference is from build 2416. |
| Look up earlier releases | [HISTORY.md](docs/HISTORY.md) | All |

The journal and the status page are at [dotrock.info](https://dotrock.info).

## Next

- 0.2.19: a clearer confirmation for the display driver, the wireless reconnect on the HP, Linux programs started from scripts, error messages that name their cause.
- Start Preview 2.1 from a real stick on both laptops.
- A hardware graphics driver. That build will be Preview 3. It has no date.

## Diagnostics

Diagnostics are off unless you switch them on. They contain hardware and system data only: no files, no account or network names, no network addresses. See the [privacy notice](https://dotrock.eu/privacy.html).

## Licence

The SDK is MIT-licensed. The documentation, tools and images are © 66773. The image contains third-party software under its own licences; see `THIRD_PARTY_NOTICES.txt` and the source archive on the release page, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the Milestone 1.1 image.

---

**with love by 66773**
