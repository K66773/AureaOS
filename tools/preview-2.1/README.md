# Tools for Preview 2.1 (Windows)

| File | Purpose |
|---|---|
| `Start in QEMU.cmd` | Starts the Preview 2.1 installer in QEMU and keeps a virtual disk to install to. |
| `aurea-install-vm.ps1`, `aurea-preview-image.ps1` | The PowerShell scripts behind it. Keep all three files in one folder. |

A tool that writes the image to a USB stick will follow once I have used it on a real stick. Until then use Rufus or balenaEtcher, see [GET_STARTED.md](../../docs/GET_STARTED.md).

## Install in QEMU

1. Install [QEMU for Windows](https://www.qemu.org/download/#windows). It brings its own UEFI firmware.
2. Save the three files into one folder: [Start in QEMU.cmd](https://github.com/K66773/AureaOS/raw/main/tools/preview-2.1/Start%20in%20QEMU.cmd), [aurea-install-vm.ps1](https://github.com/K66773/AureaOS/raw/main/tools/preview-2.1/aurea-install-vm.ps1), [aurea-preview-image.ps1](https://github.com/K66773/AureaOS/raw/main/tools/preview-2.1/aurea-preview-image.ps1). Each link opens the file as text: save it with **Save as** (Ctrl+S) and keep its name, without an extra `.txt`. Put `AureaOS-Preview-2.1-build03306.zip` (or the unpacked `.img`) and `SHA256SUMS.txt` next to them. The folder name may contain spaces.
3. Run `Start in QEMU.cmd`. It checks the image against `SHA256SUMS.txt`, creates an empty 16 GiB disk in the folder `aurea-vm` and starts the installer.
4. Choose **Install AureaOS**, pick the 16 GiB disk, confirm. When it says "AureaOS is installed", close the QEMU window.
5. Run `"Start in QEMU.cmd" -Installed` from a Command Prompt in that folder. The system starts from the virtual disk.

`-WhatIf` prints what the tool would do and starts nothing. The tool never overwrites an existing `aurea-vm` folder; delete the folder to start over.

I ran these steps with QEMU 11 on Windows 11 on 29 December 2026: installation, first start, account, desktop, Shell. I did not start Linux programs in this configuration. The tool asks QEMU for WHPX first and falls back to TCG, which is slow.

Windows is the host here. The image contains no Windows runtime, so this does not run Windows programs inside Aurea OS.

## If it stops

| Message | Cause |
|---|---|
| `Place one AureaOS-Preview-*.zip or AureaOS-Preview-*.img and SHA256SUMS.txt next to the scripts.` | The image is not in the folder of the three files. |
| `SHA256SUMS.txt is missing. Download it from the Preview release and place it next to the image or ZIP.` | The checksum file is not in that folder. |
| `The virtual disk or its UEFI variable store is missing. Run "Start in QEMU.cmd" to install AureaOS first.` | `-Installed` was used before an installation. |
