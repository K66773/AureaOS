# Tools

The tools for the current release, Preview 2.1, are in [`preview-2.1`](preview-2.1) and as `AureaOS-Preview-2.1-tools.zip` on the [release page](../../../releases/tag/preview-2.1): `Aurea-Preview-VM.cmd` starts the image in QEMU on Windows, `Aurea-Preview-USB.cmd` writes it to a USB drive.

The files in this folder belong to the Milestone 1.1 live image.

| File | Purpose |
|---|---|
| `Aurea Live VM.cmd` | Starts the Aurea OS image in QEMU on Windows. See [docs/INSTALL_QEMU.md](../docs/INSTALL_QEMU.md). |
| `Aurea Live boot.cmd` | Writes the image to a USB drive. Erases the selected drive. See [docs/HARDWARE_BOOT.md](../docs/HARDWARE_BOOT.md). |
| `aurea-live-vm.ps1`, `aurea-live-boot.ps1` | The PowerShell scripts behind the two `.cmd` files. Keep them in the same folder. |

Both tools look for `AureaOS-*.img` in their own folder and its parent, and verify it against `SHA256SUMS.txt` when that file is present.
