param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$sourcePath = Join-Path $ProjectRoot "assets\source\gtbikev-key-art.png"
$logoPath = Join-Path $ProjectRoot "assets\logo\gtbike-v-logo.png"
$outputRoot = Join-Path $ProjectRoot "dist\openiv-import"
$screenOutput = Join-Path $outputRoot "screens"
$logoOutput = Join-Path $outputRoot "logo"

if (-not (Test-Path $sourcePath)) {
    throw "Missing source artwork: $sourcePath"
}
if (-not (Test-Path $logoPath)) {
    throw "Missing official logo: $logoPath"
}

New-Item -ItemType Directory -Force -Path $screenOutput, $logoOutput | Out-Null

function New-GTBikeScreen {
    param(
        [string]$Destination,
        [int]$Variant,
        [string]$Caption
    )

    $width = 1920
    $height = 1080
    $canvas = New-Object System.Drawing.Bitmap($width, $height)
    $canvas.SetResolution(96, 96)
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $source = [System.Drawing.Image]::FromFile($sourcePath)
    try {
        $shift = (($Variant % 7) - 3) * 12
        $cropWidth = [int]($source.Height * (16.0 / 9.0))
        $cropX = [Math]::Max(0, [Math]::Min($source.Width - $cropWidth, (($source.Width - $cropWidth) / 2) + $shift))
        $srcRect = New-Object System.Drawing.Rectangle($cropX, 0, $cropWidth, $source.Height)
        $dstRect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
        $graphics.DrawImage($source, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)

        $tint = [System.Drawing.Color]::FromArgb(28 + (($Variant % 4) * 5), 0, 130 + (($Variant * 9) % 50), 170)
        $graphics.FillRectangle((New-Object System.Drawing.SolidBrush($tint)), 0, 0, $width, $height)

        $shade = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            (New-Object System.Drawing.Point(0, 0)),
            (New-Object System.Drawing.Point(1250, 0)),
            [System.Drawing.Color]::FromArgb(225, 3, 13, 24),
            [System.Drawing.Color]::FromArgb(0, 3, 13, 24)
        )
        $graphics.FillRectangle($shade, 0, 0, 1250, $height)
        $shade.Dispose()

        $accent = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 40, 229, 238))
        $graphics.FillRectangle($accent, 108, 735, 82, 7)
        $accent.Dispose()

        # Draw the enhanced transparent GTBike V logo directly over the artwork.
        # Its white separation stroke and dark keyline work on either background.
        $logo = [System.Drawing.Image]::FromFile($logoPath)
        $logoWidth = 480
        $logoHeight = [int]($logo.Height * ($logoWidth / [double]$logo.Width))
        $graphics.DrawImage(
            $logo,
            (New-Object System.Drawing.Rectangle(108, 535, $logoWidth, $logoHeight)),
            (New-Object System.Drawing.Rectangle(0, 0, $logo.Width, $logo.Height)),
            [System.Drawing.GraphicsUnit]::Pixel
        )
        $logo.Dispose()

        $eyebrowFont = New-Object System.Drawing.Font("Arial", 19, [System.Drawing.FontStyle]::Bold)
        $captionFont = New-Object System.Drawing.Font("Arial", 30, [System.Drawing.FontStyle]::Bold)
        $smallFont = New-Object System.Drawing.Font("Arial", 16, [System.Drawing.FontStyle]::Regular)
        $white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(242, 248, 252, 255))
        $muted = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(205, 174, 196, 210))

        $graphics.DrawString("GTBIKE V  /  LOS SANTOS CYCLING", $eyebrowFont, $muted, 108, 765)
        $graphics.DrawString($Caption.ToUpperInvariant(), $captionFont, $white, 104, 808)
        $graphics.DrawString("RIDE  /  EXPLORE  /  COMPETE", $smallFont, $muted, 108, 874)

        $eyebrowFont.Dispose()
        $captionFont.Dispose()
        $smallFont.Dispose()
        $white.Dispose()
        $muted.Dispose()

        $canvas.Save($Destination, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $source.Dispose()
        $graphics.Dispose()
        $canvas.Dispose()
    }
}

$captions = @(
    "Welcome to GTBike V",
    "Every street is a new route",
    "Climb higher. Descend faster.",
    "Find your line through the city",
    "Two wheels. One open world.",
    "Meet the crew at golden hour",
    "Build the bike. Own the road.",
    "From downtown to the mountain pass",
    "Leave traffic behind",
    "Chase the coast",
    "Ride beyond the map",
    "The city moves at your pace"
)

New-GTBikeScreen -Destination (Join-Path $screenOutput "loadingscreen_startup.png") -Variant 0 -Caption "Welcome to GTBike V"

0..17 | ForEach-Object {
    New-GTBikeScreen `
        -Destination (Join-Path $screenOutput ("loadingnewsscreenbg{0}.png" -f $_)) `
        -Variant ($_ + 1) `
        -Caption $captions[$_ % $captions.Count]
}

0..29 | ForEach-Object {
    New-GTBikeScreen `
        -Destination (Join-Path $screenOutput ("loadingscreen{0}.png" -f $_)) `
        -Variant ($_ + 19) `
        -Caption $captions[$_ % $captions.Count]
}

Copy-Item $logoPath (Join-Path $logoOutput "gtbike-v-logo.png") -Force

$manifest = [ordered]@{
    name = "GTBike V Loading Screen"
    edition = "GTA V Legacy / OpenIV"
    generated = (Get-Date).ToString("s")
    startupScreens = 1
    frontendScreens = 18
    platformScreens = 30
    textureRule = "The texture entry name inside each YTD must match the original entry exactly."
}
$manifest | ConvertTo-Json | Set-Content -Encoding UTF8 (Join-Path $outputRoot "manifest.json")

Write-Host "Built 49 screen images in $screenOutput"
Write-Host "Open docs\INSTALL-OPENIV.md for the safe import workflow."
