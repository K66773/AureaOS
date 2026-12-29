# Tools for Preview 2.1 (Windows)

| File | Purpose |
|---|---|
| `Start in QEMU.cmd` | Starts the Preview 2.1 installer in QEMU and keeps a virtual disk to install to. |
| `aurea-install-vm.ps1`, `aurea-preview-image.ps1` | The PowerShell scripts behind it. Keep all three files in one folder. |

A tool that writes the image to a USB stick will follow once I have used it on a real stick. Until then use Rufus or balenaEtcher, see [GET_STARTED.md](../../docs/GET_STARTED.md).

## Install in QEMU

1. Install [QEMU for Windows](https://www.qemu.org/download/#windows). It brings its own UEFI firmware.
2. Put `AureaOS-Preview-2.1-build03306.zip` (or the unpacked `.img`) and `SHA256SUMS.txt` next to the three files.
3. Run `Start in QEMU.cmd`. It checks the image against `SHA256SUMS.txt`, creates an empty 16 GiB disk in the folder `aurea-vm` and starts the installer.
4. Choose **Install AureaOS**, pick the 16 GiB disk, confirm. When it says "AureaOS is installed", close the QEMU window.
5. Run `"Start in QEMU.cmd" -Installed` from a Command Prompt in that folder. The system starts from the virtual disk.

`-WhatIf` prints what the tool would do and starts nothing. The tool never overwrites an existing `aurea-vm` folder; delete the folder to start over.

I ran these steps with QEMU 11 on Windows 11 on 29 December 2026: installation, first start, account, desktop, Shell. I did not start Linux programs in this configuration.
