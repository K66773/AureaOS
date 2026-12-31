# Components and what you can check

**Written for Preview 2.1 · 0.2.18 · build 3306.** Where an entry describes another build, it says so.

Each entry names one task, the build, what you need, the rights it asks for, the steps, what to look for, what to do if it differs, the way back and where my result comes from. “Not tested” means I have no report for that setup. The records behind every result are in [RESULTS.md](RESULTS.md).

The source of Zero Core and Horizon is private. This page describes what you can see from the outside. Start with [the test guide](preview-2.1/TRY.md) if you have not installed the preview yet.

[Desktop](#desktop) · [Shell](#shell-rights-and-scripts) · [Kernel](#kernel-boot-memory-and-processes) · [Storage](#storage-aureafs-v3-and-directfs) · [Linux driver domain](#linux-driver-domain-and-hotboxes) · [Linux programs](#linux-programs) · [Windows programs](#windows-programs) · [SoftCPU](#softcpu) · [Network in a VM](#network-in-a-virtual-machine) · [Wi-Fi](#wi-fi-on-a-laptop) · [Audio](#audio) · [Graphics](#graphics-and-display-drivers) · [Devices](#device-management) · [Updates and Crown](#crown-updates-and-recovery) · [Diagnostics](#diagnostics-and-reporting-a-fault) · [Native programs](#native-programs-and-the-sdk) · [Older versions](#older-versions)

## Desktop

Horizon is the desktop: Start, the taskbar, windows and the programs that come with the system.

| | |
|---|---|
| Task | Open Start, Quick Settings, the network panel, the sound panel and the clock, and close each one. |
| Build | 3306 |
| You need | An installed Preview 2.1 and your own account. |
| Rights | None. |
| Steps | Click Start at the left of the taskbar. Click the network, sound and clock entries at the right, one after the other. Close each panel before opening the next. |
| Look for | Each panel opens with its content and closes again. |
| If it differs | Note which panel stayed empty or did not open, and the build `ver` shows. The clock card shows the date in German in an otherwise English system. That fault is known. |
| Way back | Nothing is changed. |
| My result | Passed in QEMU with KVM on Linux. On the Windows host I reached the desktop and did not report the panels one by one. [Records](RESULTS.md#results) |

**Explorer, Settings, Notepad, Calendar, Task Manager.** They are in the image and open from Start. I have no separate report for them in build 3306. What I have is from build 3263, an update: Calendar kept an appointment across a restart and showed its reminder ([journal entry](https://dotrock.info/journal/2026-12-28-zz-0-2-17-calendar.html)). To try the same in 3306, enter an appointment a few minutes ahead, shut down from Start, start again and sign in. A saved file in Notepad can be checked the same way: save into your Documents folder, restart, open it. If you try it, [tell me what happened](https://github.com/K66773/AureaOS/issues).

Settings can show a stale label: it still says “Basic display” while the universal display driver is active. Use `display driver status` in the Shell for that.

## Shell, rights and scripts

The Shell is the command window. Older builds called it Aura Shell or terminal. [SHELL.md](SHELL.md) is the guide for build 3306. [COMMANDS.md](COMMANDS.md) describes Milestone 1, build 2416, and is kept for the older images.

| | |
|---|---|
| Task | Run a script that receives an argument with a space in it. |
| Build | 3306 |
| You need | An installed Preview 2.1. |
| Rights | None. The file is written into your own Documents folder. |
| Steps | Follow [Try a path with spaces and a small script](preview-2.1/TRY.md#try-a-path-with-spaces-and-a-small-script). |
| Look for | `one value` and `two`, each on its own line. |
| If it differs | Copy the line you typed and the first line that differs. Check the quotes: the single quotes belong around the script text. |
| Way back | Delete the folder `Shell notes` in Documents. |
| My result | Passed on both hosts. On the Linux host I also sent 52 inputs from the Shell guide: 51 matched. The one that did not is a Linux program started from a script. [Records](RESULTS.md#results) |

**Rights.** A signed-in administrator starts with normal rights. `get su` asks for the password and gives this window administrator rights; `get user` or `auth drop` gives them up. Look for `(su)` in the prompt. A script cannot give itself administrator rights. I have not seen the `-su` examples work to the end, so they count as not tested.

**Two script forms that do not work in 0.2.18.** `run --runtime linux -- <program>` and `jobs start linux -- <program>` wait until the script’s time limit and end with `timeout`. Type `linux-app <program>` into the Shell window instead. See [Linux programs](#linux-programs).

## Kernel, boot, memory and processes

Zero Core is my own kernel. It is not Linux. It starts through UEFI with its own boot loader, schedules processes and threads, gives every program its own address space and checks every request a program makes. [ARCHITECTURE.md](ARCHITECTURE.md) describes it for Milestone 1; parts of that page are older than this build.

| | |
|---|---|
| Task | See that the installed system is the build you downloaded, and that it survives a restart. |
| Build | 3306 |
| You need | An installed Preview 2.1. Secure Boot off on a PC; in QEMU the guide’s firmware files. |
| Rights | None. |
| Steps | Open the Shell and enter `ver`. Shut down from Start, start from the installed disk again and enter `ver` once more. |
| Look for | `0.2.18` and `3306` both times, and the desktop after sign-in. |
| If it differs | If the installer appears again, the VM started from the installer image. Use the installed-boot step of the guide. |
| Way back | Nothing is changed. |
| My result | Three starts from the disk on the Linux host, one of them after cutting the power: passed. Repeated starts on the Windows host: not tested. [Records](RESULTS.md#results) |

What you cannot check from outside: the kernel source, and how well kernel memory is protected from programs. The system is not hardened. Do not keep anything in it that matters to you.

## Storage: AureaFS, V3 and DirectFS

An installed system has an EFI partition, two start partitions that take turns, a recovery partition, a log partition and the system volume. [INSTALL_DISK.md](INSTALL_DISK.md) has the table.

These are three separate statements:

1. **The system volume of build 3306 is AureaFS V2.** That is what the installer creates.
2. **Since 0.2.18 the system can read V3 volumes.** I have no public test you can repeat for that, because the preview does not create a V3 volume.
3. **V3 as the system volume, and starting programs through the newer DirectFS path, are not in Preview 2.1.** Both exist in my development setup only.

**A correction about DirectFS.** I got ahead of myself when I called it zero-copy. In my development setup I can start an installer without first copying the entire file into the runtime. Data still gets copied along the way. That launch path isn’t in Preview 2.1.

| | |
|---|---|
| Task | See what the installer will write to before it writes. |
| Build | 3306 |
| You need | The installer started in a VM with one empty 16 GiB virtual disk. |
| Rights | None until **Erase and install**. |
| Steps | Choose **Install AureaOS**. Read the disk list. The installation medium is listed under “Cannot be used”. |
| Look for | One disk of 16 GiB that can be chosen. |
| If it differs | Stop. Close the QEMU window. Nothing has been written. |
| Way back | Before **Erase and install**: close the window. After it: the virtual disk is erased; delete the VM folder to start over. |
| My result | Installation in 111 seconds on the Linux host, and with the launcher on the Windows host: passed. [Records](RESULTS.md#results) |

USB sticks with FAT32 and exFAT can be read and written in the update builds I use on my laptops. I have not checked that with build 3306.

## Linux driver domain and hotboxes

For devices Aurea OS has no driver of its own for, Zero Core starts a Linux kernel as a guest and hands it the device. That guest is the driver domain. The network stack stays in Aurea OS. [LINUX_GUEST.md](LINUX_GUEST.md) describes the design as of Milestone 1.1.

| | |
|---|---|
| Task | Read the state of the driver domain. |
| Build | 3306 |
| You need | An installed Preview 2.1. |
| Rights | None for the three status commands. Starting, stopping or updating asks for approval; do not do that as a first test. |
| Steps | In the Shell enter `domain status`, then `domain linux status`, then `domain manifest status`. |
| Look for | A state for the domain, for its Linux guest and for the manifest. I have not published the exact wording, so write down what you see. |
| If it differs | Copy the exact text, also if a command is unknown. A missing or outdated manifest is one possible cause of a refused start. I have not confirmed it as the cause of any report. |
| Way back | The status commands change nothing. Leave the manifest and the permissions as they are. |
| My result | The system came up “with its Linux driver domain” in all three starts on the Linux host. The three status commands themselves: not tested as a published step. [Records](RESULTS.md#results) |

Which hardware was really bound: in a VM, QEMU’s emulated Intel `e1000` network card. On my laptops, the wireless cards: an Atheros card on the ASUS X555LA and an Intel card on the HP EliteBook 840 G8, both with update builds, not with 3306. Sound, keyboard and touchpad on the ASUS use drivers of my own.

`hotbox list` and `hotbox status` show isolated drivers. I have no published test for them.

## Linux programs

The Linux runtime runs unmodified Linux programs. It is in the image.

| | |
|---|---|
| Task | Run one Linux program from the Shell window. |
| Build | 3306 |
| You need | An installed Preview 2.1. My report used QEMU with KVM on a Linux host. |
| Rights | None. |
| Steps | Type `linux-app /bin/uname -a` into the Shell window and press Enter. |
| Look for | One line that identifies a Linux 6.18 guest, then the Shell prompt. Ctrl+] returns to the Shell if a program keeps the window. |
| If it differs | Note whether you typed it into the window or ran it from a script. From a script, `run --runtime linux` and `jobs start linux` end with `timeout` in 0.2.18. Note the host and the accelerator as well. |
| Way back | Nothing is changed. |
| My result | Linux host with KVM: passed. Windows host: not tested. [Records](RESULTS.md#results) |

The line identifies the guest. Aurea itself runs on Zero Core.

The image has an installer for `.deb` packages and AppImages. Not every package works. [PROGRAMS.md](PROGRAMS.md) lists what I tried, in development builds and mostly in a VM. Chrome for Linux ran on my HP laptop with build 3304: the video played, the sound crackled and the picture stuttered. I have no browser test in build 3306.

## Windows programs

**Unavailable in this build.** Windows programs need a separate Windows runtime that is built from your own Windows installation medium. The step that prepares it is not in the image, and no image I publish contains Windows. Running QEMU on a Windows PC doesn’t add it. There is no public way to test this, which is why this entry has no steps.

What I have from development builds is in [PROGRAMS.md](PROGRAMS.md). [RUNTIME_LICENCES.md](RUNTIME_LICENCES.md) explains the licence side. The commands `cmd` and `run --runtime windows` exist in the Shell and have nothing to start in the public image.

## SoftCPU

SoftCPU is my x86-64 binary translator. The Linux guest runs on it where hardware virtualization cannot be used. [SOFTCPU.md](SOFTCPU.md) describes it for Milestone 1.1, where I checked it in QEMU on Windows. For build 3306 I have not recorded which path the Linux guest took on the Windows host, and I did not start a Linux program there. Its translation cache is not W^X and its isolation has not been audited.

## Network in a virtual machine

| | |
|---|---|
| Task | See that name resolution and a TCP connection work in the VM. |
| Build | 3306 |
| You need | An installed Preview 2.1 in QEMU with the guide’s network options (`-netdev user` and an `e1000` card). |
| Rights | None for reading. |
| Steps | In the Shell enter `net status`, then `dns lookup` with a host name you know, then `ping` with the same name. |
| Look for | An adapter that is connected, an address for the name and replies to the ping. With QEMU’s user network a ping can stay unanswered although the network works. A resolved name is the more reliable sign. |
| If it differs | Note the output of `net status`. Check that the QEMU command contains the two network options. |
| Way back | Nothing is changed. |
| My result | On the Linux host, name resolution and a TCP connection worked from Aurea OS and from the runtime relay: passed. My report does not name the commands I used, so the three above are untested as written. Windows host: not tested. [Records](RESULTS.md#results) |

**This is a virtual network adapter.** It says nothing about a wireless card. See the next entry.

## Wi-Fi on a laptop

| | |
|---|---|
| Task | Stay connected to a wireless network. |
| Build | 3304, an update. Not the download. |
| You need | A laptop with VT-d, because the wireless card is handed to the Linux driver domain. |
| Rights | Connecting asks for the network password. |
| Steps | No public steps. Preview 2.1 has not been started on a physical PC, so there is nothing I can ask you to repeat yet. |
| Look for | Nothing to check yet. |
| If it differs | Nothing to check yet. |
| Way back | Disconnecting and connecting again in Settings, or a restart, brought the connection back. |
| My result | HP EliteBook 840 G8, build 3304: the update arrived over Wi-Fi. About eleven minutes later the card lost its carrier and did not reconnect by itself. Failed. The cause is not known. [Records](RESULTS.md#results) |

## Audio

The Shell has `audio status`, `audio list` and `audio test`. Sound works on my ASUS laptop with a driver of my own, in update builds. For build 3306 I have no sound test: the QEMU command of the guide has no sound device. Not tested. On the HP with build 3304, sound in Chrome for Linux crackled.

## Graphics and display drivers

Three different things, kept apart:

| Name | What it is | In build 3306 |
|---|---|---|
| Basic | The picture is drawn in software into the frame buffer the firmware hands over. | Included. This is the default. |
| Universal | A display driver that works without knowing the graphics card. It is not a hardware driver and it does not accelerate anything. | Included, off until you switch it on. |
| Hardware driver with acceleration | A driver for a specific graphics card. | Unavailable in this build. That is the target of Preview 3. |

| | |
|---|---|
| Task | Read which display driver is active. |
| Build | 3306 |
| You need | An installed Preview 2.1. |
| Rights | None for the status. Switching the driver needs an administrator and an interactive window. |
| Steps | In the Shell enter `display driver status`. |
| Look for | The name of the active driver. Trust this over the label in Settings. |
| If it differs | Note the exact output and whether you are in a VM. |
| Way back | The status changes nothing. If you try `display driver use universal`, it asks for a confirmation with F5 within 20 seconds and shows no countdown. Without it the system returns to Basic. After three trials without confirmation the driver is locked until `display driver use basic`. |
| My result | Build 3306: the status command is in the guide, the switch is not tested in a VM. HP EliteBook 840 G8, build 3304: the universal driver was switched on, confirmed and stayed active. That took four trials. [Records](RESULTS.md#results) |

A working desktop does not show that anything is accelerated.

## Device management

`devices` and `device list` show the devices the system manages, `pci list` the PCI devices found at boot, `usb list` the USB devices. Device Manager opens from Start or with `devmgr`. Reading needs no rights. `device restart`, `enable` and `disable` change state and ask for rights; leave them alone in a first test. I have no published test for these commands in build 3306.

## Crown, updates and recovery

An installed system fetches a signed update, writes it to the spare start partition and tries it once. If that start fails, the previous build starts again. [UPDATES.md](UPDATES.md) has the details. Crown is the package installer for native programs.

| | |
|---|---|
| Task | Read the installed build and the update state without changing anything. |
| Build | 3306 |
| You need | An installed Preview 2.1. |
| Rights | None for `update status`. `update check` starts a request to my update server. Installing needs an administrator. |
| Steps | In the Shell enter `update status`. For packages, `crown -L` lists what is installed. |
| Look for | Build 3306 as the installed build. |
| If it differs | Note the output. Do not start an update as a first test. |
| Way back | `update status` and `crown -L` change nothing. An update that fails to start falls back to the previous build by itself. |
| My result | The update to 0.2.18 was tested with build 3305, which differs from 3306 only in its label: a disk that had reached 0.2.17 through updates took it over the network in 316 seconds and started again after a power cut. Passed, in a VM. On the HP, build 3304 arrived over Wi-Fi. Whether an installed Preview 2.1 takes a later update: not tested. [Records](RESULTS.md#results) |

## Diagnostics and reporting a fault

Diagnostics are off unless you switch them on. `diagnostics status` shows the setting and changes nothing. A report holds hardware and system data only: no files, no account or network names, no network addresses. See the [privacy notice](https://dotrock.eu/privacy.html).

Known faults are in [LIMITATIONS.md](LIMITATIONS.md). To report one, [open an issue](https://github.com/K66773/AureaOS/issues) with the build, the host, the last step that worked and the first thing that differed. Issues are public: remove names, private paths, addresses, wireless network names and serial numbers from text and screenshots first. The [test guide](preview-2.1/TRY.md#6-tell-me-where-you-got-to) has a form you can fill in.

## Native programs and the SDK

Native programs are written in C against the SDK in [`sdk/`](../sdk) and packed as packages. [SDK.md](SDK.md) describes the tools, a first program, packaging and how to get it into a VM. That page was written for Milestone 1, build 2416. I have not rebuilt its example against build 3306 and started it there. Not tested.

## Older versions

**Milestone 1.1 · build 2450** is the older live image. It forgets everything at a restart and signs in with a preset account. Its guides are [INSTALL_QEMU.md](INSTALL_QEMU.md), [HARDWARE_BOOT.md](HARDWARE_BOOT.md) and [COMMANDS.md](COMMANDS.md). The boot video on dotrock.eu shows this build. [HISTORY.md](HISTORY.md) keeps the earlier releases with their dates.
