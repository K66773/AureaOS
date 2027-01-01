# Tools for Preview 2.1 (Windows)

Two tools for a Windows PC. Download `AureaOS-Preview-2.1-tools.zip` from the [Preview 2.1 release](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) and unpack it. Keep the files in one folder.

| File | Purpose |
|---|---|
| `Aurea-Preview-VM.cmd` | Starts Preview 2.1 in QEMU. The first run starts the installer, later runs start the installed virtual disk. |
| `Aurea-Preview-USB.cmd` | Writes the installation image to a USB drive. Erases the drive you choose. |
| `SHA256SUMS.txt` | The checksums of this release. |
| `aurea-preview-vm.ps1`, `aurea-preview-usb.ps1`, `aurea-preview-image.ps1` | The PowerShell scripts behind the two `.cmd` files. |

Both tools look for `AureaOS-Preview-2.1-build03306.zip` (or the unpacked `.img`) in their own folder, in the folder above it, and in a folder named `AureaOS-Preview-2.1-build03306` in either place. If the image is not there, they offer to download it from the release. They check the image against `SHA256SUMS.txt` before they use it and stop if it does not match.

## Start it in a virtual machine

Double-click `Aurea-Preview-VM.cmd`. Or open PowerShell or a Command Prompt in the folder and enter:

```powershell
.\Aurea-Preview-VM.cmd
```

1. If QEMU is not installed, the tool asks whether to install it with `winget`. After the installation it looks again and goes on. Without `winget` it names the download page and waits until you have installed QEMU.
2. If the image is not in the folder, the tool asks whether to download it (284 MiB).
3. The tool unpacks and checks the image, creates an empty 16 GiB virtual disk in the folder `aurea-vm` and starts the installer in a QEMU window. The virtual disk file starts small and grows as the system writes to it. The unpacked image is stored as a sparse file, so its empty parts take no room.
4. In the window choose **Install AureaOS** and the 16 GiB disk. At "AureaOS is installed", shut the virtual machine down or close the window.
5. Start `Aurea-Preview-VM.cmd` again. It finds the virtual disk and asks: `S` starts the installed system, `I` starts the installer again.

| Command | What it does |
|---|---|
| `.\Aurea-Preview-VM.cmd -WhatIf` | Checks everything and prints the QEMU arguments. Starts nothing and creates no virtual disk. |
| `.\Aurea-Preview-VM.cmd -Installed` | Starts the installed virtual disk without asking. |
| `.\Aurea-Preview-VM.cmd -Install` | Starts the installer without asking, also when a virtual disk exists. |

The virtual machine has 4 processors and 4 GiB of memory. QEMU tries WHPX first. That needs the Windows feature "Windows Hypervisor Platform". Without it QEMU falls back to TCG, which is slow.

Windows is the host here. The image contains no Windows runtime, so this does not run Windows programs inside Aurea OS.

## Write a USB drive

Double-click `Aurea-Preview-USB.cmd` and allow the administrator prompt. Or enter:

```powershell
.\Aurea-Preview-USB.cmd
```

The tool lists the USB drives, asks for the number of the drive and then for the word `ERASE`. It removes the partitions of that drive, writes the image and reads it back to compare the SHA-256. A drive that holds Windows, a page file or the image itself is refused. Drives that are not USB drives are never offered.

| Command | What it does |
|---|---|
| `.\Aurea-Preview-USB.cmd -ListOnly` | Lists the USB drives. Needs no administrator rights and writes nothing. |
| `.\Aurea-Preview-USB.cmd -WhatIf` | Checks the image and shows the drive you choose. Writes nothing. |

Any other tool that writes a raw image works as well, for example Rufus in "DD Image mode". The `.img` must be written as an image, not copied as a file.

## If it stops

| Message | Cause |
|---|---|
| `The Preview 2.1 image was not found. Place AureaOS-Preview-2.1-build03306.zip and SHA256SUMS.txt next to this tool.` | The image is in none of the folders named above, and the download was declined. |
| `SHA256SUMS.txt is missing. Download it from the Preview 2.1 release and place it next to the image or ZIP.` | The checksum file is neither next to the tools nor next to the image. |
| `QEMU is not installed.` | QEMU was not found and the search was ended with `Q`. |
| `There is no virtual disk yet. Start Aurea-Preview-VM.cmd without options to install Aurea OS first.` | `-Installed` was used before an installation. |
| `Windows has only ... GB of memory left` | QEMU could not reserve its 4 GB. Close other programs. If the Windows drive is full, free some space so that the page file can grow. |
| `QEMU ended with code ...` | QEMU could not start the virtual machine. Its own message is printed above that line. |
