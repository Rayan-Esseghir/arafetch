# arafetch 2.0 - random Arabic poetry, drawn as a Sixel image
# Needs Windows Terminal 1.22 or newer
param(
    [Parameter(Position = 0)]
    [ValidateSet('show', 'copy', 'save', 'fav', 'favs', 'daily', 'add', 'explain', 'config', 'help')]
    [string]$Action = 'show',
    [Parameter(Position = 1)][string]$Name,     # config: setting. save: file name
    [Parameter(Position = 2)][string]$Value,    # config: new value
    [ValidateSet('gold', 'emerald', 'rose', 'ocean', 'random', 'auto')]
    [string]$Theme,
    [ArgumentCompleter({
        param($c, $p, $word)
        $alias = Get-Alias arafetch -ErrorAction Ignore
        if ($alias) {
            $json = Join-Path (Split-Path $alias.Definition) 'poems.json'
            (Get-Content $json -Raw -Encoding UTF8 | ConvertFrom-Json).poet | Sort-Object -Unique |
                Where-Object { $_ -like "*$($word.Trim("'"))*" } | ForEach-Object { "'$_'" }
        }
    })]
    [string]$Poet,
    [ValidateSet('العصر الجاهلي', 'صدر الإسلام', 'العصر الأموي', 'العصر العباسي', 'العصر الأندلسي', 'العصر الحديث')]
    [string]$Era,
    [string]$Font,
    [int]$Size,
    [string]$File = "$PSScriptRoot\poems.json"
)

# ---- Saved settings and history ----
$dir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'arafetch'
New-Item -ItemType Directory -Force $dir | Out-Null
function Read-Data($n) {
    $p = Join-Path $dir "$n.json"
    if (Test-Path $p) { try { Get-Content $p -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable } catch {} }
}
function Write-Data($n, $data) {
    ConvertTo-Json -InputObject $data -Depth 4 | Set-Content (Join-Path $dir "$n.json") -Encoding UTF8
}

$config = Read-Data config
if (-not $config) { $config = @{ theme = 'gold'; size = 32; daily = 'off' } }
$last = Read-Data last
$favs = @(Read-Data favorites | Where-Object { $_ })
$themeNames = 'gold', 'emerald', 'rose', 'ocean', 'random', 'auto'

switch ($Action) {
    'explain' {
        if (-not $last) { Write-Warning 'Show a verse first: arafetch'; return }
        $meanings = Get-Content "$PSScriptRoot\meanings.json" -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
        $text = $meanings[@($last.lines)[0]]
        if (-not $text) { Write-Host 'No explanation for this verse yet.'; return }
        # saved as a file too, because terminals may not join Arabic letters
        $out = Join-Path $dir 'explain.txt'
        Set-Content $out ((@($last.lines) + '' + $text) -join [Environment]::NewLine) -Encoding UTF8
        Invoke-Item $out
        return
    }
    'add' {
        $newPoet = "$(Read-Host 'Poet')".Trim()
        $first = "$(Read-Host 'First half')".Trim()
        $second = "$(Read-Host 'Second half')".Trim()
        if (-not ($newPoet -and $first -and $second)) { Write-Warning 'Nothing saved: all three are needed.'; return }
        $mine = @(Read-Data my-poems | Where-Object { $_ })
        Write-Data my-poems @($mine + @{ poet = $newPoet; lines = @($first, $second) })
        Write-Host 'Saved to your verses.'
        return
    }
    'help' {
        Write-Host @'
  arafetch                     show a verse
  arafetch copy                copy the last verse
  arafetch save [file.png]     save the last verse as a picture
  arafetch fav                 keep the last verse
  arafetch favs                show one of your favorites
  arafetch daily               today's verse
  arafetch explain            meaning of the last verse (some verses)
  arafetch -Era <Tab>         choose an era
  arafetch add                add your own verse
  arafetch -Poet <Tab>         choose a poet
  arafetch config theme ocean  gold, emerald, rose, ocean, random, auto
  arafetch config size 40      text size (14 to 96)
  arafetch config daily on     plain "arafetch" shows today's verse
'@
        return
    }
    'config' {
        if (-not $Name) { $config.GetEnumerator() | ForEach-Object { "$($_.Key) = $($_.Value)" }; return }
        $ok = switch ($Name) {
            'theme' { $Value -in $themeNames }
            'size'  { $Value -match '^\d{2}$' -and [int]$Value -ge 14 -and [int]$Value -le 96 }
            'daily' { $Value -in 'on', 'off' }
            default { $false }
        }
        if (-not $ok) { Write-Warning 'Try: arafetch config theme ocean  (see: arafetch help)'; return }
        $config[$Name] = $Value
        Write-Data config $config
        Write-Host "Saved: $Name = $Value"
        return
    }
    { $_ -in 'copy', 'fav' } {
        if (-not $last) { Write-Warning 'Show a verse first: arafetch'; return }
        if ($_ -eq 'copy') {
            Set-Clipboard -Value ((@($last.lines) + "— $($last.poet)") -join [Environment]::NewLine)
            Write-Host 'Copied.'
        } elseif ($favs | Where-Object { ($_.lines -join '|') -eq ($last.lines -join '|') }) {
            Write-Host 'Already in favorites.'
        } else {
            Write-Data favorites @($favs + $last)
            Write-Host 'Added to favorites.'
        }
        return
    }
}

if ($Action -ne 'save' -and -not $env:WT_SESSION) {
    Write-Host 'arafetch needs Windows Terminal 1.22 or newer.'
    return
}

if (-not $Theme) { $Theme = $config.theme }
if ($Theme -eq 'auto') {
    $hour = (Get-Date).Hour
    $Theme = if ($hour -lt 5) { 'ocean' } elseif ($hour -lt 12) { 'gold' } elseif ($hour -lt 17) { 'emerald' } elseif ($hour -lt 20) { 'rose' } else { 'ocean' }
}
if (-not $Size) { $Size = [int]$config.size }

# ---- Choose the verse ----
if ($Action -eq 'save') {
    if (-not $last) { Write-Warning 'Show a verse first: arafetch'; return }
    $poem = $last
} else {
    $pool = @(if ($Action -eq 'favs') { $favs } else {
        Get-Content $File -Raw -Encoding UTF8 | ConvertFrom-Json
        Read-Data my-poems | Where-Object { $_ }
    })
    if ($Poet) { $pool = @($pool | Where-Object { $_.poet -like "*$Poet*" }) }
    if ($Era) {
        $eras = Get-Content "$PSScriptRoot\eras.json" -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
        $pool = @($pool | Where-Object { $eras[$_.poet] -eq $Era })
    }
    if (-not $pool) { Write-Warning 'No verses found.'; return }

    if ($Action -eq 'daily' -or ($Action -eq 'show' -and $config.daily -eq 'on' -and -not $Poet)) {
        $day = [int]([datetime]::Today - [datetime]'2026-01-01').TotalDays
        $poem = $pool[(($day % $pool.Count) + $pool.Count) % $pool.Count]
    } else {
        # skip recently shown verses
        $recent = @(Read-Data recent)
        $fresh = @($pool | Where-Object { ($_.lines -join '|') -notin $recent })
        if (-not $fresh) { $fresh = $pool }
        $poem = $fresh | Get-Random
        Write-Data recent @(@($recent + ($poem.lines -join '|')) | Where-Object { $_ } | Select-Object -Last 100)
    }
    Write-Data last @{ poet = $poem.poet; lines = @($poem.lines) }
}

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
    $fontName = @($Font, 'Amiri', 'Sakkal Majalla', 'Arabic Typesetting', 'Segoe UI') |
        Where-Object { $_ -and $installed -contains $_ } | Select-Object -First 1
    $family = New-Object System.Drawing.FontFamily($fontName)
}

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
$maxWidth = if ($Action -eq 'save') { 4000 } else { $columns * 10 }
# shrink the text until the longest line fits the window
if ($textWidth + 120 -gt $maxWidth -and $Size -gt 14) {
    $scale = [Math]::Max(0.3, ($maxWidth - 120) / $textWidth)
    $Size = [Math]::Max(14, [Math]::Min($Size - 1, [int][Math]::Floor($Size * $scale)))
    $verseFont = New-Object System.Drawing.Font($family, [single]$Size, [System.Drawing.FontStyle]::Regular, $px)
    $poetFont = New-Object System.Drawing.Font($family, [single]($Size * 0.75), [System.Drawing.FontStyle]::Regular, $px)
    $g2 = [System.Drawing.Graphics]::FromImage((New-Object System.Drawing.Bitmap(1, 1)))
    $textWidth = ($poem.lines | ForEach-Object { $g2.MeasureString($_, $verseFont).Width } | Measure-Object -Maximum).Maximum
    $g2.Dispose()
}
$width = [int][Math]::Min($maxWidth, [Math]::Max(460, $textWidth + 120))
$lineHeight = [int]($verseFont.GetHeight() * 1.05)
$margin = 24

# Classical layout: the two halves side by side when the window is wide enough
$gap = 90
$pair = $textWidth * 2 + $gap + 100
$beside = @($poem.lines).Count -eq 2 -and $pair -le $maxWidth
if ($beside) { $width = [int][Math]::Max(460, $pair) }
$rows = if ($beside) { 1 } else { @($poem.lines).Count }

$textTop = $margin + 22
$dividerY = $textTop + $lineHeight * $rows + 16
$poetTop = $dividerY + 14
$height = [int]($poetTop + $poetFont.GetHeight() + $margin)

# ---- Draw in white; colors are added while encoding ----
$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'
$white = [System.Drawing.Brushes]::White
$mid = [int]($width / 2)

function Add-Shape($cx, $cy, $r, $inner, $points) {
    # points = 2 gives a diamond, 8 gives an eight-pointed star
    $list = foreach ($i in 0..($points * 2 - 1)) {
        $radius = if ($i % 2) { $r * $inner } else { $r }
        $angle = [Math]::PI * $i / $points
        [System.Drawing.PointF]::new($cx + $radius * [Math]::Sin($angle), $cy - $radius * [Math]::Cos($angle))
    }
    $g.FillPolygon($white, [System.Drawing.PointF[]]$list)
}
function Add-Line($x1, $y1, $x2, $y2, $alpha, $thick) {
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb($alpha, 255, 255, 255), $thick)
    $g.DrawLine($pen, [single]$x1, [single]$y1, [single]$x2, [single]$y2)
    $pen.Dispose()
}

if ($beside) {
    $half = ($width - $gap) / 2
    # Arabic reads right to left: the first half goes on the right
    $boxes = @(($mid + $gap / 2), 0) | ForEach-Object { , @($_, $half) }
    $boxes[1][0] = $mid - $gap / 2 - $half
    foreach ($i in 0, 1) {
        $box = New-Object System.Drawing.RectangleF($boxes[$i][0], $textTop, $boxes[$i][1], ($lineHeight * 1.3))
        $g.DrawString($poem.lines[$i], $verseFont, $white, $box, $format)
    }
    Add-Shape $mid ($textTop + $lineHeight / 2) 10 0.6 8
} else {
    $y = $textTop
    foreach ($line in $poem.lines) {
        $box = New-Object System.Drawing.RectangleF(0, $y, $width, ($lineHeight * 1.3))
        $g.DrawString($line, $verseFont, $white, $box, $format)
        $y += $lineHeight
    }
}

# Divider: a small star between two fading lines
Add-Shape $mid $dividerY 7 0.6 8
foreach ($side in -1, 1) {
    for ($i = 0; $i -lt 90; $i += 3) {
        Add-Line ($mid + $side * (16 + $i)) $dividerY ($mid + $side * (19 + $i)) $dividerY (230 - $i * 2) 1.5
    }
    Add-Shape ($mid + $side * 114) $dividerY 3 0.4 2
}

# Frame: corner brackets, thin rails and a crowning star
$left = 10; $right = $width - 10; $top = 16; $bottom = $height - 10
foreach ($c in @(@($left, $top, 1, 1), @($right, $top, -1, 1), @($left, $bottom, 1, -1), @($right, $bottom, -1, -1))) {
    $x, $y, $dx, $dy = $c
    Add-Line $x $y ($x + 34 * $dx) $y 255 2
    Add-Line $x $y $x ($y + 24 * $dy) 255 2
    Add-Line ($x + 5 * $dx) ($y + 5 * $dy) ($x + 20 * $dx) ($y + 5 * $dy) 130 1
    Add-Line ($x + 5 * $dx) ($y + 5 * $dy) ($x + 5 * $dx) ($y + 16 * $dy) 130 1
}
Add-Line 52 $top ($mid - 30) $top 90 1
Add-Line ($mid + 30) $top ($width - 52) $top 90 1
Add-Line 52 $bottom ($width - 52) $bottom 90 1
Add-Shape $mid $top 13 0.62 8
Add-Shape ($mid - 22) $top 3 0.4 2
Add-Shape ($mid + 22) $top 3 0.4 2

$box = New-Object System.Drawing.RectangleF(0, $poetTop, $width, ($height - $poetTop))
$caption = $poem.poet
$erasFile = "$PSScriptRoot\eras.json"
if (Test-Path $erasFile) {
    $poetEra = (Get-Content $erasFile -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable)[$poem.poet]
    if ($poetEra) { $caption += "  ·  $poetEra" }
}
$g.DrawString($caption, $poetFont, $white, $box, $format)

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

# ---- Colors and pixels ----
$stops = $themes[$Theme] | ForEach-Object { [System.Drawing.ColorTranslator]::FromHtml($_) }
[int[]]$rgb = @(foreach ($i in 0..8) {
    $a, $b, $t = if ($i -le 4) { $stops[0], $stops[1], ($i / 4) } else { $stops[1], $stops[2], (($i - 4) / 4) }
    $a.R + ($b.R - $a.R) * $t; $a.G + ($b.G - $a.G) * $t; $a.B + ($b.B - $a.B) * $t
}) + 150, 150, 165    # poet name

# The pixel work is C#, compiled once and reused
$code = @'
public static class ArafetchImage {
    static int Color(int x, int y, int w, int h, int poetTop) {
        return (y >= poetTop && x > 20 && x < w - 20 && y < h - 20) ? 9 : x * 9 / w;
    }
    public static string Sixel(byte[] px, int w, int h, int poetTop, int[] rgb) {
        var o = new System.Text.StringBuilder("\u001bP0;1q\"1;1;" + w + ";" + h);
        for (int c = 0; c < 10; c++)
            for (int n = 1; n <= 4; n++) {
                o.Append("#" + (c * 4 + n) + ";2");
                for (int k = 0; k < 3; k++) o.Append(";" + (rgb[c * 3 + k] * n * 100 / 1020));
                }
        for (int top = 0; top < h; top += 6) {
            var band = new System.Collections.Generic.SortedDictionary<int, int[]>();
            for (int bit = 0; bit < 6 && top + bit < h; bit++)
                for (int x = 0; x < w; x++) {
                    int shade = (px[((top + bit) * w + x) * 4 + 3] + 32) >> 6;
                    if (shade == 0) continue;
                    int key = Color(x, top + bit, w, h, poetTop) * 4 + System.Math.Min(4, shade);
                    int[] row;
                    if (!band.TryGetValue(key, out row)) band[key] = row = new int[w];
                    row[x] |= 1 << bit;
                }
            foreach (var item in band) {
                o.Append("#" + item.Key);
                for (int x = 0, run; x < w; x += run) {
                    run = 1;
                    while (x + run < w && item.Value[x + run] == item.Value[x]) run++;
                    o.Append("!" + run).Append((char)(63 + item.Value[x]));
                }
                o.Append('$');
            }
            o.Append('-');
        }
        return o.Append("\u001b\\").ToString();
    }
    // colored picture on a dark background, for "save"
    public static void Paint(byte[] px, int w, int h, int poetTop, int[] rgb) {
        int[] back = { 24, 22, 18 };    // blue, green, red
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                int i = (y * w + x) * 4, a = px[i + 3], c = Color(x, y, w, h, poetTop) * 3;
                for (int k = 0; k < 3; k++) px[i + k] = (byte)((rgb[c + 2 - k] * a + back[k] * (255 - a)) / 255);
                px[i + 3] = 255;
            }
    }
}
'@
if (-not ('ArafetchImage' -as [type])) {
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes("$($PSVersionTable.PSVersion)$code"))).Substring(0, 12)
    $dll = Join-Path $dir "image-$hash.dll"
    try {
        if (-not (Test-Path $dll)) { Add-Type -TypeDefinition $code -OutputAssembly $dll }
        Add-Type -Path $dll
    } catch { Add-Type -TypeDefinition $code }
}

$rect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
$data = $bmp.LockBits($rect, 'ReadWrite', 'Format32bppArgb')
$pixels = New-Object byte[] ($data.Stride * $height)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $pixels, 0, $pixels.Length)

if ($Action -eq 'save') {
    [ArafetchImage]::Paint($pixels, $width, $height, $poetTop, $rgb)
    [System.Runtime.InteropServices.Marshal]::Copy($pixels, 0, $data.Scan0, $pixels.Length)
    $bmp.UnlockBits($data)
    if (-not $Name) { $Name = "verse-$(Get-Date -Format yyyyMMdd-HHmmss).png" }
    if ($Name -notlike '*.png') { $Name += '.png' }
    $path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Name)
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "Saved: $path"
    return
}
$bmp.UnlockBits($data); $bmp.Dispose()

$pad = [Math]::Max(0, [int][Math]::Floor(($columns - $width / 10) / 2))
Write-Host
Write-Host ((' ' * $pad) + [ArafetchImage]::Sixel($pixels, $width, $height, $poetTop, $rgb))
