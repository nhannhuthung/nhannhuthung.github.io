# Makes smaller copies of every banknote photo so the country pages load fast:
#   images/collection-small/    long edge 240 px   - the thumbnails in each row
#   images/collection-medium/   long edge 1000 px  - the photos in an open sleeve
# The originals in images/collection/ are only downloaded by the full-window viewer.
#
# Run it after adding, replacing or rotating photos. Photos whose copies are
# already up to date are skipped, so later runs are quick:
#     Windows:  powershell -ExecutionPolicy Bypass -File tools/generate-thumbnails.ps1
#     Ubuntu:   pwsh -File tools/generate-thumbnails.ps1
# Windows uses its built-in System.Drawing; Ubuntu has no System.Drawing, so
# there the resizing is done by ImageMagick instead. Both give the same copies.
#
# Until a new photo has copies, the page falls back to the original, so
# forgetting to run this only makes that photo slower, never broken.

$ErrorActionPreference = 'Stop'

# Windows PowerShell 5.1 has no $IsWindows; its edition is "Desktop"
$onWindows = ($PSVersionTable.PSEdition -eq 'Desktop') -or $IsWindows
if ($onWindows) {
    Add-Type -AssemblyName System.Drawing
} else {
    # ImageMagick 7 is "magick"; Ubuntu's package (version 6) is "convert"
    $magick = Get-Command magick, convert -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $magick) {
        throw "ImageMagick is not installed. Install it once with:  sudo apt install imagemagick"
    }
}

$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'images/collection'
$sizes = @(
    @{ folder = Join-Path $root 'images/collection-small';  long = 240;  quality = 78 },
    @{ folder = Join-Path $root 'images/collection-medium'; long = 1000; quality = 82 }
)

if ($onWindows) {
    $jpeg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
}

# ImageMagick version: -auto-orient follows the EXIF rotation flag, the ">" in
# the size only ever shrinks, and -strip drops the (now applied) flag.
function Save-ResizedMagick([string]$inPath, [string]$outPath, [int]$long, [int]$quality) {
    New-Item -ItemType Directory -Force (Split-Path $outPath) | Out-Null
    & $magick.Source $inPath -auto-orient -resize "${long}x${long}>" -strip -quality $quality $outPath
    if ($LASTEXITCODE -ne 0) { throw "ImageMagick could not resize $inPath" }
}

# Photos turned in Windows Photos often keep their pixels as they were and
# store the turn as an EXIF "orientation" flag. Browsers follow the flag, so
# the copies must be turned for real or they would come out sideways.
$orientationFix = @{
    2 = 'RotateNoneFlipX'; 3 = 'Rotate180FlipNone'; 4 = 'Rotate180FlipX'; 5 = 'Rotate90FlipX'
    6 = 'Rotate90FlipNone'; 7 = 'Rotate270FlipX';   8 = 'Rotate270FlipNone'
}

function Save-Resized($image, [string]$outPath, [int]$long, [long]$quality) {
    $scale = [Math]::Min(1.0, $long / [Math]::Max($image.Width, $image.Height))
    $w = [Math]::Max(1, [int][Math]::Round($image.Width * $scale))
    $h = [Math]::Max(1, [int][Math]::Round($image.Height * $scale))

    $bitmap = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $g = [System.Drawing.Graphics]::FromImage($bitmap)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.CompositingQuality = 'HighQuality'
    $g.Clear([System.Drawing.Color]::White)
    $g.DrawImage($image, 0, 0, $w, $h)

    $params = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, $quality)
    New-Item -ItemType Directory -Force (Split-Path $outPath) | Out-Null
    $bitmap.Save($outPath, $jpeg, $params)
    $g.Dispose(); $bitmap.Dispose()
}

$made = 0; $upToDate = 0
$photos = Get-ChildItem $source -Recurse -Include *.jpg, *.jpeg
foreach ($photo in $photos) {
    $relative = $photo.FullName.Substring($source.Length + 1)
    $pending = @($sizes | Where-Object {
        $out = Join-Path $_.folder $relative
        -not (Test-Path $out) -or (Get-Item $out).LastWriteTime -lt $photo.LastWriteTime
    })
    if (-not $pending.Count) { $upToDate++; continue }

    if (-not $onWindows) {
        foreach ($size in $pending) {
            Save-ResizedMagick $photo.FullName (Join-Path $size.folder $relative) $size.long $size.quality
        }
        $made++
        continue
    }

    $image = [System.Drawing.Image]::FromFile($photo.FullName)
    try {
        if ($image.PropertyIdList -contains 0x0112) {
            $flag = [BitConverter]::ToUInt16($image.GetPropertyItem(0x0112).Value, 0)
            if ($orientationFix.ContainsKey([int]$flag)) {
                $image.RotateFlip([System.Drawing.RotateFlipType]$orientationFix[[int]$flag])
            }
        }
        foreach ($size in $pending) {
            Save-Resized $image (Join-Path $size.folder $relative) $size.long $size.quality
        }
    } finally {
        $image.Dispose()
    }
    $made++
}

# copies whose original was renamed or deleted
$removed = 0
foreach ($size in $sizes) {
    if (-not (Test-Path $size.folder)) { continue }
    foreach ($copy in Get-ChildItem $size.folder -Recurse -File) {
        $relative = $copy.FullName.Substring($size.folder.Length + 1)
        if (-not (Test-Path (Join-Path $source $relative))) { Remove-Item $copy.FullName; $removed++ }
    }
}

"Photos: $($photos.Count)  (new or changed: $made, already up to date: $upToDate)"
if ($removed) { "Removed $removed copies whose original no longer exists." }
foreach ($size in $sizes) {
    $total = (Get-ChildItem $size.folder -Recurse -File | Measure-Object Length -Sum).Sum
    "{0}: {1:N1} MB" -f (Split-Path $size.folder -Leaf), ($total / 1MB)
}
