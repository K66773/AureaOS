<#
.SYNOPSIS
    Starts Aurea OS Preview 2.1 in QEMU on Windows.
.DESCRIPTION
    The first run starts the installer with an empty 16 GiB virtual disk in the
    folder aurea-vm next to this script. Later runs start that disk.

    QEMU for Windows brings the UEFI firmware in its share folder:
    edk2-x86_64-code.fd and edk2-i386-vars.fd. The code file is used read-only,
    the variable store is copied into aurea-vm for this virtual machine.

    If QEMU is not installed, the script offers to install it with winget.
    If the image is not next to the script, it offers to download it.
.PARAMETER Install
    Starts the installer even when a virtual disk already exists.
.PARAMETER Installed
    Starts the existing virtual disk without asking.
.PARAMETER WhatIf
    Checks the inputs and prints the QEMU arguments. Does not start QEMU and
    creates neither the virtual disk nor the variable store.
.NOTES
    AUREA_QEMU can name a specific qemu-system-x86_64.exe.
    AUREA_QEMU_EXTRA_ARGS appends more QEMU arguments, separated by spaces.
#>
[CmdletBinding()]
param(
    [switch]$Install,
    [switch]$Installed,
    [switch]$WhatIf
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'aurea-preview-image.ps1')

function Find-Qemu {
    $candidates = @()
    if ($env:AUREA_QEMU) { $candidates += $env:AUREA_QEMU }
    $bases = @($env:ProgramFiles, ${env:ProgramFiles(x86)})
    if ($env:LOCALAPPDATA) { $bases += (Join-Path $env:LOCALAPPDATA 'Programs') }
    foreach ($base in $bases) {
        if ($base) { $candidates += (Join-Path $base 'qemu\qemu-system-x86_64.exe') }
    }
    $onPath = Get-Command 'qemu-system-x86_64.exe' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($onPath) { $candidates += $onPath.Source }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    return $null
}

function Request-Qemu {
    $qemu = Find-Qemu
    if ($qemu) { return $qemu }

    $manual = 'Install QEMU for Windows (64-bit) from https://qemu.weilnetz.de/w64/ into the suggested folder.'
    if ([Console]::IsInputRedirected) { throw "QEMU was not found. $manual" }

    Write-Host 'QEMU was not found on this PC. Aurea OS runs in it as a virtual machine.'
    $winget = Get-Command 'winget.exe' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($winget) {
        $answer = Read-Host 'Install QEMU now with winget? [Y/N]'
        if ($answer -match '^\s*[Yy]') {
            Write-Host 'Running: winget install --id SoftwareFreedomConservancy.QEMU -e --source winget'
            & $winget.Source 'install' '--id' 'SoftwareFreedomConservancy.QEMU' '-e' '--source' 'winget'
            if ($LASTEXITCODE -ne 0) { Write-Host "winget ended with code $LASTEXITCODE." }
        }
    }
    while ($true) {
        $qemu = Find-Qemu
        if ($qemu) { break }
        Write-Host ''
        Write-Host 'QEMU is not installed yet.'
        Write-Host $manual
        $answer = Read-Host 'Press Enter to look again, or type Q to quit'
        if ($answer -match '^\s*[Qq]') { throw 'QEMU is not installed.' }
    }
    Write-Host "Found QEMU: $qemu"
    return $qemu
}

function Find-Firmware([string]$Qemu) {
    $directory = Join-Path (Split-Path -Parent $Qemu) 'share'
    $code = Join-Path $directory 'edk2-x86_64-code.fd'
    $vars = Join-Path $directory 'edk2-i386-vars.fd'
    if (-not (Test-Path -LiteralPath $code -PathType Leaf) -or
        -not (Test-Path -LiteralPath $vars -PathType Leaf)) {
        throw "The UEFI firmware is missing next to $Qemu. Expected share\edk2-x86_64-code.fd and share\edk2-i386-vars.fd from the QEMU installation."
    }
    return @{ Code = $code; Vars = $vars }
}

function New-VirtualDisk([string]$Qemu, [string]$Path) {
    # A qcow2 file grows as the system writes to it. A raw 16 GiB file with holes would
    # make Windows hold back free space for every empty part that QEMU reads.
    $tool = Join-Path (Split-Path -Parent $Qemu) 'qemu-img.exe'
    if (-not (Test-Path -LiteralPath $tool -PathType Leaf)) { throw 'qemu-img.exe is missing next to QEMU. Install QEMU again.' }
    $temporary = $Path + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        $output = & $tool create -q -f qcow2 $temporary 16G 2>&1
        if ($LASTEXITCODE -ne 0) { throw "qemu-img could not create the virtual disk. $output" }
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
    if ($Install -and $Installed) { throw 'Use either -Install or -Installed, not both.' }

    $qemu = Request-Qemu
    $firmware = Find-Firmware $qemu
    $state = Join-Path $PSScriptRoot 'aurea-vm'
    $disk = Join-Path $state 'disk.qcow2'
    $diskFormat = 'qcow2'
    # A virtual machine made by the first version of this tool keeps its raw disk.
    $older = Join-Path $state 'disk.img'
    if (-not (Test-Path -LiteralPath $disk -PathType Leaf) -and (Test-Path -LiteralPath $older -PathType Leaf)) { $disk = $older; $diskFormat = 'raw' }
    $vars = Join-Path $state 'vars.fd'
    if ((Test-Path -LiteralPath $disk -PathType Container) -or (Test-Path -LiteralPath $vars -PathType Container)) {
        throw 'A file of the virtual machine is a folder. Check aurea-vm before starting.'
    }
    $hasDisk = Test-Path -LiteralPath $disk -PathType Leaf
    $hasVars = Test-Path -LiteralPath $vars -PathType Leaf

    if ($Installed -and (-not $hasDisk -or -not $hasVars)) {
        throw 'There is no virtual disk yet. Start Aurea-Preview-VM.cmd without options to install Aurea OS first.'
    }
    $startInstalled = [bool]$Installed
    if (-not $Install -and -not $Installed -and $hasDisk -and $hasVars) {
        $startInstalled = $true
        if (-not $WhatIf -and -not [Console]::IsInputRedirected) {
            Write-Host 'A virtual disk from an earlier run is in aurea-vm.'
            Write-Host '  S  Start the installed system'
            Write-Host '  I  Start the installer again'
            if ((Read-Host 'S or I (Enter = S)') -match '^\s*[Ii]') { $startInstalled = $false }
        }
    }

    if ($hasVars -and (Get-Item -LiteralPath $vars).Length -ne (Get-Item -LiteralPath $firmware.Vars).Length) {
        throw 'The existing aurea-vm\vars.fd does not fit the installed QEMU. Delete the folder aurea-vm and install again.'
    }

    if (-not $startInstalled) {
        $image = Request-PreviewImage @($PSScriptRoot, (Split-Path -Parent $PSScriptRoot))
        Write-Host "Installer: $([IO.Path]::GetFileName($image.Path))"
    }

    # QEMU tries the accelerators in order and falls back only if the first cannot start.
    # WHPX has no KVM-style split irqchip and no host CPU model.
    $arguments = @(
        '-name', 'Aurea OS Preview 2.1',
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
    if (-not $startInstalled) {
        $arguments += @(
            '-drive', "if=none,id=usbdisk,format=raw,snapshot=on,cache=none,file=$(Format-QemuPath $image.Path)",
            '-device', 'usb-storage,drive=usbdisk,bus=usbhost.0,removable=on,bootindex=1'
        )
    }

    $internal = 'ide-hd,drive=internal,bus=sata.0'
    if ($startInstalled) { $internal += ',bootindex=1' }
    $arguments += @(
        '-drive', "if=none,id=internal,file=$(Format-QemuPath $disk),format=$diskFormat,discard=unmap",
        '-device', $internal,
        '-netdev', 'user,id=net0',
        '-device', 'e1000,netdev=net0'
    )

    if ($env:AUREA_QEMU_EXTRA_ARGS) { $arguments += ($env:AUREA_QEMU_EXTRA_ARGS -split '\s+' | Where-Object { $_ }) }

    Write-Host "QEMU: $qemu"
    Write-Host 'QEMU tries WHPX first. Without the Windows feature "Windows Hypervisor Platform" it falls back to TCG, which is slow.'
    if ($WhatIf) {
        if (-not $hasDisk) { Write-Host 'WhatIf: Would create aurea-vm\disk.qcow2 (16 GiB, grows as it is written).' }
        if (-not $hasVars) { Write-Host 'WhatIf: Would copy the UEFI variables to aurea-vm\vars.fd.' }
        Write-Host 'WhatIf: Would start QEMU with these arguments:'
        foreach ($argument in $arguments) { Write-Host "  $argument" }
        exit 0
    }

    $drive = New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($PSScriptRoot))
    if ($drive.AvailableFreeSpace -lt 2GB) {
        Write-Host ('Drive {0} has only {1:N1} GB free. The system may run out of space while it installs or works.' -f $drive.Name, ($drive.AvailableFreeSpace / 1GB)) -ForegroundColor Yellow
    }
    if (-not (Test-Path -LiteralPath $state -PathType Container)) {
        New-Item -ItemType Directory -Path $state | Out-Null
    }
    if (-not $hasDisk) {
        New-VirtualDisk $qemu $disk
        Write-Host 'Created aurea-vm\disk.qcow2 (16 GiB, grows as it is written).'
    }
    if (-not $hasVars) {
        Copy-VariableStore $firmware.Vars $vars
        Write-Host 'Copied the UEFI variables to aurea-vm\vars.fd.'
    }

    if ($startInstalled) {
        Write-Host 'Starting the installed virtual disk.'
    } else {
        Write-Host 'Choose Install AureaOS and select the 16 GiB virtual disk.'
        Write-Host 'When the installer has finished, shut the virtual machine down and start this tool again.'
        $image.Stream.Dispose()
        $image = $null
    }

    & $qemu @arguments
    $result = $LASTEXITCODE
    # QEMU reserves all 4 GiB at the start. Windows refuses that when RAM and page file are nearly used up.
    $free = (Get-CimInstance Win32_OperatingSystem).FreeVirtualMemory / 1MB
    if ($result -ne 0 -and $free -lt 5) {
        throw ('QEMU ended with code {0}. Windows has only {1:N1} GB of memory left and the virtual machine needs 4 GB. Close other programs, free some space on the Windows drive and try again.' -f $result, $free)
    }
    if ($result -ne 0) { throw "QEMU ended with code $result. Its messages are above." }
    exit 0
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    if ($image) { $image.Stream.Dispose() }
}
