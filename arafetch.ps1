# arafetch - random Arabic poetry, drawn as a Sixel image
# Needs Windows Terminal 1.22 or newer
param(
    [ValidateSet('gold', 'emerald', 'rose', 'ocean', 'random')]
    [string]$Theme = 'gold',
    [string]$Font,
    [int]$Size = 32,
    [string]$File = "$PSScriptRoot\poems.json"
)

if (-not $env:WT_SESSION) { return }    # Windows Terminal only
Add-Type -AssemblyName System.Drawing

# start color, middle color, end color
$themes = @{
    gold    = '#B8862F', '#FFE9A8', '#B8862F'
    emerald = '#1F9D73', '#C8FFE4', '#1F9D73'
    rose    = '#C2557A', '#FFD9E2', '#C2557A'
    ocean   = '#3A7BD5', '#C4F1FF', '#3A7BD5'
}
if ($Theme -eq 'random') { $Theme = $themes.Keys | Get-Random }

# -Font, else the bundled Amiri, else the first installed Arabic font
$family = $null
$amiri = "$PSScriptRoot\Amiri-Regular.ttf"
if (-not $Font -and (Test-Path $amiri)) {
    $private = New-Object System.Drawing.Text.PrivateFontCollection
    $private.AddFontFile($amiri)
    $family = $private.Families[0]
}
if (-not $family) {
    $installed = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
    $name = @($Font, 'Amiri', 'Sakkal Majalla', 'Arabic Typesetting', 'Segoe UI') |
        Where-Object { $_ -and $installed -contains $_ } | Select-Object -First 1
    $family = New-Object System.Drawing.FontFamily($name)
}

$poems = Get-Content $File -Raw -Encoding UTF8 | ConvertFrom-Json
$poem = $poems | Get-Random

# ---- Layout ----
$px = [System.Drawing.GraphicsUnit]::Pixel
$verseFont = New-Object System.Drawing.Font($family, [single]$Size, [System.Drawing.FontStyle]::Regular, $px)
$poetFont = New-Object System.Drawing.Font($family, [single]($Size * 0.75), [System.Drawing.FontStyle]::Regular, $px)
$format = New-Object System.Drawing.StringFormat
$format.FormatFlags = 'DirectionRightToLeft, NoWrap'
$format.Alignment = 'Center'

$probe = New-Object System.Drawing.Bitmap(1, 1)
$g = [System.Drawing.Graphics]::FromImage($probe)
$textWidth = ($poem.lines | ForEach-Object { $g.MeasureString($_, $verseFont).Width } |
    Measure-Object -Maximum).Maximum
$g.Dispose(); $probe.Dispose()

$columns = $Host.UI.RawUI.WindowSize.Width
$width = [int][Math]::Min($columns * 10, [Math]::Max(460, $textWidth + 120))
$lineHeight = [int]($verseFont.GetHeight() * 1.05)
$margin = 24
$dividerY = $margin + $lineHeight * @($poem.lines).Count + 14
$poetTop = $dividerY + 12
$height = [int]($poetTop + $poetFont.GetHeight() + $margin)

# ---- Draw in white; colors are added while encoding ----
$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'
$white = [System.Drawing.Brushes]::White

$y = $margin
foreach ($line in $poem.lines) {
    $box = New-Object System.Drawing.RectangleF(0, $y, $width, ($lineHeight * 1.3))
    $g.DrawString($line, $verseFont, $white, $box, $format)
    $y += $lineHeight
}

# Divider: two fading lines and three diamonds
$mid = [int]($width / 2)
foreach ($side in -1, 1) {
    for ($i = 0; $i -lt 120; $i += 4) {
        $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb((255 - $i * 2), 255, 255, 255), 2)
        $g.DrawLine($pen, ($mid + $side * (34 + $i)), $dividerY, ($mid + $side * (38 + $i)), $dividerY)
        $pen.Dispose()
    }
}
foreach ($d in @(@(0, 7), @(-20, 4), @(20, 4))) {
    $cx = $mid + $d[0]; $r = $d[1]
    $points = [System.Drawing.Point[]]@(
        [System.Drawing.Point]::new($cx, $dividerY - $r), [System.Drawing.Point]::new($cx + $r, $dividerY),
        [System.Drawing.Point]::new($cx, $dividerY + $r), [System.Drawing.Point]::new($cx - $r, $dividerY))
    $g.FillPolygon($white, $points)
}

$box = New-Object System.Drawing.RectangleF(0, $poetTop, $width, ($height - $poetTop))
$g.DrawString($poem.poet, $poetFont, $white, $box, $format)

# Frame: double line with a diamond on each corner and an open top center
$right = $width - 10; $bottom = $height - 10
foreach ($f in @(@(0, 2, 255), @(5, 1, 140))) {
    $in = $f[0]
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb($f[2], 255, 255, 255), $f[1])
    $l = 10 + $in; $t = 10 + $in; $rt = $right - $in; $bt = $bottom - $in
    $g.DrawLine($pen, $l, $t, ($mid - 26), $t)
    $g.DrawLine($pen, ($mid + 26), $t, $rt, $t)
    $g.DrawLine($pen, $l, $bt, $rt, $bt)
    $g.DrawLine($pen, $l, $t, $l, $bt)
    $g.DrawLine($pen, $rt, $t, $rt, $bt)
    $pen.Dispose()
}
foreach ($d in @(@(10, 10, 8), @($right, 10, 8), @(10, $bottom, 8), @($right, $bottom, 8), @($mid, 12, 9), @(($mid - 16), 12, 3), @(($mid + 16), 12, 3))) {
    $cx, $cy, $r = $d
    $points = [System.Drawing.Point[]]@(
        [System.Drawing.Point]::new($cx, $cy - $r), [System.Drawing.Point]::new($cx + $r, $cy),
        [System.Drawing.Point]::new($cx, $cy + $r), [System.Drawing.Point]::new($cx - $r, $cy))
    $g.FillPolygon($white, $points)
}
$g.Dispose()

# ---- Read the pixels ----
$rect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
$data = $bmp.LockBits($rect, 'ReadOnly', 'Format32bppArgb')
$pixels = New-Object byte[] ($data.Stride * $height)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $pixels, 0, $pixels.Length)
$bmp.UnlockBits($data); $bmp.Dispose()

# ---- Encode as Sixel: 9 gradient steps + muted poet color, 4 shades each ----
$stops = $themes[$Theme] | ForEach-Object { [System.Drawing.ColorTranslator]::FromHtml($_) }
$colors = @(foreach ($i in 0..8) {
    $a, $b, $t = if ($i -le 4) { $stops[0], $stops[1], ($i / 4) } else { $stops[1], $stops[2], (($i - 4) / 4) }
    , @(($a.R + ($b.R - $a.R) * $t), ($a.G + ($b.G - $a.G) * $t), ($a.B + ($b.B - $a.B) * $t))
})
$colors += , @(150, 150, 165)    # poet name

$esc = [char]27
$out = New-Object System.Text.StringBuilder
[void]$out.Append("${esc}P0;1q`"1;1;$width;$height")
foreach ($c in 0..9) {
    foreach ($n in 1..4) {
        $r, $gr, $bl = $colors[$c] | ForEach-Object { [int]($_ * $n / 4 * 100 / 255) }
        [void]$out.Append("#$($c * 4 + $n);2;$r;$gr;$bl")
    }
}

for ($top = 0; $top -lt $height; $top += 6) {
    $band = @{}    # color register -> one 6-bit value per column
    for ($bit = 0; $bit -lt 6 -and $top + $bit -lt $height; $bit++) {
        $isPoet = ($top + $bit) -ge $poetTop
        $offset = ($top + $bit) * $width * 4 + 3    # alpha byte
        for ($x = 0; $x -lt $width; $x++) {
            $shade = ($pixels[$offset + $x * 4] + 32) -shr 6
            if ($shade) {
                $c = if ($isPoet -and $x -gt 20 -and $x -lt $width - 20 -and ($top + $bit) -lt $height - 20) { 9 } else { [int][Math]::Floor($x * 9 / $width) }
                $key = $c * 4 + [Math]::Min(4, $shade)
                if (-not $band[$key]) { $band[$key] = New-Object int[] $width }
                $band[$key][$x] = $band[$key][$x] -bor (1 -shl $bit)
            }
        }
    }
    foreach ($key in $band.Keys) {
        [void]$out.Append("#$key")
        $row = $band[$key]
        for ($x = 0; $x -lt $width; $x += $run) {
            $run = 1
            while ($x + $run -lt $width -and $row[$x + $run] -eq $row[$x]) { $run++ }
            [void]$out.Append("!$run").Append([char](63 + $row[$x]))
        }
        [void]$out.Append('$')    # back to start of band
    }
    [void]$out.Append('-')        # next band
}
[void]$out.Append("$esc\")

$pad = [Math]::Max(0, [int][Math]::Floor(($columns - $width / 10) / 2))
Write-Host
Write-Host ((' ' * $pad) + $out.ToString())
