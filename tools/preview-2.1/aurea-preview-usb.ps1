<#
.SYNOPSIS
    Writes the Aurea OS Preview 2.1 installation image to a USB drive and reads it back.
.DESCRIPTION
    Everything on the chosen drive is erased. Only USB drives are offered. A drive
    that holds Windows, a page file or the image itself is refused.
.PARAMETER ListOnly
    Lists the USB drives. Needs neither the image nor administrator rights.
.PARAMETER WhatIf
    Checks the image and shows the chosen drive without writing to it.
.PARAMETER DiskNumber
    Chooses a drive by the number shown in the list. The word ERASE is still asked for.
#>
[CmdletBinding()]
param(
    [switch]$ListOnly,
    [switch]$WhatIf,
    [ValidateRange(0, 2147483647)][int]$DiskNumber
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'aurea-preview-image.ps1')

function Initialize-DiskApi {
    if ('AureaDiskApi' -as [type]) { return }
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

public static class AureaDiskApi {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern uint GetFileAttributes(string path);

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern SafeFileHandle CreateFile(string path, uint access,
        uint share, IntPtr security, uint disposition, uint flags, IntPtr template);
}
"@
}

function Get-VolumeRoots($Partition) {
    $paths = @($Partition.AccessPaths | Where-Object { $_ })
    if ([string]$Partition.DriveLetter -match '^[A-Za-z]$') { $paths += "$($Partition.DriveLetter):\" }
    if ($paths.Count -eq 0) {
        # The Microsoft Reserved Partition has no filesystem or volume path.
        if (([string]$Partition.GptType).Trim('{}') -eq 'e3c9e316-0b5c-4db8-817d-f92df00215ae') { return }
        try {
            $paths = @(Get-Volume -Partition $Partition | ForEach-Object { $_.Path } | Where-Object { $_ })
        } catch {
            if ($_.CategoryInfo.Category -ne 'ObjectNotFound') { throw }
        }
        # Windows mounts nothing for a partition whose file system it does not know
        # (ext4, AureaFS). Such a partition cannot hold Windows or a page file in use.
        if ($paths.Count -eq 0) { return }
    }
    return ($paths | Select-Object -Unique)
}

function Test-ProtectedVolume([string]$Root) {
    $rootPath = $Root.TrimEnd('\') + '\'
    $attributes = [AureaDiskApi]::GetFileAttributes($rootPath)
    if ($attributes -eq [uint32]::MaxValue) {
        $code = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
        # 1005: the volume has no file system Windows recognises, so nothing of Windows lives there.
        if ($code -eq 1005) { return $false }
        throw "Cannot inspect a volume on this disk (Windows error $code)."
    }
    foreach ($name in @('Windows', 'pagefile.sys', 'swapfile.sys')) {
        $attributes = [AureaDiskApi]::GetFileAttributes($rootPath + $name)
        if ($attributes -ne [uint32]::MaxValue) { return $true }
        $code = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
        if ($code -ne 2 -and $code -ne 3) {
            throw "Cannot check for $name on a volume (Windows error $code)."
        }
    }
    return $false
}

function Test-PathOnVolume([string]$Path, [string]$Root) {
    $prefix = $Root.TrimEnd('\') + '\'
    return $Path.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
}

function Get-UsbDisks([long]$ImageBytes, [string]$ImagePath) {
    try {
        $disks = @(Get-Disk | Where-Object BusType -eq 'USB' | Sort-Object Number)
    } catch {
        throw "Cannot list the disks. $($_.Exception.Message)"
    }
    if ($disks.Count -eq 0) { return }

    # If Windows cannot provide its partition or page-file inventory, no disk can be offered.
    try {
        $partitions = @(Get-Partition)
        $protectedPaths = @($env:SystemRoot)
        $protectedPaths += @(Get-CimInstance Win32_PageFileUsage | ForEach-Object { $_.Name })
    } catch {
        throw "Cannot check which disks hold Windows or a page file. $($_.Exception.Message)"
    }
    Initialize-DiskApi
    foreach ($disk in $disks) {
        $parts = @($partitions | Where-Object DiskNumber -eq $disk.Number | Sort-Object PartitionNumber)
        $reason = $null
        if ($disk.IsSystem -or $disk.IsBoot) { $reason = 'system or boot disk' }
        elseif ($disk.IsReadOnly) { $reason = 'read-only' }
        elseif ($disk.IsOffline -or $disk.OperationalStatus -ne 'Online') { $reason = "status $($disk.OperationalStatus)" }
        elseif ($disk.Size -lt $ImageBytes) { $reason = 'smaller than the image' }
        elseif ($disk.LogicalSectorSize -ne 512) { $reason = 'the image requires 512-byte logical sectors' }

        if (-not $reason) {
            try {
                foreach ($part in $parts) {
                    $roots = @(Get-VolumeRoots $part)
                    # Inspect a mounted path first. A volume GUID also covers volumes without a drive letter.
                    $root = $roots | Where-Object { $_ -notlike '\\?\Volume{*' } | Select-Object -First 1
                    if (-not $root) { $root = $roots | Select-Object -First 1 }
                    foreach ($path in $roots) {
                        foreach ($protected in $protectedPaths) {
                            if ($protected -and (Test-PathOnVolume $protected $path)) {
                                $reason = 'holds Windows or an active page file'
                            }
                        }
                        if ($ImagePath -and (Test-PathOnVolume $ImagePath $path)) {
                            $reason = 'holds the source image'
                        }
                    }
                    if ($root -and (Test-ProtectedVolume $root)) { $reason = 'contains Windows or a page file' }
                    if ($reason) { break }
                }
            } catch {
                $reason = $_.Exception.Message
            }
        }

        [pscustomobject]@{
            Disk = $disk
            Parts = $parts
            Reason = $reason
        }
    }
}

function Show-UsbDisks($Disks) {
    Write-Host 'USB drives:'
    if ($Disks.Count -eq 0) { Write-Host '  (none)' }
    foreach ($item in $Disks) {
        $disk = $item.Disk
        $status = 'available'
        if ($item.Reason) { $status = "refused - $($item.Reason)" }
        Write-Host ('  Disk {0}  {1}  {2:N2} GiB  {3}' -f $disk.Number, $disk.FriendlyName, ($disk.Size / 1GB), $status)
    }
}

function Show-Target($Target) {
    $disk = $Target.Disk
    $serial = ([string]$disk.SerialNumber).Trim()
    if (-not $serial) { $serial = '(not reported)' }
    Write-Host ''
    Write-Host "Disk $($disk.Number)"
    $model = $disk.Model
    if (-not $model) { $model = $disk.FriendlyName }
    Write-Host "Model: $model"
    Write-Host "Serial: $serial"
    Write-Host ('Size: {0:N2} GiB ({1} bytes)' -f ($disk.Size / 1GB), $disk.Size)
    Write-Host "Partition style: $($disk.PartitionStyle)"
    Write-Host 'Existing partitions:'
    if ($Target.Parts.Count -eq 0) { Write-Host '  (none)' }
    foreach ($part in $Target.Parts) {
        $paths = @($part.AccessPaths | Where-Object { $_ -notlike '\\?\Volume{*' }) -join ', '
        Write-Host ('  {0}  {1}  Offset {2}  {3:N2} MiB  {4}' -f $part.PartitionNumber, $part.Type, $part.Offset, ($part.Size / 1MB), $paths)
    }
}

function Test-SameDisk($First, $Second) {
    return ($First.Number -eq $Second.Number -and $First.Size -eq $Second.Size -and
        $First.LogicalSectorSize -eq $Second.LogicalSectorSize -and
        $First.FriendlyName -ceq $Second.FriendlyName -and $First.Model -ceq $Second.Model -and
        $First.SerialNumber -ceq $Second.SerialNumber -and
        $First.UniqueId -ceq $Second.UniqueId -and $First.Path -ceq $Second.Path)
}

function Get-PartitionSignature($Parts) {
    return (@($Parts | ForEach-Object {
        @($_.PartitionNumber, $_.Offset, $_.Size, $_.Type, $_.Guid, (@($_.AccessPaths) -join '|')) -join ':'
    }) -join ';')
}

function Open-RawDisk([int]$Number, [switch]$Write) {
    $access = [uint32]2147483648 # GENERIC_READ
    $mode = [IO.FileAccess]::Read
    $flags = [uint32]0
    if ($Write) {
        $access = [uint32]3221225472 # GENERIC_READ | GENERIC_WRITE
        $mode = [IO.FileAccess]::ReadWrite
        $flags = [uint32]2147483648 # FILE_FLAG_WRITE_THROUGH
    }
    # .NET Framework's path-based FileStream constructor rejects device paths.
    $handle = [AureaDiskApi]::CreateFile("\\.\PhysicalDrive$Number", $access, 3, [IntPtr]::Zero, 3, $flags, [IntPtr]::Zero)
    if ($handle.IsInvalid) {
        $code = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
        $handle.Dispose()
        throw "Cannot open disk $Number (Windows error $code)."
    }
    try {
        return New-Object IO.FileStream($handle, $mode, 1MB, $false)
    } catch {
        $handle.Dispose()
        throw
    }
}

function Copy-ImageToDisk($Image, [int]$Number) {
    $destination = Open-RawDisk $Number -Write
    try {
        $buffer = New-Object byte[] 1MB
        $Image.Stream.Position = 0
        [long]$done = 0
        while ($done -lt $Image.Length) {
            $want = [int][Math]::Min([long]$buffer.Length, $Image.Length - $done)
            $count = 0
            while ($count -lt $want) {
                $read = $Image.Stream.Read($buffer, $count, $want - $count)
                if ($read -le 0) { throw 'Unexpected end of image.' }
                $count += $read
            }
            $destination.Write($buffer, 0, $count)
            $done += $count
            Write-Progress -Activity "Writing disk $Number" -Status "$done / $($Image.Length) bytes" -PercentComplete ([int](100 * $done / $Image.Length))
        }
        $destination.Flush($true)
    } finally {
        $destination.Dispose()
        Write-Progress -Activity "Writing disk $Number" -Completed
    }
}

function Get-DiskHash([int]$Number, [long]$Length) {
    $source = Open-RawDisk $Number
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $buffer = New-Object byte[] 1MB
        [long]$done = 0
        while ($done -lt $Length) {
            $want = [int][Math]::Min([long]$buffer.Length, $Length - $done)
            $count = 0
            while ($count -lt $want) {
                $read = $source.Read($buffer, $count, $want - $count)
                if ($read -le 0) { throw 'Read-back ended before the end of the image.' }
                $count += $read
            }
            [void]$sha.TransformBlock($buffer, 0, $count, $buffer, 0)
            $done += $count
            Write-Progress -Activity "Reading disk $Number" -Status "$done / $Length bytes" -PercentComplete ([int](100 * $done / $Length))
        }
        [void]$sha.TransformFinalBlock($buffer, 0, 0)
        return ([BitConverter]::ToString($sha.Hash).Replace('-', '').ToLowerInvariant())
    } finally {
        $sha.Dispose()
        $source.Dispose()
        Write-Progress -Activity "Reading disk $Number" -Completed
    }
}

$image = $null
$writing = $false
try {
    if ($ListOnly) {
        Show-UsbDisks @(Get-UsbDisks 0 '')
        exit 0
    }

    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $WhatIf -and -not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Administrator rights are required. Start Aurea-Preview-USB.cmd and allow the Windows prompt.'
    }

    $image = Request-PreviewImage @($PSScriptRoot, (Split-Path -Parent $PSScriptRoot))
    Write-Host "Image: $([IO.Path]::GetFileName($image.Path)) ($($image.Length) bytes)"
    $disks = @(Get-UsbDisks $image.Length $image.Path)
    Show-UsbDisks $disks
    $eligible = @($disks | Where-Object { -not $_.Reason })
    if ($eligible.Count -eq 0) { throw 'No suitable USB disk found. Connect a USB stick that can be erased.' }

    if (-not $PSBoundParameters.ContainsKey('DiskNumber')) {
        $answer = Read-Host 'Enter the disk number (Enter to cancel)'
        if (-not [int]::TryParse($answer, [ref]$DiskNumber)) { throw 'No valid disk number entered.' }
    }
    $target = $eligible | Where-Object { $_.Disk.Number -eq $DiskNumber }
    if (-not $target) { throw "Disk $DiskNumber is not available for writing." }

    Show-Target $target
    if (-not $WhatIf) {
        Write-Host 'All existing partitions and data on this disk will be lost.' -ForegroundColor Yellow
        if ((Read-Host 'Type ERASE to continue') -cne 'ERASE') { throw 'Cancelled.' }
    }

    $current = @(Get-UsbDisks $image.Length $image.Path) | Where-Object { $_.Disk.Number -eq $DiskNumber }
    if (-not $current -or $current.Reason -or -not (Test-SameDisk $target.Disk $current.Disk) -or
        (Get-PartitionSignature $target.Parts) -cne (Get-PartitionSignature $current.Parts)) {
        throw 'The target or its partitions changed, or it is no longer safe to write. Select the disk again.'
    }

    if ($WhatIf) {
        Write-Host "WhatIf: Would remove existing partitions on disk $DiskNumber, write $($image.Length) bytes in 1-MiB blocks and verify SHA-256 by reading them back."
        exit 0
    }

    $writing = $true
    if ($current.Disk.PartitionStyle -ne 'RAW') {
        Write-Host 'Removing existing partitions ...'
        Clear-Disk -InputObject $current.Disk -RemoveData -RemoveOEM -Confirm:$false
    }
    $current = @(Get-UsbDisks $image.Length $image.Path) | Where-Object { $_.Disk.Number -eq $DiskNumber }
    if (-not $current -or $current.Reason -or -not (Test-SameDisk $target.Disk $current.Disk) -or $current.Parts.Count -ne 0) {
        throw 'The target changed or its partitions could not be removed.'
    }

    Write-Host 'Writing image ...'
    Copy-ImageToDisk $image $DiskNumber
    $current = Get-Disk -Number $DiskNumber
    if ($current.BusType -ne 'USB' -or -not (Test-SameDisk $target.Disk $current)) {
        throw 'The target changed during writing. Cannot verify it.'
    }
    Write-Host 'Reading back the written image ...'
    $actual = Get-DiskHash $DiskNumber $image.Length
    if ($actual -ne $image.Hash) {
        throw (@('Read-back SHA-256 mismatch.', "Image $($image.Hash)", "Disk  $actual") -join [Environment]::NewLine)
    }
    Write-Host "Read-back SHA-256 matches: $actual"
    Write-Host 'Done. Start the PC from this USB drive in UEFI mode. Installing erases the disk you choose there.'
    exit 0
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    if ($writing) { Write-Host 'The USB disk may be incomplete. Do not boot it until a full write and verification succeed.' }
    exit 1
} finally {
    if ($image) { $image.Stream.Dispose() }
}
