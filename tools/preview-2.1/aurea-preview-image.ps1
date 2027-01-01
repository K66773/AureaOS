# Image discovery, download and verification shared by the USB writer and the VM launcher.

$script:PreviewRelease = 'https://github.com/K66773/AureaOS/releases/download/preview-2.1/'
$script:PreviewZip = 'AureaOS-Preview-2.1-build03306.zip'
$script:PreviewImage = 'AureaOS-Preview-2.1-build03306.img'

function Initialize-FileApi {
    if ('AureaFile' -as [type]) { return }
    Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using Microsoft.Win32.SafeHandles;

public static class AureaFile {
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool DeviceIoControl(SafeFileHandle file, uint controlCode,
        IntPtr input, uint inputSize, IntPtr output, uint outputSize,
        out uint returned, IntPtr overlapped);

    // FSCTL_SET_SPARSE. False on a file system without sparse files; the Windows error is kept.
    public static bool SetSparse(FileStream file) {
        uint returned;
        return DeviceIoControl(file.SafeFileHandle, 0x900C4, IntPtr.Zero, 0,
            IntPtr.Zero, 0, out returned, IntPtr.Zero);
    }

    [DllImport("kernel32.dll", SetLastError = true, EntryPoint = "DeviceIoControl")]
    static extern bool QueryRanges(SafeFileHandle file, uint controlCode,
        long[] input, uint inputSize, long[] output, uint outputSize,
        out uint returned, IntPtr overlapped);

    // FSCTL_QUERY_ALLOCATED_RANGES: start and end of every part of the file that holds data.
    // A file system without that call answers with one range for the whole file.
    public static long[] AllocatedRanges(FileStream file) {
        List<long> ranges = new List<long>();
        long length = file.Length, from = 0;
        long[] output = new long[2048];
        while (from < length) {
            long[] input = new long[] { from, length - from };
            uint returned;
            bool done = QueryRanges(file.SafeFileHandle, 0x940CF, input, 16, output, (uint)(output.Length * 8), out returned, IntPtr.Zero);
            int error = Marshal.GetLastWin32Error();
            if (!done && error != 234) { ranges.Clear(); ranges.Add(0); ranges.Add(length); return ranges.ToArray(); }
            int count = (int)(returned / 16);
            for (int i = 0; i < count; i++) { ranges.Add(output[2 * i]); ranges.Add(output[2 * i] + output[2 * i + 1]); }
            if (done || count == 0) break;
            from = ranges[ranges.Count - 1];
        }
        return ranges.ToArray();
    }

    // Copies input to output and seeks over blocks that are all zero. In a sparse
    // file those blocks take no space; in any other file Windows fills them with zeros.
    // Returns the SHA-256 of everything that was read, so the new file needs no second pass.
    public static string CopySkippingZeros(Stream input, FileStream output) {
        byte[] buffer = new byte[1 << 20];
        long total = 0;
        SHA256 sha = SHA256.Create();
        while (true) {
            int count = 0;
            while (count < buffer.Length) {
                int read = input.Read(buffer, count, buffer.Length - count);
                if (read <= 0) break;
                count += read;
            }
            if (count == 0) break;
            bool zero = true;
            for (int i = 0; i < count; i++) {
                if (buffer[i] != 0) { zero = false; break; }
            }
            if (zero) output.Seek(count, SeekOrigin.Current);
            else output.Write(buffer, 0, count);
            sha.TransformBlock(buffer, 0, count, null, 0);
            total += count;
        }
        output.SetLength(total);
        sha.TransformFinalBlock(buffer, 0, 0);
        return BitConverter.ToString(sha.Hash).Replace("-", "").ToLowerInvariant();
    }
}

// Reads a file and answers the empty parts of a sparse file with zeros without asking the
// disk for them. Windows holds back free space for every empty part that is read through its
// cache, so reading a sparse 3 GiB image the plain way can fill a nearly full drive.
public sealed class AureaSparseReader : Stream {
    readonly FileStream file;
    readonly long[] ranges;
    readonly long length;
    long position;
    int index;

    public AureaSparseReader(FileStream source) {
        file = source; length = source.Length; ranges = AureaFile.AllocatedRanges(source);
    }
    public override bool CanRead { get { return true; } }
    public override bool CanSeek { get { return true; } }
    public override bool CanWrite { get { return false; } }
    public override long Length { get { return length; } }
    public override long Position { get { return position; } set { position = value; index = 0; } }
    public override void Flush() { }
    public override long Seek(long offset, SeekOrigin origin) {
        Position = origin == SeekOrigin.Begin ? offset : origin == SeekOrigin.Current ? position + offset : length + offset;
        return position;
    }
    public override void SetLength(long value) { throw new NotSupportedException(); }
    public override void Write(byte[] buffer, int offset, int count) { throw new NotSupportedException(); }
    public override int Read(byte[] buffer, int offset, int count) {
        if (position >= length || count <= 0) return 0;
        if (count > length - position) count = (int)(length - position);
        while (index < ranges.Length && ranges[index + 1] <= position) index += 2;
        long dataFrom = index < ranges.Length ? ranges[index] : length;
        if (dataFrom > position) {
            int empty = (int)Math.Min((long)count, dataFrom - position);
            Array.Clear(buffer, offset, empty);
            position += empty;
            return empty;
        }
        int want = (int)Math.Min((long)count, ranges[index + 1] - position);
        file.Position = position;
        int got = file.Read(buffer, offset, want);
        position += got;
        return got;
    }
    protected override void Dispose(bool disposing) {
        if (disposing) file.Dispose();
        base.Dispose(disposing);
    }
}
"@
}

function Get-ExpectedHash([string]$Directory, [string]$Name) {
    # The list next to the tools belongs to this release. A download folder may still hold an older one.
    $sums = Join-Path $PSScriptRoot 'SHA256SUMS.txt'
    if (-not (Test-Path -LiteralPath $sums -PathType Leaf)) { $sums = Join-Path $Directory 'SHA256SUMS.txt' }
    if (-not (Test-Path -LiteralPath $sums -PathType Leaf)) {
        throw 'SHA256SUMS.txt is missing. Download it from the Preview 2.1 release and place it next to the image or ZIP.'
    }

    $entries = @(foreach ($line in Get-Content -LiteralPath $sums) {
        if ($line -match '^([0-9a-fA-F]{64})  (.+)$' -and $Matches[2] -ceq $Name) {
            $Matches[1].ToLowerInvariant()
        }
    })
    if ($entries.Count -ne 1) {
        throw "SHA256SUMS.txt must contain exactly one SHA-256 entry for $Name. Download the checksum file of the same release."
    }
    return $entries[0]
}

function Confirm-StreamHash([IO.Stream]$Stream, [string]$Name, [string]$Expected) {
    Write-Host "Checking SHA-256 for $Name ..."
    $Stream.Position = 0
    $actual = (Get-FileHash -InputStream $Stream -Algorithm SHA256).Hash.ToLowerInvariant()
    $Stream.Position = 0
    if ($actual -ne $Expected) {
        throw (@("SHA-256 mismatch for $Name.", "Expected $Expected", "Actual   $actual", 'Download the file again.') -join [Environment]::NewLine)
    }
    Write-Host "SHA-256 matches for $Name."
}

function Confirm-ImageLayout([IO.Stream]$Stream, [string]$Name) {
    if ($Stream.Length -lt 1MB -or ($Stream.Length % 512) -ne 0) {
        throw "$Name is not a sector-aligned raw disk image."
    }
    $header = New-Object byte[] 1024
    $Stream.Position = 0
    $read = 0
    while ($read -lt $header.Length) {
        $count = $Stream.Read($header, $read, $header.Length - $read)
        if ($count -eq 0) { throw "Unexpected end of image: $Name." }
        $read += $count
    }
    $Stream.Position = 0
    if ($header[510] -ne 0x55 -or $header[511] -ne 0xAA -or
        [Text.Encoding]::ASCII.GetString($header, 512, 8) -ne 'EFI PART') {
        throw "No GPT header found in $Name. Use the Preview installation image."
    }
}

function Expand-PreviewZip([IO.FileInfo]$Zip, [string]$ImageName, [string]$ImageHash) {
    $zipHash = Get-ExpectedHash $Zip.DirectoryName $Zip.Name
    $destination = Join-Path $Zip.DirectoryName $ImageName
    $temporary = Join-Path $Zip.DirectoryName ('.aurea-' + [guid]::NewGuid().ToString('N') + '.tmp')
    Initialize-FileApi
    $zipStream = [IO.File]::OpenRead($Zip.FullName)
    try {
        Confirm-StreamHash $zipStream $Zip.Name $zipHash
        Add-Type -AssemblyName System.IO.Compression
        $archive = New-Object IO.Compression.ZipArchive($zipStream, [IO.Compression.ZipArchiveMode]::Read, $true)
        try {
            if ($archive.Entries.Count -ne 1 -or $archive.Entries[0].FullName -cne $ImageName) {
                throw "Expected exactly one file named $ImageName in $($Zip.Name)."
            }
            Write-Host ('Extracting {0} ({1:N2} GiB). This takes a few minutes.' -f $ImageName, ($archive.Entries[0].Length / 1GB))
            $output = [IO.File]::Open($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
            try {
                # Most of the image is empty space. As a sparse file it takes far less room on the disk.
                [void][AureaFile]::SetSparse($output)
                $entry = $archive.Entries[0].Open()
                try { $actual = [AureaFile]::CopySkippingZeros($entry, $output) } finally { $entry.Dispose() }
                $output.Flush($true)
                if ($actual -ne $ImageHash) {
                    throw (@("SHA-256 mismatch for $ImageName.", "Expected $ImageHash", "Actual   $actual", 'Download the file again.') -join [Environment]::NewLine)
                }
                Confirm-ImageLayout $output $ImageName
            } finally { $output.Dispose() }
            # File.Move refuses an existing destination, including one created during extraction.
            [IO.File]::Move($temporary, $destination)
        } finally { $archive.Dispose() }
    } finally {
        $zipStream.Dispose()
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Find-PreviewFolder([string[]]$Directories) {
    # Windows unpacks the ZIP into a folder of the same name. An unpacked image saves unpacking it again.
    $places = @(foreach ($directory in $Directories) {
        if ($directory) { $directory; Join-Path $directory ([IO.Path]::GetFileNameWithoutExtension($script:PreviewZip)) }
    })
    foreach ($name in @($script:PreviewImage, $script:PreviewZip)) {
        foreach ($place in $places) {
            if (Test-Path -LiteralPath (Join-Path $place $name) -PathType Leaf) { return $place }
        }
    }
    return $null
}

function Save-ReleaseFile([string]$Name, [string]$Directory) {
    $curl = Get-Command 'curl.exe' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $curl) {
        throw "curl.exe is not part of this Windows version. Download $Name from $script:PreviewRelease$Name and place it next to this tool."
    }
    $target = Join-Path $Directory $Name
    $partial = $target + '.part'
    Write-Host "Downloading $Name ..."
    & $curl.Source '--location' '--fail' '--output' $partial ($script:PreviewRelease + $Name)
    if ($LASTEXITCODE -ne 0) {
        if ([IO.File]::Exists($partial)) { [IO.File]::Delete($partial) }
        throw "The download of $Name failed (curl code $LASTEXITCODE). Check the network connection and try again."
    }
    if ([IO.File]::Exists($target)) { [IO.File]::Delete($target) }
    [IO.File]::Move($partial, $target)
}

function Request-PreviewImage([string[]]$Directories) {
    # Finds the image or its ZIP next to the tools or one folder up. Offers the download when neither is there.
    $directory = Find-PreviewFolder $Directories
    $interactive = -not [Console]::IsInputRedirected
    if (-not $directory) {
        $missing = "The Preview 2.1 image was not found. Place $script:PreviewZip and SHA256SUMS.txt next to this tool."
        if (-not $interactive) { throw $missing }
        Write-Host 'The Preview 2.1 image is not in this folder.'
        $answer = Read-Host 'Download it from the GitHub release now? 284 MiB [Y/N]'
        if ($answer -notmatch '^\s*[Yy]') { throw $missing }
        $directory = $Directories[0]
        Save-ReleaseFile 'SHA256SUMS.txt' $directory
        Save-ReleaseFile $script:PreviewZip $directory
    } elseif (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'SHA256SUMS.txt') -PathType Leaf) -and
              -not (Test-Path -LiteralPath (Join-Path $directory 'SHA256SUMS.txt') -PathType Leaf) -and $interactive) {
        Write-Host 'SHA256SUMS.txt is missing next to the image. The image is not used without its checksum.'
        $answer = Read-Host 'Download SHA256SUMS.txt from the GitHub release now? [Y/N]'
        if ($answer -match '^\s*[Yy]') { Save-ReleaseFile 'SHA256SUMS.txt' $directory }
    }
    return Get-VerifiedPreviewImage $directory
}

function Get-VerifiedPreviewImage([string]$Directory) {
    $imageName = $script:PreviewImage
    $path = Join-Path $Directory $imageName
    $expected = Get-ExpectedHash $Directory $imageName
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        Expand-PreviewZip (Get-Item -LiteralPath (Join-Path $Directory $script:PreviewZip)) $imageName $expected
    }

    # Keep the verified file open for the caller so it cannot change before use.
    Initialize-FileApi
    $stream = New-Object AureaSparseReader([IO.File]::OpenRead($path))
    try {
        Confirm-StreamHash $stream $imageName $expected
        Confirm-ImageLayout $stream $imageName
        return [pscustomobject]@{
            Path = $path
            Length = $stream.Length
            Hash = $expected
            Stream = $stream
        }
    } catch {
        $stream.Dispose()
        throw
    }
}
