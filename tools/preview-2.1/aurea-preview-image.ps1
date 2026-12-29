# Image discovery and verification shared by the USB writer and VM launcher.

function Get-ExpectedHash([string]$Directory, [string]$Name) {
    $sums = Join-Path $Directory 'SHA256SUMS.txt'
    if (-not (Test-Path -LiteralPath $sums -PathType Leaf)) {
        throw 'SHA256SUMS.txt is missing. Download it from the Preview release and place it next to the image or ZIP.'
    }

    $entries = @(foreach ($line in Get-Content -LiteralPath $sums) {
        if ($line -match '^([0-9a-fA-F]{64})  (.+)$' -and $Matches[2] -ceq $Name) {
            $Matches[1].ToLowerInvariant()
        }
    })
    if ($entries.Count -ne 1) {
        throw "SHA256SUMS.txt must contain exactly one SHA-256 entry for $Name. Download the matching release checksum file."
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
    $zipStream = [IO.File]::OpenRead($Zip.FullName)
    try {
        Confirm-StreamHash $zipStream $Zip.Name $zipHash
        Add-Type -AssemblyName System.IO.Compression
        $archive = New-Object IO.Compression.ZipArchive($zipStream, [IO.Compression.ZipArchiveMode]::Read, $true)
        try {
            if ($archive.Entries.Count -ne 1 -or $archive.Entries[0].FullName -cne $ImageName) {
                throw "Expected exactly one file named $ImageName in $($Zip.Name)."
            }
            Write-Host "Extracting $ImageName ..."
            $output = [IO.File]::Open($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
            try {
                $entry = $archive.Entries[0].Open()
                try { $entry.CopyTo($output, 1MB) } finally { $entry.Dispose() }
                $output.Flush()
                Confirm-StreamHash $output $ImageName $ImageHash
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

function Get-VerifiedPreviewImage([string]$Directory) {
    $images = @(Get-ChildItem -LiteralPath $Directory -Filter 'AureaOS-Preview-*.img' -File)
    if ($images.Count -gt 1) {
        throw 'More than one Preview image found. Keep only the image you want to use in the tools folder.'
    }
    if ($images.Count -eq 0) {
        $zips = @(Get-ChildItem -LiteralPath $Directory -Filter 'AureaOS-Preview-*.zip' -File)
        if ($zips.Count -ne 1) {
            throw 'Place one AureaOS-Preview-*.zip or AureaOS-Preview-*.img and SHA256SUMS.txt next to the scripts.'
        }
        $imageName = [IO.Path]::ChangeExtension($zips[0].Name, '.img')
        $expected = Get-ExpectedHash $Directory $imageName
        Expand-PreviewZip $zips[0] $imageName $expected
        $path = Join-Path $Directory $imageName
    } else {
        $path = $images[0].FullName
        $imageName = $images[0].Name
        $expected = Get-ExpectedHash $Directory $imageName
    }

    # Keep the verified file open for the caller so it cannot change before use.
    $stream = [IO.File]::OpenRead($path)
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
