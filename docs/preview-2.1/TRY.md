# Try Aurea OS Preview 2.1 in QEMU

**0.2.18 · build 3306 · x86-64 · installation image**  
[Download the preview](https://github.com/K66773/AureaOS/releases/tag/preview-2.1) · [Installation instructions](https://github.com/K66773/AureaOS/blob/main/docs/GET_STARTED.md) · [Shell guide](https://github.com/K66773/AureaOS/blob/main/docs/SHELL.md) · [Results by build](https://github.com/K66773/AureaOS/blob/main/docs/RESULTS.md) · [Report a result](https://github.com/K66773/AureaOS/issues)

If you saw me run a Windows app and came here to try it, I should save you the download. That setup needs a separate Windows runtime. You can try the Aurea desktop and Shell with this image. If you have QEMU with KVM on Linux, there’s also a Linux program you can run right from the desktop.

Use a fresh VM with an empty virtual disk. **The installer erases the entire disk you choose.** Leave your real disks and personal files out of the VM. Use a throwaway account and a password you don’t use anywhere else.

## Pick the test you want to run

| What you want to do | What I’ve reported for this build |
|---|---|
| Install on Windows 11 with QEMU 11 | Installation, first login, Horizon and Shell scripts. This means Windows is the host. |
| Install on Ubuntu 24.04 with QEMU 8.2.2 and KVM | Desktop, repeat boots, networking and a Linux command. |
| Run a Windows application inside Aurea | The image has no Windows runtime. |
| Try a physical Intel graphics driver, GPU acceleration or the newer DirectFS launch path | Outside the scope of this preview. |
| Repeat the laptop demo | The published laptop results cover separate builds. The HP update was 3304. Check the build on screen before comparing results. |

These are developer reports. The steps below let you record your own result. A test on a different host can be useful even if it fails.

## 1. Get the two files

Make a new folder. From [the release assets](https://github.com/K66773/AureaOS/releases/tag/preview-2.1), save [AureaOS-Preview-2.1-build03306.zip](https://github.com/K66773/AureaOS/releases/download/preview-2.1/AureaOS-Preview-2.1-build03306.zip) and [SHA256SUMS.txt](https://github.com/K66773/AureaOS/releases/download/preview-2.1/SHA256SUMS.txt) there. The ZIP holds the installer. The separate third-party archive contains upstream sources. GitHub’s automatically generated source archives contain the public repository. The Zero Core source is private.

| File | Size |
|---|---|
| The ZIP you download | 284 MiB (297,887,901 bytes). GitHub lists it as 284 MB. |
| The image inside it, unpacked | 3.35 GiB (3,595,567,104 bytes) |
| The empty virtual disk you install to | 16 GiB |

The SHA-256 shown on GitHub for the **installer ZIP** on 31 December 2026 was

```text
0d7fdd957de0ac48c060d1199004d07c44d74cfaecbf3cb67efa62fe2e27c53d
```

If the ZIP fails the checksum check, stop. The unpacked image has its own checksum. Keep both files together and follow **one** host path below.

## 2A. Windows host

1. Install QEMU for Windows. The documented setup uses Windows 11 and QEMU 11.
2. Open [the Preview 2.1 tools folder](https://github.com/K66773/AureaOS/tree/main/tools/preview-2.1). Save the three files below next to the ZIP and checksum file. Each link opens the file as text: save it with **Save as** (Ctrl+S) under the same name, without an extra `.txt`.
   - [Start in QEMU.cmd](https://github.com/K66773/AureaOS/raw/main/tools/preview-2.1/Start%20in%20QEMU.cmd)
   - [aurea-install-vm.ps1](https://github.com/K66773/AureaOS/raw/main/tools/preview-2.1/aurea-install-vm.ps1)
   - [aurea-preview-image.ps1](https://github.com/K66773/AureaOS/raw/main/tools/preview-2.1/aurea-preview-image.ps1)
3. Open **Command Prompt** in that folder. You can type `cmd` into File Explorer’s address bar and press Enter. To see the proposed steps first, run `"Start in QEMU.cmd" -WhatIf`.
4. Run `"Start in QEMU.cmd"`. The launcher verifies the files and creates a 16 GiB virtual disk under `aurea-vm`. If that folder already holds a VM you need, keep it. Use a fresh folder for a new test.
5. Go to step 3 below. After installation, return to that same Command Prompt for the installed boot.

If the launcher stops, it says why. These are its messages for the three most likely mistakes:

| Message | What to do |
|---|---|
| `Place one AureaOS-Preview-*.zip or AureaOS-Preview-*.img and SHA256SUMS.txt next to the scripts.` | The ZIP is not in the folder of the three files. |
| `SHA256SUMS.txt is missing. Download it from the Preview release and place it next to the image or ZIP.` | Save the checksum file into the same folder. |
| `The virtual disk or its UEFI variable store is missing. Run "Start in QEMU.cmd" to install AureaOS first.` | You ran `-Installed` before an installation. |

The launcher asks QEMU for WHPX first. If WHPX is unavailable, QEMU falls back to TCG, which is slow. Write down which one you got.

## 2B. Linux host

1. The reference setup uses Ubuntu 24.04, QEMU 8.2.2, KVM, four virtual CPUs and 4096 MiB of guest RAM. Check that `qemu-system-x86_64`, `qemu-img`, OVMF, `unzip` and access to KVM are available.
2. Open a terminal in the folder containing the two downloads. Open [the Linux section of the installation instructions](https://github.com/K66773/AureaOS/blob/main/docs/GET_STARTED.md#3-virtual-machine-on-linux-qemu-with-kvm). Check that the top of that page still names build 3306.
3. Run the first block in that section once. It checks the ZIP and the extracted image and prepares `aurea-03306/vars.fd` and an empty `aurea-03306/disk.img`. Continue only after both file checks pass and disk creation succeeds.
4. From the same download directory run the second block in that section, introduced with **Start the installer**. It attaches the installation image as removable storage and the blank 16 GiB disk as the installation target. Keep the commands handy for step 3.

## 3. Install and start from the new disk

1. At **Welcome to AureaOS**, select **Install AureaOS**. The option to try the system without installing follows a different path.
2. Select the empty **16 GiB virtual disk**. If the target is unclear, stop. Choose **Continue**, then **Erase and install** only after you’ve checked the target.
3. When you see **AureaOS is installed**, close the QEMU window.
4. Start from the installed disk using the matching host instructions below.
5. Choose the keyboard, time zone and display scale. Create a test account with a password of at least six characters. The network step may be skipped if a cable is detected. Review the diagnostics setting, then choose **Go to the desktop**.

Nothing is written to the virtual disk before **Erase and install**. Up to that point you can close the QEMU window and start over.

**Windows installed boot** — in the same Command Prompt run

```bat
"Start in QEMU.cmd" -Installed
```

**Linux installed boot** — start in the original download directory. Keep `vars.fd` and `disk.img` together. This Bash example applies the changes described at the end of that Linux section. It drops the installer and boots SATA, with the same options as the second command in that section, and first checks that the three files are readable. I have checked the command below for shell syntax only. My installation test used the project’s own setup.

```bash
(
  set -eu
  cd aurea-03306
  firmware=/usr/share/OVMF/OVMF_CODE_4M.fd
  for required in "$firmware" vars.fd disk.img; do
    if [ ! -r "$required" ]; then
      printf 'Cannot read %s\n' "$required" >&2
      exit 1
    fi
  done
  vm=(
    -machine q35,usb=off,kernel-irqchip=split
    -enable-kvm -cpu host
    -smp 4,sockets=1,cores=4,threads=1
    -m 4096M
    -device virtio-vga,edid=on,xres=1280,yres=800
    -drive "if=pflash,format=raw,readonly=on,file=$firmware"
    -drive if=pflash,format=raw,file=vars.fd
    -device qemu-xhci,id=usbhost
    -device usb-tablet,bus=usbhost.0
    -device ich9-ahci,id=sata
    -drive if=none,id=internal,file=disk.img,format=raw,discard=unmap,detect-zeroes=unmap
    -device ide-hd,drive=internal,bus=sata.0,bootindex=1
    -netdev user,id=net0
    -device e1000,netdev=net0
  )
  qemu-system-x86_64 "${vm[@]}"
)
```

If you see the installer again, check the boot selection first. You don’t need to erase the disk a second time.

## 4. Try something you can check for yourself

### Check the build and the desktop

Open **Shell** from the desktop or taskbar and enter `ver`. Look for **0.2.18** and **3306**. If the build is different, put the actual number in your report. Leave updates until after the test.

Open Start, then open the clock and the network panel from the taskbar. Close each one. Record which panel opened and whether it responded. Seeing a network panel alone tells you nothing about internet access.

### Try a path with spaces and a small script

Use the Shell window. Enter one line at a time. Pick a fresh folder name in both folder commands if this one already exists. The file command overwrites an existing file of the same name.

```text
cd %DOCUMENTS% && pwd
mkdir "Shell notes"
cd "Shell notes" && pwd
file write labels.script 'for $x in $args { echo -- $x }'
script labels.script -- "one value" two
```

The path should end in `Shell notes`. The last line should print

```text
one value
two
```

Change the two arguments and try again. That’s a quick way to see what the quotes do. For a second test, enter `service list | count`. Look for a whole number. For more examples, see [the Shell guide for this build](https://github.com/K66773/AureaOS/blob/main/docs/SHELL.md).

### Run one Linux program

The reported test used QEMU with KVM on Linux. Type the following directly into the **interactive Aurea Shell**.

```text
linux-app /bin/uname -a
```

Look for a Linux 6.18 guest identification line and the return of the Shell prompt. It identifies the guest. Aurea itself boots Zero Core. This test doesn’t require Wi-Fi hardware and it doesn’t test a physical network driver.

The Windows-host run didn’t cover this command. In 0.2.18 the scripted Linux launch commands `run --runtime linux` and `jobs start linux` have a known timeout. Record whether you used the interactive Shell or a script.

### Check the display and save a result

Run `display driver status` in Shell. Record the active driver. The Settings label can be stale in this build. A working desktop or the universal driver alone doesn’t establish GPU acceleration. You can also read `update status` and `diagnostics status` without starting an update or sending a report.

## 5. Find the first place the test differs

| What happened | What to check next |
|---|---|
| The installer never appears | Record the host OS, QEMU version, firmware or launcher error and whether a QEMU window opened. For Linux also record whether KVM was available. |
| Installation finished but setup keeps repeating | Check the installed boot in step 3. Keep the original virtual disk and firmware state. |
| The desktop works but a Linux app doesn’t start | Record the exact command and the first error. Check whether you ran it interactively. Record the host setup separately. |
| A driver domain or manifest error appears | In Shell try `domain status`, `domain linux status` and `domain manifest status` separately. These are documented inspection commands. Save the exact result, even if a command is unavailable. Leave the manifest and permissions unchanged. A missing manifest is only one possible explanation. |
| The network works in QEMU | Record it as virtual networking. Keep physical Wi-Fi tests separate. |
| A Windows demo can’t be reproduced | This download lacks the Windows runtime. A Windows host running QEMU doesn’t add it. |

[Known issues](https://github.com/K66773/AureaOS/blob/main/docs/LIMITATIONS.md) · [Components and what you can check](https://github.com/K66773/AureaOS/blob/main/docs/COMPONENTS.md) · [Program tests across builds](https://github.com/K66773/AureaOS/blob/main/docs/PROGRAMS.md) · [Updates](https://github.com/K66773/AureaOS/blob/main/docs/UPDATES.md)

## 6. Tell me where you got to

A single line like “3306, Windows 11, QEMU 11, got to the desktop, the script printed two lines” is useful. If you report a failure, include the last working step and the first thing that differed. [Open a GitHub issue](https://github.com/K66773/AureaOS/issues) after reviewing what you’re sharing. Remove names, private paths, addresses, wireless network names, serial numbers and anything else personal from text and screenshots.

For a repeatable test, fill in one copy per task. The values below describe the target and an empty result.

```json
{
  "release": "preview-2.1",
  "target_build": 3306,
  "observed_build": null,
  "host_os": null,
  "qemu_version": null,
  "accelerator": null,
  "boot_medium": null,
  "test": null,
  "last_step": null,
  "expected": null,
  "observed": null,
  "result": "not_run"
}
```

If you’re using an assistant, give it this guide and the last result you actually saw. Have it check the build first, then ask for one next step. A documented command and a successful run are two separate things.
