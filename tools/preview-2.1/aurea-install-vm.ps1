<#
.SYNOPSIS
    Boots the AureaOS Preview installer in QEMU on Windows.
.DESCRIPTION
    QEMU for Windows bundles OVMF in its share directory:
    edk2-x86_64-code.fd and edk2-i386-vars.fd. The code file is read-only
    and the variable store is copied into aurea-vm for this guest.
.PARAMETER Installed
    Boots the existing virtual disk without the installer USB image.
.PARAMETER WhatIf
    Checks the inputs and prints the QEMU arguments without starting QEMU
    or creating the virtual disk and variable store.
#>
[CmdletBinding()]
param(
    [switch]$Installed,
    [switch]$WhatIf
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'aurea-preview-image.ps1')

function Find-Qemu {
    $standard = Join-Path $env:ProgramFiles 'qemu\qemu-system-x86_64.exe'
    if (Test-Path -LiteralPath $standard -PathType Leaf) { return $standard }

    $command = Get-Command 'qemu-system-x86_64.exe' -CommandType Application -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    throw 'QEMU for Windows was not found. Install QEMU in Program Files or add its directory to PATH.'
}

function Find-Firmware([string]$Qemu) {
    $directory = Join-Path (Split-Path -Parent $Qemu) 'share'
    $code = Join-Path $directory 'edk2-x86_64-code.fd'
    $vars = Join-Path $directory 'edk2-i386-vars.fd'
    if (-not (Test-Path -LiteralPath $code -PathType Leaf) -or
        -not (Test-Path -LiteralPath $vars -PathType Leaf)) {
        throw 'QEMU firmware is missing. Expected share\edk2-x86_64-code.fd and share\edk2-i386-vars.fd in the QEMU installation.'
    }
    return @{ Code = $code; Vars = $vars }
}

function New-SparseDisk([string]$Path) {
    if (-not ('AureaSparseFile' -as [type])) {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

public static class AureaSparseFile {
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool DeviceIoControl(SafeFileHandle file, uint controlCode,
        IntPtr input, uint inputSize, IntPtr output, uint outputSize,
        out uint returned, IntPtr overlapped);
}
"@
    }

    $temporary = $Path + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        $stream = [IO.File]::Open($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        try {
            [uint32]$returned = 0
            # FSCTL_SET_SPARSE must precede SetLength so the 16 GiB extent takes no data blocks.
            if (-not [AureaSparseFile]::DeviceIoControl($stream.SafeFileHandle, 0x900C4,
                [IntPtr]::Zero, 0, [IntPtr]::Zero, 0, [ref]$returned, [IntPtr]::Zero)) {
                $code = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
                throw "Cannot create a sparse virtual disk (Windows error $code). Use a folder on a filesystem that supports sparse files."
            }
            $stream.SetLength(16GB)
            $stream.Flush($true)
        } finally { $stream.Dispose() }

        if (-not ((Get-Item -LiteralPath $temporary).Attributes -band [IO.FileAttributes]::SparseFile)) {
            throw 'The virtual disk was not created as a sparse file.'
        }
        [IO.File]::Move($temporary, $Path)
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Copy-VariableStore([string]$Source, [string]$Path) {
    $temporary = $Path + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        [IO.File]::Copy($Source, $temporary, $false)
        [IO.File]::Move($temporary, $Path)
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Format-QemuPath([string]$Path) {
    # QEMU separates -drive options with commas.
    return $Path.Replace(',', ',,')
}

$image = $null
try {
    if (-not $Installed) {
        $image = Get-VerifiedPreviewImage $PSScriptRoot
        Write-Host "Installer: $([IO.Path]::GetFileName($image.Path))"
    }

    $qemu = Find-Qemu
    $firmware = Find-Firmware $qemu
    $state = Join-Path $PSScriptRoot 'aurea-vm'
    $disk = Join-Path $state 'disk.img'
    $vars = Join-Path $state 'vars.fd'
    $hasDisk = Test-Path -LiteralPath $disk -PathType Leaf
    $hasVars = Test-Path -LiteralPath $vars -PathType Leaf

    if ($Installed -and (-not $hasDisk -or -not $hasVars)) {
        throw 'The virtual disk or its UEFI variable store is missing. Run "Start in QEMU.cmd" to install AureaOS first.'
    }
    if ($hasDisk -and (Get-Item -LiteralPath $disk).Length -ne 16GB) {
        throw 'The existing aurea-vm\disk.img is not 16 GiB. Check the VM files before starting.'
    }
    if ($hasVars -and (Get-Item -LiteralPath $vars).Length -ne (Get-Item -LiteralPath $firmware.Vars).Length) {
        throw 'The existing aurea-vm\vars.fd does not match the size of the installed QEMU variable-store template.'
    }
    if ((Test-Path -LiteralPath $disk -PathType Container) -or (Test-Path -LiteralPath $vars -PathType Container)) {
        throw 'A VM state path is a directory. Check aurea-vm before starting.'
    }

    # QEMU tries the accelerators in order, falling back only if initialization fails.
    # WHPX has no KVM-style split irqchip or host CPU model.
    $arguments = @(
        '-name', 'AureaOS Preview',
        '-machine', 'q35,usb=off',
        '-accel', 'whpx,kernel-irqchip=off',
        '-accel', 'tcg',
        '-cpu', 'qemu64,+ssse3,+sse4.1,+sse4.2,+popcnt',
        '-smp', '4,sockets=1,cores=4,threads=1',
        '-m', '4096M',
        '-device', 'virtio-vga,edid=on,xres=1280,yres=800',
        '-drive', "if=pflash,format=raw,readonly=on,file=$(Format-QemuPath $firmware.Code)",
        '-drive', "if=pflash,format=raw,file=$(Format-QemuPath $vars)",
        '-device', 'qemu-xhci,id=usbhost',
        '-device', 'usb-tablet,bus=usbhost.0',
        '-device', 'ich9-ahci,id=sata'
    )
    if (-not $Installed) {
        $arguments += @(
            '-drive', "if=none,id=usbdisk,format=raw,snapshot=on,file=$(Format-QemuPath $image.Path)",
            '-device', 'usb-storage,drive=usbdisk,bus=usbhost.0,removable=on,bootindex=1'
        )
    }

    $internal = 'ide-hd,drive=internal,bus=sata.0'
    if ($Installed) { $internal += ',bootindex=1' }
    $arguments += @(
        '-drive', "if=none,id=internal,file=$(Format-QemuPath $disk),format=raw,discard=unmap,detect-zeroes=unmap",
        '-device', $internal,
        '-netdev', 'user,id=net0',
        '-device', 'e1000,netdev=net0'
    )

    Write-Host 'QEMU will try WHPX first. If WHPX is unavailable, QEMU falls back to TCG, which is slow.'
    if ($WhatIf) {
        if (-not $hasDisk) { Write-Host 'WhatIf: Would create aurea-vm\disk.img (16 GiB, sparse).' }
        if (-not $hasVars) { Write-Host 'WhatIf: Would copy the UEFI variables to aurea-vm\vars.fd.' }
        Write-Host 'WhatIf: Would start QEMU with these arguments:'
        foreach ($argument in $arguments) { Write-Host "  $argument" }
        exit 0
    }

    if (-not (Test-Path -LiteralPath $state -PathType Container)) {
        New-Item -ItemType Directory -Path $state | Out-Null
    }
    if (-not $hasDisk) {
        New-SparseDisk $disk
        Write-Host 'Created aurea-vm\disk.img (16 GiB, sparse).'
    }
    if (-not $hasVars) {
        Copy-VariableStore $firmware.Vars $vars
        Write-Host 'Copied UEFI variables to aurea-vm\vars.fd.'
    }

    if ($Installed) {
        Write-Host 'Booting the installed virtual disk.'
    } else {
        Write-Host 'Choose Install AureaOS and select the 16 GiB virtual disk.'
        $image.Stream.Dispose()
        $image = $null
    }

    & $qemu @arguments
    $result = $LASTEXITCODE
    if ($result -ne 0) { throw "QEMU exited with code $result. Check its output." }
    exit 0
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    if ($image) { $image.Stream.Dispose() }
}
