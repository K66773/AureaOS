# Results by build

Reviewed 31 December 2026. This page is written from one data file together with the tables on [dotrock.info](https://dotrock.info/status.html) and in the [README](../README.md). The same records are in [releases/](releases) as JSON, one file per published image.

These are my own reports. Each row names where it was written down. Nobody else has confirmed them yet. If you repeat one, [tell me what happened](https://github.com/K66773/AureaOS/issues).

## Which build is which

Version 0.2.18 exists as two builds. The update my HP laptop received is build 3304. The image you can download is build 3306. A result belongs to a build, a kind of delivery and a test environment together.

| Label | What it is | What it is used for |
|---|---|---|
| Preview 2.1 · 0.2.18 · build 3306 | Installation image | The download and its guide. QEMU on Linux and QEMU on Windows each have their own results. |
| 0.2.18 · build 3304 | Update | The update my HP laptop received. Driver and Wi-Fi observations, with their limits. |
| 0.2.17 · build 3263 | Update | Earlier laptop and VM tests. Each test names its device. |
| Milestone 1.1 · build 2450 | Live image | The older live image: the boot video, a live start in QEMU and the archive. |
| Development build | Development build, not public | My own working state. A result from it carries its real build number in its test report. |
| Preview 3 | Target, not public | The target for display output through a hardware driver. No date. |

## What the words mean

| Word | Meaning |
|---|---|
| Included | The part is in the build. This says nothing about a test. |
| Unavailable in this build | The part is not in the build. There is nothing to test. |
| Passed | I ran it and saw the expected result. The row links to the report. |
| Passed in part | I ran it. Part of the expected result was missing. The row says which part. |
| Failed | I ran it and did not see the expected result. |
| Not tested | I have not run it in this setup. It may work. I do not know. |

## The download

| File | Size | SHA-256 |
|---|---|---|
| [AureaOS-Preview-2.1-build03306.zip](https://github.com/K66773/AureaOS/releases/download/preview-2.1/AureaOS-Preview-2.1-build03306.zip) | 284 MiB (297,887,901 bytes) | `0d7fdd957de0ac48c060d1199004d07c44d74cfaecbf3cb67efa62fe2e27c53d` |
| AureaOS-Preview-2.1-build03306.img (inside the ZIP) | 3.35 GiB (3,595,567,104 bytes) | `e7c55663a4287b5786f0eaa38063899c926f558ca15edba71b40d0cc65e64e9d` |
| [SHA256SUMS.txt](https://github.com/K66773/AureaOS/releases/download/preview-2.1/SHA256SUMS.txt) | 401 bytes | `2efa7266b5d8a630e60c62b43857ea1c6690e0f43caea0ab399b4d93a98ad03b` |
| [THIRD_PARTY_NOTICES.txt](https://github.com/K66773/AureaOS/releases/download/preview-2.1/THIRD_PARTY_NOTICES.txt) | 3.8 MiB (3,961,390 bytes) | `47b8f30478028f168145a6ae7e8453e7288d32015dca61cea767ff28c5f6250b` |
| [AureaOS-Preview-2.1-third-party-source.tar](https://github.com/K66773/AureaOS/releases/download/preview-2.1/AureaOS-Preview-2.1-third-party-source.tar) | 1.37 GiB (1,467,596,800 bytes) | `2967c38875b2d25dd3333802e1e549f772a725de04125a28d5defd16d0cd279b` |

The installer needs an empty virtual disk of 16 GiB (17,179,869,184 bytes) in the documented setups. GitHub lists the ZIP as 284 MB. It counts in units of 1,048,576 bytes, which this page writes as MiB.

## Results

### Preview 2.1 · 0.2.18 · build 3306 · QEMU with KVM on Linux

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Install from the published ZIP to an empty 16 GiB virtual disk and create an account | Ubuntu 24.04, QEMU 8.2.2, KVM, 4 virtual CPUs | **Passed** | Installed in 111 seconds and created the account. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | [Steps](GET_STARTED.md#3-virtual-machine-on-linux-qemu-with-kvm) |
| Start three times: after the installation, after a restart and after cutting the power | Ubuntu 24.04, QEMU 8.2.2, KVM, 4 virtual CPUs | **Passed** | All three starts reached the desktop as build 3306. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | [Steps](preview-2.1/TRY.md#3-install-and-start-from-the-new-disk) |
| Open Start, Quick Settings, Network, Sound and the clock | Ubuntu 24.04, QEMU 8.2.2, KVM, 4 virtual CPUs | **Passed** | Each panel opened and was looked at. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | [Steps](preview-2.1/TRY.md#check-the-build-and-the-desktop) |
| Resolve a name and open a TCP connection from Aurea OS and from the runtime relay | Ubuntu 24.04, QEMU 8.2.2, KVM, 4 virtual CPUs | **Passed** | Name resolution and a TCP connection worked from both. This is a virtual network card, not Wi-Fi. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | [Steps](COMPONENTS.md#network-in-a-virtual-machine) |
| `linux-app /bin/uname -a` | Ubuntu 24.04, QEMU 8.2.2, KVM, 4 virtual CPUs | **Passed** | Printed the line of the Linux 6.18 guest and returned to the prompt. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | [Steps](preview-2.1/TRY.md#run-one-linux-program) |
| Send 52 inputs from the Shell guide and compare each output | Linux host, QEMU, KVM | **Passed in part** | 51 of 52 matched. The one that did not is the Linux program started from a script. | [29 December 2026](https://dotrock.info/journal/2026-12-29-z-the-shell-guide-and-a-wrong-sentence.html) | [Steps](SHELL.md#learn-it-in-ten-minutes) |
| `run --runtime linux -- /bin/cat` | Linux host, QEMU, KVM | **Failed** | The script waited until its time limit and ended with timeout. Known fault in 0.2.18. | [29 December 2026](https://dotrock.info/journal/2026-12-29-z-the-shell-guide-and-a-wrong-sentence.html) | [Steps](SHELL.md#applications) |
| `jobs start linux -- <program>` | Linux host, QEMU, KVM | **Failed** | Reported with the same fault as run --runtime linux. The journal does not describe a separate run of this form. | [29 December 2026](https://dotrock.info/journal/2026-12-29-z-the-shell-guide-and-a-wrong-sentence.html) | [Steps](SHELL.md#script-commands) |
| Run the four inputs that need the password prompt (-su, get su) | Linux host, QEMU, KVM | **Not tested** | The test channel cannot see the password prompt. These need a run by hand. | [29 December 2026](https://dotrock.info/journal/2026-12-29-z-the-shell-guide-and-a-wrong-sentence.html) | No public steps yet |

### Preview 2.1 · 0.2.18 · build 3306 · QEMU on Windows 11

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Install with the launcher, start from the virtual disk, create an account, reach the desktop | Windows 11, QEMU 11, WHPX, or TCG if WHPX is unavailable (the report does not say which ran), 4 virtual CPUs | **Passed** | Installation, first start, account and desktop. | [29 December 2026](https://github.com/K66773/AureaOS/blob/main/tools/preview-2.1/README.md) | [Steps](preview-2.1/TRY.md#2a-windows-host) |
| Run Shell scripts | Windows 11, QEMU 11, WHPX, or TCG if WHPX is unavailable (the report does not say which ran), 4 virtual CPUs | **Passed** | Shell scripts ran. The report does not list the individual scripts. | [29 December 2026](https://github.com/K66773/AureaOS/blob/main/README.md) | [Steps](preview-2.1/TRY.md#try-a-path-with-spaces-and-a-small-script) |
| `linux-app /bin/uname -a` | Windows 11, QEMU 11, WHPX, or TCG if WHPX is unavailable (the report does not say which ran), 4 virtual CPUs | **Not tested** | No Linux program was started on the Windows host. | [29 December 2026](https://github.com/K66773/AureaOS/blob/main/tools/preview-2.1/README.md) | [Steps](preview-2.1/TRY.md#run-one-linux-program) |
| Start again after a restart and after cutting the power | Windows 11, QEMU 11, WHPX, or TCG if WHPX is unavailable (the report does not say which ran), 4 virtual CPUs | **Not tested** | The Windows-host report covers one start from the disk. | [29 December 2026](https://github.com/K66773/AureaOS/blob/main/tools/preview-2.1/README.md) | No public steps yet |
| Resolve a name and open a TCP connection | Windows 11, QEMU 11, WHPX, or TCG if WHPX is unavailable (the report does not say which ran), 4 virtual CPUs | **Not tested** | The Windows-host report says nothing about the network. | [29 December 2026](https://github.com/K66773/AureaOS/blob/main/tools/preview-2.1/README.md) | No public steps yet |

### Preview 2.1 · 0.2.18 · build 3306 · not in this image, or not run on a PC

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Write the image to a stick, start a PC from it and install | Any PC | **Not tested** | Build 3306 has not been started on a physical machine. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | [Steps](GET_STARTED.md#4-usb-stick-on-a-computer) |
| Run a Windows application inside Aurea OS | Any host | **Unavailable in this build** | The Windows runtime is not in the image. Running QEMU on a Windows PC does not add it. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | No public steps yet |
| Drive the display with a hardware graphics driver | Any PC | **Unavailable in this build** | No hardware graphics driver and no graphics acceleration in this build. That is the target of Preview 3. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | No public steps yet |
| Start an installer through the newer DirectFS launch path | Any host | **Unavailable in this build** | That launch path exists in my development setup only. | [31 December 2026](https://dotrock.info/status.html#directfs) | No public steps yet |

### 0.2.18 · build 3305 · update test in a virtual machine

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Update a disk installed with 0.2.15 and updated to 0.2.17, then cut the power | Linux host, QEMU, KVM | **Passed** | 316 seconds, 9 files replaced, 127 kept, a clean start after the power cut. Build 3305 differs from 3306 in its label only. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | No public steps yet |

### 0.2.18 · build 3304 · update on the HP EliteBook 840 G8

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Take the update from 0.2.17 over Wi-Fi and start it | HP EliteBook 840 G8 | **Passed** | The update arrived over Wi-Fi and started. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | No public steps yet |
| Stay connected over Wi-Fi | HP EliteBook 840 G8 | **Failed** | Connected, lost the carrier after about eleven minutes and did not reconnect by itself. Reconnecting in Settings, or a restart, brought it back. Cause unknown. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | No public steps yet |
| `display driver use universal` | HP EliteBook 840 G8 | **Passed** | Stayed active after the fourth trial. Three earlier trials fell back because the confirmation is easy to miss. This is not a hardware driver and says nothing about acceleration. | [29 December 2026](https://dotrock.info/journal/2026-12-29-preview-2-1-is-the-first-image-to-install.html) | No public steps yet |
| Play a video in Chrome for Linux | HP EliteBook 840 G8 | **Passed in part** | The video played. The sound crackled and the picture stuttered. | [29 December 2026](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) | No public steps yet |
| Keep the processor at its normal clock through a session | HP EliteBook 840 G8 | **Failed** | From the 61st minute the processor ran at 400 MHz and stayed there across a restart. Seen with several builds since 0.2.11. Cause unknown. | [29 December 2026](https://dotrock.info/journal/2026-12-29-preview-2-1-is-the-first-image-to-install.html) | No public steps yet |

### 0.2.17 · build 3263 · laptops

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Start the laptop and read the display driver the system reports | ASUS X555LA | **Passed** | Booted with the firmware display. | [28 December 2026](https://dotrock.info/journal/2026-12-28-zz-0-2-17-calendar.html) | No public steps yet |
| Start the laptop and read the display driver the system reports | HP EliteBook 840 G8 | **Passed** | Booted with the firmware display. | [28 December 2026](https://dotrock.info/journal/2026-12-28-zz-0-2-17-calendar.html) | No public steps yet |

### Milestone 1.1 · build 2450 · live image

| Test | Setup | State | What I saw | Report | How to repeat it |
|---|---|---|---|---|---|
| Start the live image, open Bash in the Linux guest, use the network | Windows 11, QEMU 11.0, WHPX, 1 virtual CPU | **Passed** | Desktop, the Linux guest on SoftCPU with Bash, and ping, DHCP, an HTTP request and the Browser through the guest's e1000 driver. | [26 November 2026](https://github.com/K66773/AureaOS/releases/tag/milestone-1.1) | [Steps](INSTALL_QEMU.md) |
| Start the live image and let the Linux guest bind the network card | Linux host, QEMU, KVM | **Passed** | The Linux guest ran with Intel VT-x, bound the network card, and DHCP worked. | [26 November 2026](https://github.com/K66773/AureaOS/releases/tag/milestone-1.1) | [Steps](INSTALL_QEMU.md) |
| Start a PC from the live image | Any PC | **Not tested** | Build 2450 has not been started on a physical machine. | [26 November 2026](https://github.com/K66773/AureaOS/releases/tag/milestone-1.1) | [Steps](HARDWARE_BOOT.md) |

