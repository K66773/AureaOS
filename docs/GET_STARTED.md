# Get started with Preview 2.1

Preview 2.1 is version 0.2.18, build 3306. This page takes you from the download to the desktop.

What I have checked: the installation in QEMU on Linux (with KVM) and on Windows, from the published file. What I have not checked with this build: a real USB stick and a real computer. That part of this page is marked.

Once you are at the desktop, [TRY.md](preview-2.1/TRY.md) has four short tests with the output to look for. [RESULTS.md](RESULTS.md) lists what I ran on each host.

Do not install it on a computer whose data you need. Installing erases the disk you choose.

## 1. Download and check

From the [release page](../../../releases/tag/preview-2.1), download:

- `AureaOS-Preview-2.1-build03306.zip`, 284 MiB (297,887,901 bytes). GitHub lists it as 284 MB.
- `SHA256SUMS.txt`

Check the zip before you unpack it.

Windows (PowerShell):

```powershell
Get-FileHash AureaOS-Preview-2.1-build03306.zip -Algorithm SHA256
```

Linux:

```sh
grep 'build03306.zip$' SHA256SUMS.txt | sha256sum -c -
```

The value must match the line for the zip in `SHA256SUMS.txt`. If it does not, download again.

Unpack the zip. It contains one file, `AureaOS-Preview-2.1-build03306.img`, 3.35 GiB (3,595,567,104 bytes). That file is the installation medium. The empty virtual disk you install to is a third size: 16 GiB.

## 2. Choose how to run it

| Way | State |
|---|---|
| [Virtual machine on Linux](#3-virtual-machine-on-linux-qemu-with-kvm) | Checked |
| [USB stick on a computer](#4-usb-stick-on-a-computer) | Not checked with this build |
| [Virtual machine on Windows](#3b-virtual-machine-on-windows-qemu) | Checked |

## 3. Virtual machine on Linux (QEMU with KVM)

I used QEMU 8.2.2 on Ubuntu 24.04 with four virtual processors. You need `qemu-system-x86`, `ovmf` and `unzip`, and a processor with virtualisation switched on.

Put the zip and `SHA256SUMS.txt` in one folder and open a shell there. This block checks both files and creates an empty 16 GiB disk in a new folder `aurea-03306`. It stops if that folder already exists.

```sh
(
  set -eu
  name=AureaOS-Preview-2.1-build03306
  check_file() {
    awk -v file="$1" '$2 == file { print }' SHA256SUMS.txt | sha256sum --strict -c -
  }
  check_file "$name.zip"
  mkdir aurea-03306
  unzip -n "$name.zip" "$name.img" -d aurea-03306
  awk -v file="$name.img" '$2 == file { print }' SHA256SUMS.txt |
    (cd aurea-03306 && sha256sum --strict -c -)
  cp /usr/share/OVMF/OVMF_VARS_4M.fd aurea-03306/vars.fd
  qemu-img create -f qcow2 aurea-03306/disk.qcow2 16G
)
```

The virtual disk is a QCOW2 file and grows with its contents. Under WSL, work in a folder of the Linux file system, for example in your home directory, and not under `/mnt/c`. On 1 January 2027 I changed these blocks from a RAW file, because a RAW file takes the full 16 GiB at once when WSL creates it on a Windows drive. I checked that QEMU opens the new disk with both start blocks. I have not repeated the whole installation with them.

Start the installer:

```sh
(
  set -eu
  cd aurea-03306
  qemu-system-x86_64 -machine q35,usb=off,kernel-irqchip=split \
    -enable-kvm -cpu host -smp 4,sockets=1,cores=4,threads=1 -m 4096M \
    -device virtio-vga,edid=on,xres=1280,yres=800 \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
    -drive if=pflash,format=raw,file=vars.fd \
    -device qemu-xhci,id=usbhost -device usb-tablet,bus=usbhost.0 \
    -device ich9-ahci,id=sata \
    -drive if=none,id=usbdisk,format=raw,snapshot=on,file=AureaOS-Preview-2.1-build03306.img \
    -device usb-storage,drive=usbdisk,bus=usbhost.0,removable=on,bootindex=1 \
    -drive if=none,id=internal,file=disk.qcow2,format=qcow2,discard=unmap,detect-zeroes=unmap \
    -device ide-hd,drive=internal,bus=sata.0 \
    -netdev user,id=net0 -device e1000,netdev=net0
)
```

The window shows the first screen of [step 5](#5-install). Install to the 16 GiB disk and shut down when the installer has finished.

For every later start, leave the installer out and start from the virtual disk. This is the installer command without the two lines that contain `usbdisk`, with `,bootindex=1` added after `bus=sata.0`. Run it from the same download directory.

```sh
(
  set -eu
  cd aurea-03306
  qemu-system-x86_64 -machine q35,usb=off,kernel-irqchip=split \
    -enable-kvm -cpu host -smp 4,sockets=1,cores=4,threads=1 -m 4096M \
    -device virtio-vga,edid=on,xres=1280,yres=800 \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
    -drive if=pflash,format=raw,file=vars.fd \
    -device qemu-xhci,id=usbhost -device usb-tablet,bus=usbhost.0 \
    -device ich9-ahci,id=sata \
    -drive if=none,id=internal,file=disk.qcow2,format=qcow2,discard=unmap,detect-zeroes=unmap \
    -device ide-hd,drive=internal,bus=sata.0,bootindex=1 \
    -netdev user,id=net0 -device e1000,netdev=net0
)
```

I have checked this written-out block for shell syntax only. My installation test started the disk with the project’s own test setup, not with this exact text. If the installer appears again, the VM started from the wrong medium; you don’t need to erase the disk a second time.

## 3b. Virtual machine on Windows (QEMU)

I used QEMU 11 on Windows 11. The commands below work in Windows PowerShell 5.1 and in a Command Prompt.

1. Download `AureaOS-Preview-2.1-tools.zip` from the [Preview 2.1 release](../../../releases/tag/preview-2.1) and unpack it. Put the folder next to the image ZIP and `SHA256SUMS.txt`, or leave the image out: the tool offers to download it.
2. Double-click `Aurea-Preview-VM.cmd`. Or open PowerShell in the folder of the tools and enter:

   ```powershell
   .\Aurea-Preview-VM.cmd
   ```

   If QEMU is not installed, the tool asks whether to install it with `winget`, then looks again and goes on. It checks the image, creates an empty 16 GiB disk in the folder `aurea-vm` and starts the installer. `.\Aurea-Preview-VM.cmd -WhatIf` prints what it would do and starts nothing.
3. Install as in [step 5](#5-install). At "AureaOS is installed", close the QEMU window.
4. Start `Aurea-Preview-VM.cmd` again and press Enter at the question. The system starts from the virtual disk. `.\Aurea-Preview-VM.cmd -Installed` does the same without asking.

The tool asks QEMU for WHPX and falls back to TCG, which is slow. [The tools folder](../tools/preview-2.1) has every option and message.

With these tools I ran this much on Windows 11 in PowerShell 5.1: finding the image, unpacking it, the checksum and the start of the virtual machine up to "Welcome to AureaOS". I have not run a whole installation with this version of the tools, the question about installing QEMU, the download of the image by the tool, or writing a stick. I did not start Linux programs in this configuration.

## 4. USB stick on a computer

I have not written this image to a real stick or started it on a real computer yet. The steps are the ones I use for my own builds.

You need:

- a USB stick with 4 GB or more. Everything on it is erased.
- a 64-bit Intel computer that starts in UEFI mode. AMD processors are untested.
- a disk in that computer that may be erased, if you want to install.

**Write the stick.** The `.img` must be written as a raw image, not copied as a file.

- Windows: [Rufus](https://rufus.ie). Select the stick, select the `.img`, press Start. If Rufus asks, choose "DD Image mode".
- Windows, macOS, Linux: balenaEtcher. "Flash from file", choose the `.img`, choose the stick.
- Linux: find the stick with `lsblk`, then
  `sudo dd if=AureaOS-Preview-2.1-build03306.img of=/dev/sdX bs=4M conv=fsync status=progress`
  with the stick's device in place of `sdX`. A wrong device name erases another disk.

**Set up the firmware.** Open the firmware setup of the computer (often F2, F10 or Del while it starts).

- Secure Boot: off
- Intel Virtualization Technology (VT-x): on
- VT-d: on, if the computer has it. The Linux driver domain needs it for wireless cards.
- Legacy or CSM boot: off

**Start from the stick.** Open the boot menu (often F9, F12 or Esc) and choose the stick.

## 5. Install

The image starts without a sign-in and shows "Welcome to AureaOS":

| Choice | What it does |
|---|---|
| Install AureaOS | Installs on a disk in this computer. |
| Try AureaOS without installing | Runs from the stick. |
| Shut down | Switches the computer off. |

If the computer already has Aurea OS on a disk, a fourth choice appears first: **Update AureaOS on this computer**. It brings the installed system to this build and keeps account, files and settings.

To install:

1. Choose **Install AureaOS**.
2. **Choose a disk** and press Continue. The stick itself is listed under "Cannot be used".
3. **Erase this disk?** Confirm with **Erase and install**. Nothing is written before this. Everything on that disk is erased; other disks are not changed.
4. Wait. In my virtual machines it took about two minutes. The installer reads back what it wrote.
5. At "AureaOS is installed", remove the stick and choose **Restart now**. In QEMU, close the window instead and start again without the installer image.

If the installation stops, the screen says what happened and what you can do. A disk that was already erased then holds no usable system; start the installation again.

## 6. First start

The first start from the disk asks a few questions:

1. **Keyboard**: German or English (US), a field to test your keys, time zone and display scale.
2. **Account**: a name and a password of at least 6 characters. This account can change system settings. There is no preset account and no default password.
3. **Network**: a cable is found by itself and the page is skipped. For Wi-Fi, pick your network and enter its password.
4. **Finish**: check your choices. Sending diagnostics is off; you can switch it on here.

**Go to the desktop** signs you in with the new account.

## 7. First steps

- **Start** is at the left of the taskbar. Network, sound and the clock are at the right.
- **Shell** is on the desktop and in the taskbar. `help` lists the commands. `ver` shows version and build.
- **Administrator rights**: the Shell has none at first. `get su` asks for your password. The prompt then shows `(su)`. The rights end with `get user` or after 15 idle minutes.
- **Scripts**: the Shell has variables, conditions, loops, functions and pipelines, and runs `.script` files. A first one:

  ```text
  file write "hello.script" 'for $x in $args { echo $x }'
  script "hello.script" -- one two
  ```

  `ps | sort pid | first 2 | select pid,name | json` shows a pipeline. A script cannot give itself administrator rights. [SHELL.md](SHELL.md) has the complete syntax, twelve example scripts and the commands.
- **Updates**: `update status` shows the installed build, `update check` looks for a new one.
- **Linux programs**: type `linux-app /bin/uname -a` into the Shell window. It runs a program of the Linux runtime. I ran it in QEMU with KVM on Linux, not on the Windows host. From a script, `run --runtime linux` and `jobs start linux` end with `timeout` in 0.2.18. [PROGRAMS.md](PROGRAMS.md) lists what I tried.
- **Graphics driver**: `display driver status` shows the active one.
- **Diagnostics**: `diagnostics status` shows whether they are on.
- **Shut down** from Start, or `shutdown` in the Shell. It asks before it does it.

## 8. If something goes wrong

- The known faults are in [LIMITATIONS.md](LIMITATIONS.md).
- A new build that does not start is replaced by the previous one at the next start. See [UPDATES.md](UPDATES.md).
- Please report what you saw as an [issue](../../../issues): the computer, what you did and the last thing on the screen.
