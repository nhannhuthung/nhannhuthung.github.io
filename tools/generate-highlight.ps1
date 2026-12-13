# Builds the banknote highlight on the Collection page from theme folders,
# and makes the page take turns between them on its own.
#
# Each theme is a folder of square pictures in images/highlight/banknote/:
#     images/highlight/banknote/original/
#     images/highlight/banknote/paintings/     <- add as many as you like
# with a captions.txt that sets the pictures' order and captions:
#     file name | English caption | Vietnamese caption
#
# images/highlight/banknote/rotation.txt says which themes take turns, in
# what order, and for how many days each:
#     days: 3
#     start: 2026-12-13
#     paintings
#     original
# Both kinds of file are written for you the first time; edit them, then
# run this again:
#     Windows:  powershell -ExecutionPolicy Bypass -File tools/generate-highlight.ps1
#     Ubuntu:   pwsh -File tools/generate-highlight.ps1
#
# Run it after adding a theme, pictures or captions. The rotation itself needs
# nothing: the page works out today's theme from the date, so it changes every
# few days without running or pushing anything. To look at any theme, open
#     collection.html?theme=<folder name>

param([string]$Theme)   # no longer needed: the themes rotate (see rotation.txt)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$themesDir = Join-Path $root 'images/highlight/banknote'
$rotationFile = Join-Path $themesDir 'rotation.txt'
$outFile = Join-Path $root 'scripts/highlight.js'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pictureRe = '\.(jpe?g|png|webp)$'

if ($Theme) {
    "Note: the highlight now rotates on its own, so -Theme is no longer needed."
    "  To look at '$Theme' any day, open collection.html?theme=$Theme"
    "  To show only one theme, put # in front of the others in rotation.txt."
    ""
}

$folders = @(Get-ChildItem $themesDir -Directory | Sort-Object Name | ForEach-Object { $_.Name })
if (-not $folders.Count) { throw "There are no theme folders in images/highlight/banknote/ yet." }

function Write-NewLines([string]$path, [string[]]$lines) {
    $existing = [IO.File]::ReadAllText($path, $utf8)
    $nl = if ($existing.Contains("`r`n")) { "`r`n" } else { "`n" }
    $text = if ($existing.EndsWith("`n")) { '' } else { $nl }
    [IO.File]::AppendAllText($path, $text + ($lines -join $nl) + $nl, $utf8)
}

# ---- rotation.txt: which themes, in what order, how many days each --------
$days = 3
$start = (Get-Date).ToString('yyyy-MM-dd')
$order = @()
$leftOut = @{}
if (Test-Path $rotationFile) {
    foreach ($line in [IO.File]::ReadAllLines($rotationFile, $utf8)) {
        $text = $line.Trim()
        if (-not $text) { continue }
        if ($text.StartsWith('#')) {
            # "# paintings" leaves that theme out; any other # line is a note
            $name = $text.TrimStart('#').Trim()
            if ($folders -contains $name) { $leftOut[$name] = $true }
            continue
        }
        if ($text -match '^days\s*:\s*(\d+)$') { $days = [Math]::Max(1, [int]$Matches[1]); continue }
        if ($text -match '^start\s*:\s*(\d{4}-\d{2}-\d{2})$') { $start = $Matches[1]; continue }
        $order += $text
    }
}

# theme folders rotation.txt doesn't mention yet join the end of the rotation
$newThemes = @($folders | Where-Object { $order -notcontains $_ -and -not $leftOut.ContainsKey($_) })
if (-not (Test-Path $rotationFile)) {
    # first run: the theme showing until now goes first, so today stays the same
    if (Test-Path $outFile) {
        $shown = [regex]::Match([IO.File]::ReadAllText($outFile, $utf8), 'theme:\s*"([^"]+)"')
        if ($shown.Success -and $newThemes -contains $shown.Groups[1].Value) {
            $newThemes = @($shown.Groups[1].Value) + @($newThemes | Where-Object { $_ -ne $shown.Groups[1].Value })
        }
    }
    $header = @(
        '# Banknote highlight themes. The page shows them in this order, each for'
        '# "days" days counted from "start", then begins again from the top.'
        '# Put # in front of a theme to leave it out. Theme folders added later are'
        '# appended at the end the next time you run tools/generate-highlight.ps1.'
        '# To show a single theme, leave only that one without a #.'
        ''
        "days: $days"
        "start: $start"
        ''
    )
    [IO.File]::WriteAllLines($rotationFile, [string[]]($header + $newThemes), $utf8)
} elseif ($newThemes.Count) {
    Write-NewLines $rotationFile $newThemes
}
$order += $newThemes

# ---- each theme's captions.txt: its pictures, in order, with captions -----
$captionHeader = @(
    '# Banknote highlight - one line per picture, in the order shown on the page:'
    '#     file name | English caption | Vietnamese caption'
    '# Move a line up or down to move its picture. Put # in front of a line to hide'
    '# that picture without deleting it. Pictures added to this folder later are'
    '# appended at the end (with empty captions) the next time you run'
    '# tools/generate-highlight.ps1. Captions cannot contain the | character.'
    ''
)

function Read-Theme([string]$name) {
    $folder = Join-Path $themesDir $name
    $captionsFile = Join-Path $folder 'captions.txt'
    $pictures = @(Get-ChildItem $folder -File | Where-Object { $_.Name -match $pictureRe } |
        Sort-Object Name | ForEach-Object { $_.Name })

    $entries = @(); $hidden = @{}
    if (Test-Path $captionsFile) {
        foreach ($line in [IO.File]::ReadAllLines($captionsFile, $utf8)) {
            $text = $line.Trim()
            if (-not $text) { continue }
            $isHidden = $text.StartsWith('#')
            if ($isHidden) { $text = $text.TrimStart('#').Trim() }
            $parts = $text -split '\|'
            $file = $parts[0].Trim()
            if ($file -notmatch $pictureRe) { continue }   # a note, not a picture line
            if ($isHidden) { $hidden[$file] = $true; continue }
            $entries += [pscustomobject]@{
                file = $file
                en   = if ($parts.Count -gt 1) { $parts[1].Trim() } else { '' }
                vi   = if ($parts.Count -gt 2) { $parts[2].Trim() } else { '' }
            }
        }
    }

    # pictures captions.txt doesn't mention yet go at the end
    $listed = @{}
    foreach ($e in $entries) { $listed[$e.file] = $true }
    $added = @($pictures | Where-Object { -not $listed.ContainsKey($_) -and -not $hidden.ContainsKey($_) })
    $addedLines = @($added | ForEach-Object { "$_ | | " })
    if (-not (Test-Path $captionsFile)) {
        [IO.File]::WriteAllLines($captionsFile, [string[]]($captionHeader + $addedLines), $utf8)
    } elseif ($added.Count) {
        Write-NewLines $captionsFile $addedLines
    }
    foreach ($file in $added) { $entries += [pscustomobject]@{ file = $file; en = ''; vi = '' } }

    $tiles = @($entries | Where-Object { $pictures -contains $_.file })
    [pscustomobject]@{
        name        = $name
        tiles       = $tiles
        hidden      = $hidden.Count
        added       = $added
        uncaptioned = @($tiles | Where-Object { -not $_.en -or -not $_.vi } | ForEach-Object { $_.file })
        missing     = @($entries | Where-Object { $pictures -notcontains $_.file } | ForEach-Object { $_.file })
    }
}

$themes = @()
$skipped = @()
foreach ($name in $order) {
    if ($folders -notcontains $name) { $skipped += "$name (no such folder)"; continue }
    $t = Read-Theme $name
    if (-not $t.tiles.Count) { $skipped += "$name (no pictures)"; continue }
    $themes += $t
}
if (-not $themes.Count) { throw "No theme in rotation.txt has any pictures to show." }

# ---- scripts/highlight.js -------------------------------------------------
function JsString([string]$s) { '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"' }

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine('// AUTO-GENERATED by tools/generate-highlight.ps1 - do not edit by hand.')
[void]$sb.AppendLine('// Which themes take turns, and for how long: images/highlight/banknote/rotation.txt.')
[void]$sb.AppendLine("// Each theme's pictures, order and captions: its folder's captions.txt.")
[void]$sb.AppendLine('const highlightThemes = {')
[void]$sb.AppendLine("    days: $days,")
[void]$sb.AppendLine("    start: $(JsString $start),")
[void]$sb.AppendLine('    themes: [')
foreach ($t in $themes) {
    [void]$sb.AppendLine("        { name: $(JsString $t.name), tiles: [")
    foreach ($tile in $t.tiles) {
        $src = "images/highlight/banknote/$($t.name)/$($tile.file)"
        [void]$sb.AppendLine("            { src: $(JsString $src), en: $(JsString $tile.en), vi: $(JsString $tile.vi) },")
    }
    [void]$sb.AppendLine('        ] },')
}
[void]$sb.AppendLine('    ]')
[void]$sb.AppendLine('};')
[IO.File]::WriteAllText($outFile, $sb.ToString(), $utf8)

# ---- report ---------------------------------------------------------------
# the same sum the page does: whole days since "start" (UTC), in blocks of "days"
$startDate = [DateTime]::ParseExact($start, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$elapsed = [Math]::Max(0, [int][Math]::Floor(([DateTime]::UtcNow.Date - $startDate).TotalDays))
$block = [int][Math]::Floor($elapsed / $days)
$todayTheme = $themes[$block % $themes.Count].name
$nextTheme = $themes[($block + 1) % $themes.Count].name
$nextDate = $startDate.AddDays(($block + 1) * $days).ToString('yyyy-MM-dd')

"Rotation: every $days day(s) from $start, in this order: $(($themes | ForEach-Object { $_.name }) -join ' -> ')"
if ($themes.Count -gt 1) { "Showing today: $todayTheme   (changes to $nextTheme on $nextDate)" }
else { "Showing: $todayTheme (the only theme, so nothing rotates)" }
foreach ($t in $themes) {
    "  $($t.name): $($t.tiles.Count) pictures" + $(if ($t.hidden) { ", $($t.hidden) hidden" } else { '' })
}
"Wrote scripts/highlight.js"
if ($newThemes.Count) { ""; "Added to rotation.txt: $($newThemes -join ', ')" }
foreach ($t in $themes) {
    if ($t.added.Count) {
        ""
        "$($t.name): added to captions.txt (fill in their captions, then run this again):"
        $t.added | ForEach-Object { "  $_" }
    }
    $stillMissing = @($t.uncaptioned | Where-Object { $t.added -notcontains $_ })
    if ($stillMissing.Count) {
        ""
        "$($t.name): still missing a caption (is captions.txt saved?):"
        $stillMissing | ForEach-Object { "  $_" }
    }
    if ($t.missing.Count) {
        ""
        "$($t.name): in captions.txt but not in the folder (skipped):"
        $t.missing | ForEach-Object { "  $_" }
    }
}
if ($skipped.Count) { ""; "Left out of the rotation:"; $skipped | ForEach-Object { "  $_" } }
