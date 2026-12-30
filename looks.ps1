# arafetch 2.1 - styles ("looks"), drawing parts and menus

# bg: top to bottom colors. ink: left, middle, right. accent: frame and ornaments.
function Get-Looks {
    $all = [ordered]@{}
    function New-Look($name, $about, $bg, $ink, $accent, $frame, $ornament, $divider, $font, $solid, $themed) {
        $all[$name] = @{ name = $name; about = $about; bg = $bg; ink = $ink; accent = $accent; frame = $frame
            ornament = $ornament; divider = $divider; font = $font; solid = $solid; themed = $themed }
    }
    #        name        description                     background             ink                               accent    frame     ornament    divider font          solid themed
    New-Look classic    'Golden corners (the 2.0 look)'  @('#16181C')           @('#B8862F','#FFE9A8','#B8862F') $null     corners   none        star    amiri         $false $true
    New-Look paper      'Old parchment, brown ink'       @('#E9D5A7','#DCC08A') @('#4A2C12','#3A210C','#4A2C12') '#8A6232' none      aged        line    amiri         $true  $false
    New-Look manuscript 'Cream page, red and gold'       @('#F6ECD2','#F0E2C0') @('#2B1B10','#1C1108','#2B1B10') '#A8322A' double    rosette     dots    scheherazade  $true  $false
    New-Look andalus    'Deep green tiles, gold text'    @('#0E3B32','#082821') @('#E8C66A','#FFF0BE','#E8C66A') '#C9A24A' stars     tiles       star    amiri         $false $false
    New-Look kufic      'Square geometric frame'         @('#1B1B1F')           @('#D9D2C0','#FFFFFF','#D9D2C0') '#3FB6A8' kufic     none        dots    kufi          $false $true
    New-Look night      'Stars and a crescent'           @('#0A1030','#1B2352') @('#BFD4FF','#FFFFFF','#BFD4FF') '#F4E3A1' rounded   sky         dots    amiri         $false $false
    New-Look desert     'Sunset over dunes'              @('#3B1F4A','#D9713C') @('#FFE2B0','#FFF6DF','#FFE2B0') '#FFC66B' none      dunes       line    ruqaa         $false $false
    New-Look marble     'Light stone, black ink'         @('#ECEAE6','#DAD7D2') @('#161616','#2A2A2A','#161616') '#8C7A55' double    veins       line    scheherazade  $true  $false
    New-Look ink        'No frame, one brush stroke'     @('#121212')           @('#EDEDED','#FFFFFF','#EDEDED') '#C8442F' none      none        brush   ruqaa         $false $true
    New-Look mihrab     'Arch over a dark card'          @('#24150F','#140B08') @('#F1D9A0','#FFF3D0','#F1D9A0') '#B9863E' arch      none        star    amiri         $false $false

    # your own looks: a small JSON file, based on any built-in one
    foreach ($item in Get-ChildItem (Join-Path $dir 'looks') -Filter *.json -ErrorAction Ignore) {
        try {
            $own = Get-Content $item.FullName -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
            $new = if ($own.base -and $all.Contains($own.base)) { $all[$own.base].Clone() } else { $all['classic'].Clone() }
            foreach ($k in $own.Keys) { if ($k -ne 'base') { $new[$k] = $own[$k] } }
            foreach ($k in 'bg', 'ink', 'accent') {
                foreach ($c in @($new[$k])) { if ($c -and $c -notmatch '^#[0-9a-fA-F]{6}$') { throw "bad color $c" } }
            }
            $new.name = $item.BaseName; $new.themed = $false
            $all[$item.BaseName] = $new
        } catch { Write-Warning "Skipped style file $($item.Name): $_" }
    }
    $all
}

$fontFiles = [ordered]@{
    amiri        = 'Amiri-Regular.ttf', 'amiri/Amiri-Regular.ttf'
    ruqaa        = 'ArefRuqaa-Regular.ttf', 'arefruqaa/ArefRuqaa-Regular.ttf'
    kufi         = 'ReemKufi.ttf', 'reemkufi/ReemKufi%5Bwght%5D.ttf'
    scheherazade = 'ScheherazadeNew-Regular.ttf', 'scheherazadenew/ScheherazadeNew-Regular.ttf'
}
function Find-FontFile($key) {
    if (-not $fontFiles.Contains($key)) { return }
    foreach ($folder in (Join-Path $dir 'fonts'), $PSScriptRoot) {
        $p = Join-Path $folder $fontFiles[$key][0]
        if (Test-Path $p) { return $p }
    }
}
function Install-Fonts {
    $folder = Join-Path $dir 'fonts'
    New-Item -ItemType Directory -Force $folder | Out-Null
    $base = 'https://raw.githubusercontent.com/google/fonts/main/ofl'
    foreach ($key in $fontFiles.Keys) {
        $file, $remote = $fontFiles[$key]
        try {
            if (-not (Find-FontFile $key)) { Invoke-WebRequest "$base/$remote" -OutFile (Join-Path $folder $file) -ErrorAction Stop }
            Invoke-WebRequest "$base/$(($remote -split '/')[0])/OFL.txt" -OutFile (Join-Path $folder "$key-OFL.txt") -ErrorAction Stop
            Write-Host "Ready: $key"
        } catch { Write-Warning "Could not download $key" }
    }
}

# ---- Which look to use this time ----
function Select-Look($all, $settings, $era, $advance) {
    $ticked = @($settings.looks | Where-Object { $all.Contains($_) })
    if ($settings.rotate -eq 'off' -or -not $ticked) {
        if ($all.Contains([string]$settings.look)) { return $settings.look }
        return 'classic'
    }
    switch ($settings.rotate) {
        'random' { return $ticked | Get-Random }
        'time' { return $ticked[[int][Math]::Floor((Get-Date).Hour * $ticked.Count / 24)] }
        'era' {
            $match = @{ 'العصر الجاهلي' = 'desert'; 'صدر الإسلام' = 'mihrab'; 'العصر الأموي' = 'kufic'; 'العصر العباسي' = 'manuscript'
                'العصر الأندلسي' = 'andalus'; 'العصر المملوكي' = 'marble'; 'العصر الحديث' = 'ink' }
            if ($era -and $match[$era] -in $ticked) { return $match[$era] }
            return $ticked[([string]$era).Length % $ticked.Count]
        }
        default {
            $state = Read-Data rotation
            $at = if ($state) { [int]$state.next } else { 0 }
            if ($advance) { Write-Data rotation @{ next = ($at + 1) % $ticked.Count } }
            return $ticked[$at % $ticked.Count]
        }
    }
}

# ---- Drawing parts (all draw on $g) ----
function C($color, $alpha = 255) {
    [System.Drawing.Color]::FromArgb($alpha, [System.Drawing.ColorTranslator]::FromHtml($color))
}
function Add-Line($x1, $y1, $x2, $y2, $color, $thick = 1, $alpha = 255) {
    $pen = [System.Drawing.Pen]::new((C $color $alpha), [single]$thick)
    $g.DrawLine($pen, [single]$x1, [single]$y1, [single]$x2, [single]$y2)
    $pen.Dispose()
}
function Add-Poly($points, $color, $alpha = 255) {
    # $points is a flat list: x1, y1, x2, y2 ...
    $list = for ($i = 0; $i -lt $points.Count; $i += 2) { [System.Drawing.PointF]::new($points[$i], $points[$i + 1]) }
    $brush = [System.Drawing.SolidBrush]::new((C $color $alpha))
    $g.FillPolygon($brush, [System.Drawing.PointF[]]$list)
    $brush.Dispose()
}
function Add-Dot($cx, $cy, $r, $color, $alpha = 255) {
    $brush = [System.Drawing.SolidBrush]::new((C $color $alpha))
    $g.FillEllipse($brush, [single]($cx - $r), [single]($cy - $r), [single](2 * $r), [single](2 * $r))
    $brush.Dispose()
}
function Add-Star($cx, $cy, $r, $color, $inner = 0.6, $points = 8, $alpha = 255) {
    $flat = foreach ($i in 0..($points * 2 - 1)) {
        $radius = if ($i % 2) { $r * $inner } else { $r }
        $angle = [Math]::PI * $i / $points
        $cx + $radius * [Math]::Sin($angle); $cy - $radius * [Math]::Cos($angle)
    }
    Add-Poly $flat $color $alpha
}

function Add-Background($def, $w, $h) {
    $top = @($def.bg)[0]; $bottom = @($def.bg)[-1]
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.Point]::new(0, 0), [System.Drawing.Point]::new(0, $h), (C $top), (C $bottom))
    $g.FillRectangle($brush, 0, 0, $w, $h)
    $brush.Dispose()
}

# Background decoration. A fixed seed keeps it the same between animation frames.
function Add-Ornament($kind, $def, $w, $h) {
    $rnd = [Random]::new(7)
    $accent = $def.accent ?? $def.ink[0]
    switch ($kind) {
        'aged' {
            foreach ($i in 1..9) {    # stains
                $x = $rnd.Next($w); $y = $rnd.Next($h); $r = $rnd.Next(14, 45)
                foreach ($k in 1..3) { Add-Dot $x $y ($r * $k / 3) '#9A6B2F' 12 }
            }
            foreach ($i in 1..[int]($w * $h / 500)) { Add-Dot $rnd.Next($w) $rnd.Next($h) 1 '#7A5526' 90 }
            foreach ($i in 0..11) {   # darker edges
                $pen = [System.Drawing.Pen]::new((C '#6B431B' (100 - $i * 8)), 2)
                $g.DrawRectangle($pen, $i * 2, $i * 2, $w - 1 - $i * 4, $h - 1 - $i * 4)
                $pen.Dispose()
            }
        }
        'tiles' {
            for ($y = 24; $y -lt $h; $y += 48) {
                for ($x = 24; $x -lt $w; $x += 48) {
                    Add-Star $x $y 16 $accent 0.72 8 24
                    Add-Star ($x + 24) ($y + 24) 6 $accent 0.4 4 30
                }
            }
        }
        'sky' {
            foreach ($i in 1..[int]($w * $h / 2200)) {
                Add-Dot $rnd.Next($w) $rnd.Next($h) (0.6 + $rnd.NextDouble()) '#FFFFFF' $rnd.Next(70, 190)
            }
            Add-Dot 46 44 15 $accent
            Add-Dot 53 39 13 (@($def.bg)[0])
        }
        'dunes' {
            Add-Dot ($w * 0.82) ($h - 34) 22 '#FFC66B' 170
            $shades = '#8A3F2E', '#5C2A26', '#351A1C'
            foreach ($n in 0..2) {
                $base = $h - 30 + $n * 9
                $flat = @(0, $h)
                for ($x = 0; $x -le $w + 20; $x += 20) { $flat += $x, ($base + 8 * [Math]::Sin($x / (60 + 25 * $n) + 2 * $n)) }
                $flat += $w, $h
                Add-Poly $flat $shades[$n] 200
            }
        }
        'veins' {
            foreach ($i in 1..7) {
                $x = $rnd.Next($w); $y = 0; $alpha = $rnd.Next(30, 80)
                while ($y -lt $h) {
                    $nx = $x + $rnd.Next(-26, 34); $ny = $y + $rnd.Next(8, 22)
                    Add-Line $x $y $nx $ny '#6F6A66' 1.2 $alpha
                    $x = $nx; $y = $ny
                }
            }
        }
        'rosette' {    # faint flowers in the corners
            foreach ($x in 34, ($w - 34)) { foreach ($y in 34, ($h - 34)) { Add-Star $x $y 11 $accent 0.55 8 150 } }
        }
    }
}

function Add-Frame($kind, $color, $w, $h, $back) {
    $mid = $w / 2
    $left = 10; $right = $w - 10; $top = 16; $bottom = $h - 10
    switch ($kind) {
        'corners' {
            foreach ($c in @(@($left, $top, 1, 1), @($right, $top, -1, 1), @($left, $bottom, 1, -1), @($right, $bottom, -1, -1))) {
                $x, $y, $dx, $dy = $c
                Add-Line $x $y ($x + 34 * $dx) $y $color 2
                Add-Line $x $y $x ($y + 24 * $dy) $color 2
                Add-Line ($x + 5 * $dx) ($y + 5 * $dy) ($x + 20 * $dx) ($y + 5 * $dy) $color 1 140
                Add-Line ($x + 5 * $dx) ($y + 5 * $dy) ($x + 5 * $dx) ($y + 16 * $dy) $color 1 140
            }
            Add-Line 52 $top ($mid - 30) $top $color 1 110
            Add-Line ($mid + 30) $top ($w - 52) $top $color 1 110
            Add-Line 52 $bottom ($w - 52) $bottom $color 1 110
            Add-Star $mid $top 13 $color 0.62
            Add-Star ($mid - 22) $top 3 $color 0.4 2
            Add-Star ($mid + 22) $top 3 $color 0.4 2
        }
        { $_ -in 'rounded', 'double' } {
            $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
            $radius = if ($kind -eq 'rounded') { 36 } else { 2 }
            $path.AddArc(8, 8, $radius, $radius, 180, 90)
            $path.AddArc($w - 8 - $radius, 8, $radius, $radius, 270, 90)
            $path.AddArc($w - 8 - $radius, $h - 8 - $radius, $radius, $radius, 0, 90)
            $path.AddArc(8, $h - 8 - $radius, $radius, $radius, 90, 90)
            $path.CloseFigure()
            $pen = [System.Drawing.Pen]::new((C $color), 2)
            $g.DrawPath($pen, $path)
            $pen.Dispose(); $path.Dispose()
            if ($kind -eq 'double') {
                $pen = [System.Drawing.Pen]::new((C '#B8902F'), 1)
                $g.DrawRectangle($pen, 13, 13, $w - 26, $h - 26)
                $pen.Dispose()
            }
        }
        'stars' {
            foreach ($y in 12, ($h - 12)) {
                $count = [int](($w - 24) / 26)
                foreach ($i in 0..$count) { Add-Star (12 + $i * ($w - 24) / $count) $y 7 $color 0.65 }
            }
            foreach ($x in 12, ($w - 12)) {
                $count = [Math]::Max(1, [int](($h - 24) / 26))
                foreach ($i in 0..$count) { Add-Star $x (12 + $i * ($h - 24) / $count) 7 $color 0.65 }
            }
        }
        'kufic' {
            foreach ($c in @(@(8, 8, 1, 1), @(($w - 8), 8, -1, 1), @(8, ($h - 8), 1, -1), @(($w - 8), ($h - 8), -1, -1))) {
                $x, $y, $dx, $dy = $c
                # a square spiral, like the strokes of square Kufic
                $steps = @(36, 0), @(0, 0), @(0, 30), @(8, 30), @(8, 8), @(26, 8), @(26, 20), @(17, 20)
                foreach ($i in 0..($steps.Count - 2)) {
                    Add-Line ($x + $steps[$i][0] * $dx) ($y + $steps[$i][1] * $dy) ($x + $steps[$i + 1][0] * $dx) ($y + $steps[$i + 1][1] * $dy) $color 4
                }
            }
            Add-Line 52 8 ($w - 52) 8 $color 4
            Add-Line 52 ($h - 8) ($w - 52) ($h - 8) $color 4
        }
        'arch' {
            foreach ($inset in 8, 15) {
                $pen = [System.Drawing.Pen]::new((C $color), $(if ($inset -eq 8) { 3 } else { 1 }))
                $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
                $spring = 62 + $inset / 2
                $path.AddLine($inset, $h - $inset, $inset, $spring)
                $path.AddBezier($inset, $spring, $inset, 24 + $inset, $mid - 70, 30 + $inset, $mid, $inset)
                $path.AddBezier($mid, $inset, $mid + 70, 30 + $inset, $w - $inset, 24 + $inset, $w - $inset, $spring)
                $path.AddLine($w - $inset, $spring, $w - $inset, $h - $inset)
                $path.CloseFigure()
                $g.DrawPath($pen, $path)
                $pen.Dispose(); $path.Dispose()
            }
        }
    }
}

function Add-Divider($kind, $color, $mid, $y) {
    switch ($kind) {
        'star' {
            Add-Star $mid $y 7 $color
            foreach ($side in -1, 1) {
                for ($i = 0; $i -lt 90; $i += 3) {
                    Add-Line ($mid + $side * (16 + $i)) $y ($mid + $side * (19 + $i)) $y $color 1.5 (230 - $i * 2)
                }
                Add-Star ($mid + $side * 114) $y 3 $color 0.4 2
            }
        }
        'line' { Add-Line ($mid - 100) $y ($mid + 100) $y $color 1 190 }
        'dots' { foreach ($i in -2..2) { Add-Dot ($mid + $i * 18) $y (3.5 - [Math]::Abs($i)) $color } }
        'brush' {
            $flat = @()
            foreach ($i in 0..20) { $flat += ($mid - 110 + $i * 11), ($y - 5 * [Math]::Sin($i / 20 * [Math]::PI) + $i * 0.15) }
            foreach ($i in 20..0) { $flat += ($mid - 110 + $i * 11), ($y + 1.5 * [Math]::Sin($i / 20 * [Math]::PI) + $i * 0.1) }
            Add-Poly $flat $color
        }
    }
}

# ---- Pixels to Sixel: up to 255 colors, C# compiled once and reused ----
function Import-Encoder {
    if ('ArafetchSixel' -as [type]) { return }
    $code = @'
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
public static class ArafetchSixel {
    // px is BGRA. Alpha under 32 stays see-through, the rest is darkened by its alpha.
    public static string Encode(byte[] px, int w, int h) {
        var key = new int[w * h];
        var sums = new Dictionary<int, long[]>();
        for (int i = 0; i < w * h; i++) {
            int a = px[i * 4 + 3];
            if (a < 32) { key[i] = -1; continue; }
            int b = px[i * 4] * a / 255, g = px[i * 4 + 1] * a / 255, r = px[i * 4 + 2] * a / 255;
            int k = (r >> 3) << 10 | (g >> 3) << 5 | (b >> 3);
            key[i] = k;
            long[] s;
            if (!sums.TryGetValue(k, out s)) sums[k] = s = new long[4];
            s[0] += r; s[1] += g; s[2] += b; s[3]++;
        }
        var top = sums.OrderByDescending(p => p.Value[3]).Take(255).ToList();
        var index = new Dictionary<int, int>();
        var colors = top.Select(p => new long[] { p.Value[0] / p.Value[3], p.Value[1] / p.Value[3], p.Value[2] / p.Value[3] }).ToList();
        for (int i = 0; i < top.Count; i++) index[top[i].Key] = i;
        foreach (var p in sums) {
            if (index.ContainsKey(p.Key)) continue;
            long r = p.Value[0] / p.Value[3], g = p.Value[1] / p.Value[3], b = p.Value[2] / p.Value[3], best = long.MaxValue;
            for (int i = 0; i < colors.Count; i++) {
                long d = (r - colors[i][0]) * (r - colors[i][0]) + (g - colors[i][1]) * (g - colors[i][1]) + (b - colors[i][2]) * (b - colors[i][2]);
                if (d < best) { best = d; index[p.Key] = i; }
            }
        }
        var o = new StringBuilder("\u001bP0;1q\"1;1;" + w + ";" + h);
        for (int i = 0; i < colors.Count; i++)
            o.Append("#" + i + ";2;" + colors[i][0] * 100 / 255 + ";" + colors[i][1] * 100 / 255 + ";" + colors[i][2] * 100 / 255);
        for (int y = 0; y < h; y += 6) {
            var band = new SortedDictionary<int, int[]>();
            for (int bit = 0; bit < 6 && y + bit < h; bit++)
                for (int x = 0; x < w; x++) {
                    int k = key[(y + bit) * w + x];
                    if (k < 0) continue;
                    int c = index[k];
                    int[] row;
                    if (!band.TryGetValue(c, out row)) band[c] = row = new int[w];
                    row[x] |= 1 << bit;
                }
            foreach (var item in band) {
                o.Append("#" + item.Key);
                for (int x = 0, run; x < w; x += run) {
                    run = 1;
                    while (x + run < w && item.Value[x + run] == item.Value[x]) run++;
                    if (run > 3) o.Append("!" + run).Append((char)(63 + item.Value[x]));
                    else o.Append((char)(63 + item.Value[x]), run);
                }
                o.Append('$');
            }
            o.Append('-');
        }
        return o.Append("\u001b\\").ToString();
    }

    // one animation frame, t goes from 0 to 1
    public static byte[] Frame(byte[] px, int w, int h, string kind, double t) {
        var part = (byte[])px.Clone();
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                int i = (y * w + x) * 4;
                if (kind == "wipe" && x < w * (1 - t)) part[i + 3] = 0;
                else if (kind == "unroll" && Math.Abs(x - w / 2) > w * t / 2) part[i + 3] = 0;
                else if (kind == "fade") for (int k = 0; k < 3; k++) part[i + k] = (byte)(part[i + k] * t);
                else if (kind == "shimmer") {
                    double d = Math.Abs(x + y - t * (w + h));
                    if (d < 40) for (int k = 0; k < 3; k++) part[i + k] = (byte)(part[i + k] + (255 - part[i + k]) * (1 - d / 40) * 0.6);
                }
            }
        return part;
    }
}
'@
    $sha = [Security.Cryptography.SHA256]::Create()
    $hash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("$($PSVersionTable.PSVersion)$code"))).Replace('-', '').Substring(0, 12)
    $sha.Dispose()
    $dll = Join-Path $dir "image-$hash.dll"
    try {
        if (-not (Test-Path $dll)) { Add-Type -TypeDefinition $code -OutputAssembly $dll }
        Add-Type -Path $dll
    } catch { Add-Type -TypeDefinition $code }
}

# ---- Menus ----
function Show-Preview($name) {
    Clear-Host
    if ($name) { & "$PSScriptRoot\arafetch.ps1" -Look $name -Preview } else { & "$PSScriptRoot\arafetch.ps1" -Preview }
    Write-Host "`nPress any key to go back"
    [void][Console]::ReadKey($true)
}

function Show-LookMenu($settings) {
    $all = Get-Looks
    $names = @($all.Keys)
    $ticked = [System.Collections.Generic.List[string]]@($settings.looks | Where-Object { $_ -in $names })
    $at = [Math]::Max(0, [Array]::IndexOf([string[]]$names, [string]$settings.look))
    $modes = 'off', 'order', 'random', 'time', 'era'
    $before = $settings.rotate
    while ($true) {
        Clear-Host
        Write-Host "STYLES   Space: tick   Enter: save   P: preview`n         U: use only this   M: change mode   A: all   N: none   Esc: cancel`n"
        foreach ($i in 0..($names.Count - 1)) {
            $mark = if ($i -eq $at) { '>' } else { ' ' }
            $box = if ($names[$i] -in $ticked) { '[x]' } else { '[ ]' }
            Write-Host " $mark $box $($names[$i].PadRight(12)) $($all[$names[$i]].about)"
        }
        Write-Host "`n Cycle mode: $($settings.rotate)   (off = always use one style)"
        switch ([Console]::ReadKey($true).Key.ToString()) {
            'UpArrow' { $at = ($at + $names.Count - 1) % $names.Count }
            'DownArrow' { $at = ($at + 1) % $names.Count }
            'Spacebar' { if (-not $ticked.Remove($names[$at])) { $ticked.Add($names[$at]) } }
            'A' { $ticked = [System.Collections.Generic.List[string]]$names }
            'N' { $ticked.Clear() }
            'M' { $settings.rotate = $modes[([Array]::IndexOf($modes, [string]$settings.rotate) + 1) % $modes.Count] }
            'P' { Show-Preview $names[$at] }
            'U' { $settings.look = $names[$at]; $settings.rotate = 'off'; Write-Data config $settings; return }
            'Escape' { $settings.rotate = $before; return }
            'Enter' {
                $settings.looks = @($names | Where-Object { $_ -in $ticked })
                if ($settings.rotate -eq 'off') {
                    if ($ticked.Count -gt 1) { $settings.rotate = 'order' }
                    else { $settings.look = if ($ticked.Count) { $ticked[0] } else { $names[$at] } }
                }
                Write-Data config $settings
                return
            }
        }
    }
}

function Show-Settings($settings, $options, $defaults) {
    $names = @('styles') + @($options.Keys)
    $at = 0
    while ($true) {
        Clear-Host
        Write-Host "SETTINGS   Up/Down: choose   Left/Right: change   P: preview   R: reset   Esc: done`n"
        foreach ($i in 0..($names.Count - 1)) {
            $mark = if ($i -eq $at) { '>' } else { ' ' }
            $n = $names[$i]
            $shown = if ($n -eq 'styles') { "press Enter to tick favorites ($(@($settings.looks).Count) ticked)" } else { $settings[$n] }
            Write-Host " $mark $($n.PadRight(11)) $shown"
        }
        $press = [Console]::ReadKey($true).Key.ToString()
        if ($press -in 'Escape', 'Q' -or ($press -eq 'Enter' -and $at -ne 0)) { break }
        $n = $names[$at]
        $step = 0
        switch ($press) {
            'UpArrow' { $at = ($at + $names.Count - 1) % $names.Count }
            'DownArrow' { $at = ($at + 1) % $names.Count }
            'RightArrow' { $step = 1 }
            'LeftArrow' { $step = -1 }
            'Enter' { Show-LookMenu $settings }
            'P' { Show-Preview $(if ($n -eq 'look') { $settings.look }) }
            'R' { foreach ($k in $defaults.Keys) { $settings[$k] = $defaults[$k] } }
        }
        if ($step -and $n -ne 'styles') {
            $list = @($options[$n])
            $i = [Array]::IndexOf([string[]]$list, [string]$settings[$n])
            if ($i -lt 0 -and $step -lt 0) { $i = 0 }
            $settings[$n] = $list[($i + $step + $list.Count) % $list.Count]
            # picking a style here means "use this one"
            if ($n -eq 'look') { $settings.rotate = 'off' }
        }
        Write-Data config $settings
    }
    Clear-Host
    Write-Host 'Saved. Type arafetch to see it.'
}
