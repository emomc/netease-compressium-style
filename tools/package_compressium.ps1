$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$dist = Join-Path (Split-Path -Parent $repoRoot) (([System.IO.Path]::GetFileName($repoRoot)) + "_artifacts")
New-Item -ItemType Directory -Force -Path $dist | Out-Null

$behaviorZip = Join-Path $dist "CompressiumStyle_Behavior.zip"
$resourceZip = Join-Path $dist "CompressiumStyle_Resources.zip"
$behaviorMcpack = Join-Path $dist "CompressiumStyle_Behavior.mcpack"
$resourceMcpack = Join-Path $dist "CompressiumStyle_Resources.mcpack"
$addonZip = Join-Path $dist "CompressiumStyle.zip"
$addon = Join-Path $dist "CompressiumStyle.mcaddon"
# Keep review staging outside the MCStudio project. The automatic uploader may
# scan the project while packaging; an in-project staging folder creates an
# extra dist/... directory layer and triggers review error 6.
$reviewRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("CompressiumStyle_CodeReview_" + [System.IO.Path]::GetFileName($repoRoot))
$reviewZip = Join-Path $dist "CompressiumStyle_CodeReview.zip"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function New-StandardZipFromDirectory {
    param(
        [string]$SourceDirectory,
        [string]$DestinationZip
    )
    if (Test-Path -LiteralPath $DestinationZip) {
        Remove-Item -LiteralPath $DestinationZip -Force
    }
    $source = (Resolve-Path -LiteralPath $SourceDirectory).Path.TrimEnd('\') + '\'
    $archive = [System.IO.Compression.ZipFile]::Open($DestinationZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        # Preserve empty directories required by the NetEase review layout,
        # notably behavior_pack/entities, which file-only ZIP creation drops.
        Get-ChildItem -LiteralPath $SourceDirectory -Recurse -Directory | ForEach-Object {
            $relative = $_.FullName.Substring($source.Length).Replace('\', '/')
            $hasFiles = Get-ChildItem -LiteralPath $_.FullName -Recurse -File | Select-Object -First 1
            if (-not $hasFiles) {
                $archive.CreateEntry(($relative.TrimEnd('/') + '/')) | Out-Null
            }
        }
        Get-ChildItem -LiteralPath $SourceDirectory -Recurse -File | ForEach-Object {
            $entryName = $_.FullName.Substring($source.Length).Replace('\', '/')
            $entry = $archive.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
            $input = [System.IO.File]::OpenRead($_.FullName)
            $output = $entry.Open()
            try { $input.CopyTo($output) } finally { $output.Dispose(); $input.Dispose() }
        }
    } finally {
        $archive.Dispose()
    }
}

function New-StandardZipFromFiles {
    param(
        [string[]]$Files,
        [string]$DestinationZip
    )
    if (Test-Path -LiteralPath $DestinationZip) {
        Remove-Item -LiteralPath $DestinationZip -Force
    }
    $archive = [System.IO.Compression.ZipFile]::Open($DestinationZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $Files) {
            $entryName = [System.IO.Path]::GetFileName($file).Replace('\', '/')
            $entry = $archive.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
            $input = [System.IO.File]::OpenRead($file)
            $output = $entry.Open()
            try { $input.CopyTo($output) } finally { $output.Dispose(); $input.Dispose() }
        }
    } finally {
        $archive.Dispose()
    }
}

New-StandardZipFromDirectory -SourceDirectory (Join-Path $repoRoot "behavior_pack") -DestinationZip $behaviorZip
New-StandardZipFromDirectory -SourceDirectory (Join-Path $repoRoot "resource_pack") -DestinationZip $resourceZip
Copy-Item -LiteralPath $behaviorZip -Destination $behaviorMcpack -Force
Copy-Item -LiteralPath $resourceZip -Destination $resourceMcpack -Force
New-StandardZipFromFiles -Files @($behaviorMcpack, $resourceMcpack) -DestinationZip $addonZip
Copy-Item -LiteralPath $addonZip -Destination $addon -Force

# Code-review uploads expect the pack directories at the archive root.
# Keep this staging tree limited to the two standard pack folders so no
# workspace files (scripts, docs, or previous build artifacts) are included.
if (Test-Path -LiteralPath $reviewRoot) {
    Remove-Item -LiteralPath $reviewRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $reviewRoot | Out-Null
Copy-Item -LiteralPath (Join-Path $repoRoot "behavior_pack") -Destination (Join-Path $reviewRoot "behavior_pack") -Recurse -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "resource_pack") -Destination (Join-Path $reviewRoot "resource_pack") -Recurse -Force
New-StandardZipFromDirectory -SourceDirectory $reviewRoot -DestinationZip $reviewZip
Remove-Item -LiteralPath $reviewRoot -Recurse -Force

Remove-Item -LiteralPath $behaviorZip, $resourceZip, $addonZip -Force
Get-ChildItem -LiteralPath $dist -File | Select-Object Name, Length
