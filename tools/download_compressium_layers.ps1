$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$destination = Join-Path $repoRoot "resource_pack\textures\blocks\compressium"
New-Item -ItemType Directory -Force -Path $destination | Out-Null
$headers = @{ "User-Agent" = "Codex" }

foreach ($tier in 1..9) {
    $url = "https://raw.githubusercontent.com/nanite/Compressium/26.1/src/main/resources/assets/compressium/textures/block/layer_$tier.png"
    $path = Join-Path $destination "layer_$tier.png"
    Invoke-WebRequest -UseBasicParsing -Headers $headers -Uri $url -OutFile $path
}

Add-Type -AssemblyName System.Drawing
foreach ($file in Get-ChildItem -LiteralPath $destination -Filter "layer_*.png" -File) {
    $image = [System.Drawing.Image]::FromFile($file.FullName)
    try {
        if ($image.Width -ne 32 -or $image.Height -ne 32) {
            throw "Expected 32x32 texture: $($file.Name), got $($image.Width)x$($image.Height)."
        }
        $bitmap = New-Object System.Drawing.Bitmap($file.FullName)
        try {
            $transparent = 0
            for ($y = 0; $y -lt $bitmap.Height; $y++) {
                for ($x = 0; $x -lt $bitmap.Width; $x++) {
                    if ($bitmap.GetPixel($x, $y).A -eq 0) { $transparent++ }
                }
            }
            Write-Output "$($file.Name): transparent=$transparent/$($bitmap.Width * $bitmap.Height)"
        } finally {
            $bitmap.Dispose()
        }
    } finally {
        $image.Dispose()
    }
}

Write-Output "Downloaded $((Get-ChildItem -LiteralPath $destination -Filter 'layer_*.png' -File).Count) original Compressium layer textures."
