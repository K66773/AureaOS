# Get started with Preview 2.1

Preview 2.1 is version 0.2.18, build 3306. This page takes you from the download to the desktop.

What I have checked: the installation in QEMU with KVM on Linux, from the published file. What I have not checked with this build: a real USB stick, a real computer, QEMU on Windows. Those parts of this page are marked.

Do not install it on a computer whose data you need. Installing erases the disk you choose.

## 1. Download and check

From the [release page](../../../releases/tag/preview-2.1), download:

- `AureaOS-Preview-2.1-build03306.zip` (298 MB)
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

Unpack the zip. It contains one file, `AureaOS-Preview-2.1-build03306.img` (3.6 GB). That file is the installation medium.

## 2. Choose how to run it

| Way | State |
|---|---|
| [Virtual machine on Linux](#3-virtual-machine-on-linux-qemu-with-kvm) | Checked |
| [USB stick on a computer](#4-usb-stick-on-a-computer) | Not checked with this build |
| QEMU on Windows | Not checked. A launcher is in work. |

## 3. Virtual machine on Linux (QEMU with KVM)

I used QEMU 8.2.2 on Ubuntu 24.04 with four virtual processors. You need `qemu-system-x86`, `ovmf` and `unzip`, and a processor with virtualisation switched on.

Put the zip and `SHA256SUMS.txt` in one folder and open a shell there. This block checks both files and creates an empty 16 GB disk in a new folder `aurea-03306`. It stops if that folder already exists.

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
  qemu-img create -f raw aurea-03306/disk.img 16G
)
```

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
    -drive if=none,id=internal,file=disk.img,format=raw,discard=unmap,detect-zeroes=unmap \
    -device ide-hd,drive=internal,bus=sata.0 \
    -netdev user,id=net0 -device e1000,netdev=net0
)
```

The window shows the first screen of [step 5](#5-install). Install to the 16 GB disk and shut down when the installer has finished.

For every later start, run the second block without the two lines that contain `usbdisk`, and add `,bootindex=1` right after `bus=sata.0`.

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

The image starts without a sign-in and shows "Welcome to AureaOS" with three choices:

| Choice | What it does |
|---|---|
| Update AureaOS on this computer | Brings an installed Aurea OS to this build. Account, files and settings stay. |
| Install AureaOS | Installs on a disk in this computer. |
| Try AureaOS without installing | Runs from the stick. |

To install:

1. Choose **Install AureaOS**.
2. **Choose a disk.** Everything on that disk will be erased. Other disks are not changed.
3. Confirm with **Erase and install**. Until this point nothing has been written.
4. Wait. In my virtual machine it took 111 seconds. The installer reads back what it wrote.
5. At "AureaOS is installed", remove the stick and choose **Restart now**.

If the installation stops, the screen says what happened and what you can do. A disk that was already erased then holds no usable system; start the installation again.

## 6. First start

The first start from the disk asks a few questions:

1. **Keyboard**: layout and time zone. There is a field to test your keys.
2. **Account**: a name and a password. This account can change system settings. There is no preset account and no default password.
3. **Network**: a cable is found by itself; for Wi-Fi, pick your network and enter its password.

Then sign in with the account you created. The desktop opens.

## 7. First steps

- **Start** is at the left of the taskbar. Quick Settings, network, sound and the clock are at the right.
- **Shell** opens the command window. `help` lists the commands. `ver` shows version and build.
- **Administrator rights**: the Shell has none at first. `get su` asks for your password and gives the Shell administrator rights until you close it, type `auth drop` or leave it idle for 15 minutes. `-su` before a command does it for that one command.
- **Updates**: Settings, or `crown system` in a Shell with administrator rights.
- **Linux programs**: `linux-app /bin/uname -a` runs a program of the Linux runtime in the Shell. The system has an installer for `.deb` packages and AppImages; [PROGRAMS.md](PROGRAMS.md) lists what I tried.
- **Graphics driver**: `display driver status` shows the active one. `display driver use universal` starts a trial that you confirm with F5 (on laptops often Fn+F5) within 20 seconds. `display driver use basic` returns to the firmware display.
- **Diagnostics** are off. `diagnostics on` switches them on, `diagnostics status` shows the state.
- **Shut down** from Start.

## 8. If something goes wrong

- The known faults are in [LIMITATIONS.md](LIMITATIONS.md).
- A new build that does not start is replaced by the previous one at the next start. See [UPDATES.md](UPDATES.md).
- Please report what you saw as an [issue](../../../issues): the computer, what you did and the last thing on the screen.
