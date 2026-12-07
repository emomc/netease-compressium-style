$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$sourceDir = Join-Path $repoRoot "resource_pack\textures\blocks\compressium"
$desktop = [Environment]::GetFolderPath("Desktop")
$exportRoot = Join-Path $desktop "Compressium_Border_Art"
$sourceExport = Join-Path $exportRoot "source_layers"
$maskExport = Join-Path $exportRoot "art_masks"
$templateExport = Join-Path $exportRoot "art_templates_256"
$previewExport = Join-Path $exportRoot "preview"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

New-Item -ItemType Directory -Force -Path $sourceExport, $maskExport, $templateExport, $previewExport | Out-Null
Get-ChildItem -LiteralPath $sourceExport, $maskExport, $templateExport, $previewExport -Filter *.png -File -ErrorAction SilentlyContinue | Remove-Item -Force
Add-Type -AssemblyName System.Drawing

$rows = New-Object System.Collections.Generic.List[string]
$rows.Add("tier,width,height,nontransparent_pixels,min_alpha,max_alpha,bbox_left,bbox_top,bbox_right,bbox_bottom")

foreach ($tier in 1..9) {
    $sourcePath = Join-Path $sourceDir "layer_$tier.png"
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        throw "Missing source layer: $sourcePath"
    }

    Copy-Item -LiteralPath $sourcePath -Destination (Join-Path $sourceExport "layer_$tier.png") -Force
    $source = [System.Drawing.Bitmap]::FromFile($sourcePath)
    $width = $source.Width
    $height = $source.Height
    $mask = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $template = New-Object System.Drawing.Bitmap(($width * 8), ($height * 8), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $preview = New-Object System.Drawing.Bitmap(($width * 8), ($height * 8), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $count = 0
    $minAlpha = 255
    $maxAlpha = 0
    $left = $source.Width
    $top = $source.Height
    $right = -1
    $bottom = -1

    try {
        for ($y = 0; $y -lt $height; $y++) {
            for ($x = 0; $x -lt $width; $x++) {
                $pixel = $source.GetPixel($x, $y)
                $alpha = [int]$pixel.A
                $mask.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($alpha, 255, 255, 255))
                $templateColor = [System.Drawing.Color]::FromArgb($alpha, 255, 255, 255)

                $bg = if (([math]::Floor($x / 4) + [math]::Floor($y / 4)) % 2 -eq 0) {
                    [System.Drawing.Color]::FromArgb(255, 45, 45, 45)
                } else {
                    [System.Drawing.Color]::FromArgb(255, 78, 78, 78)
                }
                $r = [math]::Round(($bg.R * (255 - $alpha) + 255 * $alpha) / 255)
                $g = [math]::Round(($bg.G * (255 - $alpha) + 210 * $alpha) / 255)
                $b = [math]::Round(($bg.B * (255 - $alpha) + 70 * $alpha) / 255)
                $previewColor = [System.Drawing.Color]::FromArgb(255, $r, $g, $b)
                for ($yy = 0; $yy -lt 8; $yy++) {
                    for ($xx = 0; $xx -lt 8; $xx++) {
                        $template.SetPixel(($x * 8) + $xx, ($y * 8) + $yy, $templateColor)
                        $preview.SetPixel(($x * 8) + $xx, ($y * 8) + $yy, $previewColor)
                    }
                }

                if ($alpha -gt 0) {
                    $count++
                    $minAlpha = [math]::Min($minAlpha, $alpha)
                    $maxAlpha = [math]::Max($maxAlpha, $alpha)
                    $left = [math]::Min($left, $x)
                    $top = [math]::Min($top, $y)
                    $right = [math]::Max($right, $x)
                    $bottom = [math]::Max($bottom, $y)
                }
            }
        }

        $mask.Save((Join-Path $maskExport "layer_$tier.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        $template.Save((Join-Path $templateExport "layer_$tier.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        $preview.Save((Join-Path $previewExport "layer_$($tier)_preview.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $preview.Dispose()
        $template.Dispose()
        $mask.Dispose()
        $source.Dispose()
    }

    $rows.Add("$tier,$width,$height,$count,$minAlpha,$maxAlpha,$left,$top,$right,$bottom")
}

[System.IO.File]::WriteAllLines((Join-Path $exportRoot "layer_metadata.csv"), $rows, $utf8NoBom)
$readme = @"
Compressium Border Art Export

This folder contains the nine original Compressium overlay layers used by the addon.

source_layers\
  Original 32x32 PNG overlays copied from the addon resource pack.

art_masks\
  White RGBA masks with the original alpha preserved. Use these as the drawing guide.

art_templates_256\
  Transparent 256x256 editable templates, scaled with nearest-neighbor from the 32x32 masks.
  Keep the final artwork aligned to this grid; the addon generator will reduce it to 32x32.

preview\
  8x enlarged previews on a dark checkerboard background.

Important:
- These files are overlay layers, not complete block textures.
- The addon runtime uses 32x32 textures. You may draw on the 256x256 templates, then export/downscale to 32x32.
- Do not replace runtime textures with 256x256 files unless the geometry UV configuration is updated too.
- Preserve transparency outside the border and rank markings.
- The addon combines the finished overlay with each material base texture during generation.
- layer_metadata.csv records the alpha bounds for each tier.
"@
[System.IO.File]::WriteAllText((Join-Path $exportRoot "README.txt"), $readme.TrimStart(), $utf8NoBom)

Write-Output "Exported border art to: $exportRoot"
Get-ChildItem -Recurse -File $exportRoot | Select-Object FullName, Length
