#requires -Version 7.0
# arafetch 2.1.0 - random Arabic poetry, drawn as a Sixel image
# Needs Windows Terminal 1.22 or newer
param(
    [Parameter(Position = 0)]
    [ValidateSet('show', 'copy', 'save', 'fav', 'favs', 'daily', 'add', 'explain', 'config', 'help', 'mine', 'remove', 'settings', 'styles', 'fonts',
        'classic', 'paper', 'manuscript', 'andalus', 'kufic', 'night', 'desert', 'marble', 'ink', 'mihrab',
        'gold', 'emerald', 'rose', 'ocean', 'jahili', 'islamic', 'umayyad', 'abbasid', 'andalusi', 'mamluk', 'modern')]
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
    [ValidateSet('jahili', 'islamic', 'umayyad', 'abbasid', 'andalusi', 'mamluk', 'modern',
        'العصر الجاهلي', 'صدر الإسلام', 'العصر الأموي', 'العصر العباسي', 'العصر الأندلسي', 'العصر المملوكي', 'العصر الحديث')]
    [string]$Era,
    [string]$Font,
    [int]$Size,
    [string]$File = "$PSScriptRoot\poems.json",
    [string]$Collection,
    [string]$Color,
    [ValidateSet('auto', 'on', 'off', 'corners', 'rounded', 'double', 'stars', 'kufic', 'arch')][string]$Frame,
    [string]$Look,
    [ValidateSet('auto', 'solid', 'transparent')][string]$Background,
    [switch]$Preview,
    [ValidateSet('center', 'left', 'right')][string]$Align,
    [ValidateRange(0, 5)][int]$Padding,
    [ValidateRange(40, 400)][int]$CardColumns,
    [int]$Seed,
    [switch]$Bold,
    [switch]$NoPoet,
    [switch]$Animate,
    [switch]$Translate,
    [switch]$Text
)

# English era names are short forms of the Arabic ones
$eraNames = @{
    jahili = 'العصر الجاهلي'; islamic = 'صدر الإسلام'; umayyad = 'العصر الأموي'; abbasid = 'العصر العباسي'
    andalusi = 'العصر الأندلسي'; mamluk = 'العصر المملوكي'; modern = 'العصر الحديث'
}
# shortcuts: "arafetch ocean" or "arafetch abbasid"
if ($Action -in 'gold', 'emerald', 'rose', 'ocean') { $Theme = $Action; $PSBoundParameters['Theme'] = $Action; $Action = 'show' }
elseif ($Action -in 'classic', 'paper', 'manuscript', 'andalus', 'kufic', 'night', 'desert', 'marble', 'ink', 'mihrab') { $Look = $Action; $Action = 'show' }
elseif ($eraNames.ContainsKey($Action)) { $Era = $Action; $Action = 'show' }
if ($Era -and $eraNames.ContainsKey($Era)) { $Era = $eraNames[$Era] }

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
if (-not $config) { $config = @{} }
$defaults = @{ theme = 'gold'; size = 32; daily = 'off'; color = 'none'; frame = 'auto'; poet = 'on'
    bold = 'off'; align = 'center'; padding = 1; width = 0; animate = 'off'; translate = 'off'
    look = 'classic'; looks = @(); rotate = 'off'; background = 'auto'; ornament = 'on'; divider = 'auto'; font = 'auto' }
foreach ($key in $defaults.Keys) { if ($null -eq $config[$key]) { $config[$key] = $defaults[$key] } }
# values saved by 2.0
if ($config.frame -eq 'on') { $config.frame = 'auto' }
if ($config.animate -eq 'on') { $config.animate = 'wipe' }
$hex = '^#[0-9a-fA-F]{6}$'
$collections = Join-Path $dir 'collections'
New-Item -ItemType Directory -Force $collections | Out-Null
$last = Read-Data last
$favs = @(Read-Data favorites | Where-Object { $_ })
$themeNames = 'gold', 'emerald', 'rose', 'ocean', 'random', 'auto'
. "$PSScriptRoot\looks.ps1"
$allLooks = Get-Looks
$options = [ordered]@{
    look = @($allLooks.Keys); rotate = 'off', 'order', 'random', 'time', 'era'
    background = 'auto', 'solid', 'transparent'; frame = 'auto', 'off', 'corners', 'rounded', 'double', 'stars', 'kufic', 'arch'
    ornament = 'on', 'off'; divider = 'auto', 'star', 'line', 'dots', 'brush', 'off'
    font = 'auto', 'amiri', 'ruqaa', 'kufi', 'scheherazade'; theme = $themeNames
    color = 'none', '#88ccff', '#a3e635', '#f9a8d4', '#ffffff'; size = 24, 28, 32, 40, 48, 56
    align = 'center', 'left', 'right'; padding = 0, 1, 2, 3; width = 0, 60, 80, 100, 120
    bold = 'off', 'on'; poet = 'on', 'off'; animate = 'off', 'wipe', 'unroll', 'fade', 'shimmer'
    translate = 'off', 'on'; daily = 'off', 'on'
}

switch ($Action) {
    'settings' { Show-Settings $config $options $defaults; return }
    'styles' {
        if ($Name -eq 'new') {
            if ($Value -notmatch '^[\w-]+$' -or $allLooks.Contains($Value)) { Write-Warning 'Try: arafetch styles new mystyle (a new name)'; return }
            $folder = Join-Path $dir 'looks'
            New-Item -ItemType Directory -Force $folder | Out-Null
            $path = Join-Path $folder "$Value.json"
            [ordered]@{ base = 'classic'; about = 'My style'; bg = @('#1d2b3a', '#101820'); ink = @('#ffd27f', '#fff1cc', '#ffd27f')
                accent = '#7fd1c7'; frame = 'double'; ornament = 'tiles'; divider = 'dots'; font = 'amiri' } |
                ConvertTo-Json | Set-Content $path -Encoding UTF8
            Write-Host "Created: $path`nEdit it, then: arafetch -Look $Value"
            return
        }
        Show-LookMenu $config
        Clear-Host
        Write-Host "Cycle mode: $($config.rotate)"
        return
    }
    'fonts' { Install-Fonts; return }
    'mine' {
        $i = 0
        Read-Data my-poems | Where-Object { $_ } | ForEach-Object { $i++; "$i. $($_.poet): $($_.lines -join ' / ')" }
        if (-not $i) { Write-Host 'No verses of your own yet: arafetch add' }
        return
    }
    'remove' {
        $mine = @(Read-Data my-poems | Where-Object { $_ })
        $n = 0
        if (-not [int]::TryParse($Name, [ref]$n) -or $n -lt 1 -or $n -gt $mine.Count) { Write-Warning 'Use a number from: arafetch mine'; return }
        Write-Data my-poems @($mine | Where-Object { $_ -ne $mine[$n - 1] })
        Write-Host "Removed verse $n."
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
  arafetch settings           change everything with the arrow keys (P previews)
  arafetch styles             tick favorite styles and choose how they cycle
  arafetch paper              one style: classic, paper, manuscript, andalus,
                              kufic, night, desert, marble, ink, mihrab
  arafetch -Look name         a style, including your own
  arafetch styles new name    make your own style file
  arafetch fonts              download the extra Arabic fonts
  arafetch config rotate random   off, order, random, time, era
  arafetch -Background solid  auto, solid, transparent
  arafetch ocean              a theme: gold, emerald, rose, ocean
  arafetch abbasid            an era
  af                          short for arafetch
  arafetch copy                copy the last verse
  arafetch save [file.png]     save the last verse as a picture
  arafetch fav                 keep the last verse
  arafetch favs                show one of your favorites
  arafetch daily               today's verse
  arafetch explain            meaning of the last verse (some verses)
  arafetch -Era abbasid       jahili, islamic, umayyad, abbasid,
                              andalusi, mamluk, modern
  arafetch add                add your own verse
  arafetch mine               list your verses
  arafetch remove 2           delete one of them
  arafetch -Collection name   verses from your collections folder
  arafetch -Translate         English under the verse (some verses)
  arafetch -Text              plain text, for copying or piping
  arafetch -Animate           animate the card
  one run only: -Color '#88ccff' -Frame double -Bold -NoPoet -Align left
                -Padding 0 -CardColumns 80 -Seed 7
  animate: off, wipe, unroll, fade, shimmer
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
            'size'  { $Value -match '^\d{2}$' -and [int]$Value -ge 14 -and [int]$Value -le 96 }
            'color' { $Value -eq 'none' -or $Value -match $hex }
            'padding' { $Value -match '^[0-5]$' }
            'width' { $Value -match '^\d{1,3}$' -and ([int]$Value -eq 0 -or [int]$Value -ge 40) }
            default { $options.Contains($Name) -and $Value -in $options[$Name] }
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

if (-not $PSBoundParameters.ContainsKey('Color')) { $Color = $config.color }
if ($Color -and $Color -ne 'none' -and $Color -notmatch $hex) { Write-Warning 'Color must look like #88ccff'; return }
if ($PSBoundParameters.ContainsKey('Theme') -and -not $PSBoundParameters.ContainsKey('Color')) { $Color = 'none' }
if (-not $Frame) { $Frame = if ($config.frame -eq 'on') { 'auto' } else { $config.frame } }
elseif ($Frame -eq 'on') { $Frame = 'corners' }
if (-not $Align) { $Align = $config.align }
if (-not $PSBoundParameters.ContainsKey('Padding')) { $Padding = [int]$config.padding }
$cardLimit = if ($CardColumns) { $CardColumns } else { [int]$config.width }
$useBold = $Bold -or $config.bold -eq 'on'
$showPoet = -not $NoPoet -and $config.poet -eq 'on'
$motion = if ($config.animate -eq 'on') { 'wipe' } else { $config.animate }
if ($Animate -and $motion -eq 'off') { $motion = 'wipe' }
if ($Preview) { $motion = 'off' }
$useTranslation = $Translate -or $config.translate -eq 'on'
function Find-Note($fileName, $verse) {
    $p = "$PSScriptRoot\$fileName"
    if (Test-Path $p) { (Get-Content $p -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable)[@($verse.lines)[0]] }
}

if ($Action -notin 'save', 'explain' -and -not $Text -and -not $env:WT_SESSION) {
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
if ($Action -in 'save', 'explain') {
    if (-not $last) { Write-Warning 'Show a verse first: arafetch'; return }
    $poem = $last
} else {
    $pool = @(if ($Action -eq 'favs') { $favs } else {
        if ($Collection) {
            $path = Join-Path $collections "$Collection.json"
            if (Test-Path $path) { Get-Content $path -Raw -Encoding UTF8 | ConvertFrom-Json }
        } else {
            Get-Content $File -Raw -Encoding UTF8 | ConvertFrom-Json
            Read-Data my-poems | Where-Object { $_ }
            Get-ChildItem $collections -Filter *.json | ForEach-Object { Get-Content $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json }
        }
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
        $poem = if ($PSBoundParameters.ContainsKey('Seed')) { $pool | Get-Random -SetSeed $Seed } else { $fresh | Get-Random }
        if (-not $Preview) { Write-Data recent @(@($recent + ($poem.lines -join '|')) | Where-Object { $_ } | Select-Object -Last 100) }
    }
}

$note = $null
$noteRtl = $true
if ($Action -eq 'explain') {
    $note = Find-Note 'meanings.json' $poem
    if (-not $note) { Write-Host 'No explanation for this verse yet.'; return }
    if (-not $env:WT_SESSION) { @($poem.lines) + $note; return }
} elseif ($useTranslation) {
    $note = Find-Note 'translations.json' $poem
    $noteRtl = $false
}
if ($Text) {
    @($poem.lines)
    if ($showPoet) { "— $($poem.poet)" }
    if ($note) { $note }
    return
}

Add-Type -AssemblyName System.Drawing

$erasFile = "$PSScriptRoot\eras.json"
$poetEra = if (Test-Path $erasFile) { (Get-Content $erasFile -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable)[$poem.poet] }

# ---- Style: -Look, else the one saved with the last verse, else your cycle ----
$chosen = $Look
if (-not $chosen -and $Action -in 'save', 'explain') { $chosen = $last.look }
if (-not $chosen -or -not $allLooks.Contains($chosen)) {
    if ($Look) { Write-Warning "No style called $Look. See: arafetch styles"; return }
    $chosen = Select-Look $allLooks $config $poetEra (-not $Preview)
}
$def = $allLooks[$chosen]
if ($Action -notin 'save', 'explain' -and -not $Preview) {
    Write-Data last @{ poet = $poem.poet; lines = @($poem.lines); look = $chosen }
}

# themes recolor the plain styles only, unless asked for on this run
$askedTheme = $PSBoundParameters.ContainsKey('Theme')
if ($Theme -eq 'random') { $Theme = 'gold', 'emerald', 'rose', 'ocean' | Get-Random }
$themes = @{
    gold    = '#B8862F', '#FFE9A8', '#B8862F'
    emerald = '#1F9D73', '#C8FFE4', '#1F9D73'
    rose    = '#C2557A', '#FFD9E2', '#C2557A'
    ocean   = '#3A7BD5', '#C4F1FF', '#3A7BD5'
}
$inks = if ($Color -and $Color -ne 'none') { $Color, $Color, $Color }
    elseif ($def.themed -or $askedTheme) { $themes[$Theme] } else { @($def.ink) }
$accent = if ($def.accent -and -not $askedTheme -and $Color -in $null, '', 'none') { $def.accent } else { $inks[0] }

if (-not $Background) { $Background = $config.background }
# dark ink needs its light page
$isSolid = $def.solid -or $Background -eq 'solid' -or ($Background -eq 'auto' -and $chosen -notin 'classic', 'ink')
if ($Background -eq 'transparent' -and -not $def.solid) { $isSolid = $false }
$frameKind = if ($Frame -eq 'auto') { $def.frame } else { $Frame }
$ornamentKind = if ($config.ornament -eq 'off') { 'none' } else { $def.ornament }
$dividerKind = if ($config.divider -eq 'auto') { $def.divider } else { $config.divider }
$fontKey = if ($config.font -eq 'auto') { $def.font } else { $config.font }
if ($Font -and $fontFiles.Contains($Font)) { $fontKey = $Font; $Font = '' }

# -Font, else the style's font, else Amiri, else an installed Arabic font
$family = $null
$fontPath = Find-FontFile $fontKey
if (-not $fontPath) { $fontPath = Find-FontFile 'amiri' }
if (-not $Font -and $fontPath) {
    $private = New-Object System.Drawing.Text.PrivateFontCollection
    $private.AddFontFile($fontPath)
    $family = $private.Families[0]
}
if (-not $family) {
    $installed = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
    $fontName = @($Font, 'Amiri', 'Sakkal Majalla', 'Arabic Typesetting', 'Segoe UI') |
        Where-Object { $_ -and $installed -contains $_ } | Select-Object -First 1
    $family = if ($fontName) { New-Object System.Drawing.FontFamily($fontName) } else { [System.Drawing.FontFamily]::GenericSerif }
}

# ---- Layout ----
$px = [System.Drawing.GraphicsUnit]::Pixel
$style = if ($useBold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
$verseFont = New-Object System.Drawing.Font($family, [single]$Size, $style, $px)
$poetFont = New-Object System.Drawing.Font($family, [single]($Size * 0.75), $style, $px)
$format = New-Object System.Drawing.StringFormat
$format.FormatFlags = 'DirectionRightToLeft, NoWrap'
$format.Alignment = 'Center'

$probe = New-Object System.Drawing.Bitmap(1, 1)
$g = [System.Drawing.Graphics]::FromImage($probe)
$textWidth = ($poem.lines | ForEach-Object { $g.MeasureString($_, $verseFont).Width } |
    Measure-Object -Maximum).Maximum
$g.Dispose(); $probe.Dispose()

$columns = $Host.UI.RawUI.WindowSize.Width
if ($columns -le 0) { $columns = 120 }
$limit = if ($cardLimit) { [Math]::Min($columns, $cardLimit) } else { $columns }
$maxWidth = if ($Action -eq 'save') { 4000 } else { $limit * 10 }
# shrink the text until the longest line fits the window
if ($textWidth + 120 -gt $maxWidth -and $Size -gt 14) {
    $scale = [Math]::Max(0.3, ($maxWidth - 120) / $textWidth)
    $Size = [Math]::Max(14, [Math]::Min($Size - 1, [int][Math]::Floor($Size * $scale)))
    $verseFont = New-Object System.Drawing.Font($family, [single]$Size, $style, $px)
    $poetFont = New-Object System.Drawing.Font($family, [single]($Size * 0.75), $style, $px)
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
# thick frames need more room at the sides
if ($frameKind -in 'stars', 'arch', 'kufic') { $width = [int][Math]::Min([Math]::Max($maxWidth, $width), $width + 48) }
$rows = if ($beside) { 1 } else { @($poem.lines).Count }

$textTop = $margin + $(if ($frameKind -eq 'arch') { 52 } else { 22 })
$dividerY = $textTop + $lineHeight * $rows + 16
$poetTop = $dividerY + 14
$height = [int]($poetTop + $(if ($showPoet) { $poetFont.GetHeight() } else { 0 }) + $margin + $(if ($ornamentKind -eq 'dunes') { 26 } else { 0 }))
$noteTop = $height - $margin + 8
if ($note) {
    $noteFormat = New-Object System.Drawing.StringFormat
    $noteFormat.Alignment = 'Center'
    if ($noteRtl) { $noteFormat.FormatFlags = 'DirectionRightToLeft' }
    $g3 = [System.Drawing.Graphics]::FromImage((New-Object System.Drawing.Bitmap(1, 1)))
    $noteHeight = [int][Math]::Ceiling($g3.MeasureString($note, $poetFont, ($width - 80), $noteFormat).Height)
    $g3.Dispose()
    $height = $noteTop + $noteHeight + $margin
}

# ---- Draw: background, frame, then the words ----
Import-Encoder
$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'
$mid = [int]($width / 2)

if ($isSolid) {
    Add-Background $def $width $height
    Add-Ornament $ornamentKind $def $width $height
}
Add-Frame $frameKind $accent $width $height

$ink = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
    [System.Drawing.Point]::new(0, 0), [System.Drawing.Point]::new($width, 0), (C $inks[0]), (C $inks[2]))
$blend = [System.Drawing.Drawing2D.ColorBlend]::new(3)
$blend.Colors = [System.Drawing.Color[]]@((C $inks[0]), (C $inks[1]), (C $inks[2]))
$blend.Positions = [single[]]@(0, 0.5, 1)
$ink.InterpolationColors = $blend

if ($beside) {
    $half = ($width - $gap) / 2
    # Arabic reads right to left: the first half goes on the right
    foreach ($i in 0, 1) {
        $x = if ($i -eq 0) { $mid + $gap / 2 } else { $mid - $gap / 2 - $half }
        $box = New-Object System.Drawing.RectangleF($x, $textTop, $half, ($lineHeight * 1.3))
        $g.DrawString($poem.lines[$i], $verseFont, $ink, $box, $format)
    }
    Add-Star $mid ($textTop + $lineHeight / 2) 10 $accent
} else {
    $y = $textTop
    foreach ($line in $poem.lines) {
        $box = New-Object System.Drawing.RectangleF(0, $y, $width, ($lineHeight * 1.3))
        $g.DrawString($line, $verseFont, $ink, $box, $format)
        $y += $lineHeight
    }
}
Add-Divider $dividerKind $accent $mid $dividerY

$quiet = [System.Drawing.SolidBrush]::new((C $inks[0] $(if ($isSolid) { 235 } else { 180 })))
$caption = $poem.poet
if ($poetEra) { $caption += "  ·  $poetEra" }
$box = New-Object System.Drawing.RectangleF(0, $poetTop, $width, ($height - $poetTop))
if ($showPoet) { $g.DrawString($caption, $poetFont, $quiet, $box, $format) }
if ($note) {
    $noteBox = New-Object System.Drawing.RectangleF(40, $noteTop, ($width - 80), ($noteHeight + 8))
    $g.DrawString($note, $poetFont, $quiet, $noteBox, $noteFormat)
}
$g.Dispose()

if ($Action -eq 'save') {
    if (-not $Name) { $Name = "verse-$(Get-Date -Format yyyyMMdd-HHmmss).png" }
    if ($Name -notlike '*.png') { $Name += '.png' }
    $path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Name)
    # a see-through card gets a dark page in the file, unless you asked for transparent
    if (-not $isSolid -and $PSBoundParameters['Background'] -ne 'transparent') {
        $page = New-Object System.Drawing.Bitmap($width, $height)
        $g = [System.Drawing.Graphics]::FromImage($page)
        $g.Clear((C '#16181C'))
        $g.DrawImage($bmp, 0, 0, $width, $height)
        $g.Dispose(); $bmp.Dispose(); $bmp = $page
    }
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "Saved: $path"
    return
}

$rect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
$data = $bmp.LockBits($rect, 'ReadOnly', 'Format32bppArgb')
$pixels = New-Object byte[] ($data.Stride * $height)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $pixels, 0, $pixels.Length)
$bmp.UnlockBits($data); $bmp.Dispose()

$free = [Math]::Max(0, [int][Math]::Floor($columns - $width / 10))
$pad = switch ($Align) { 'left' { 0 } 'right' { $free } default { [int][Math]::Floor($free / 2) } }
for ($i = 0; $i -lt $Padding; $i++) { Write-Host }
$card = [ArafetchSixel]::new($pixels, $width, $height)
$image = $card.Encode()
# Windows Terminal counts a Sixel row of text as 20 pixels
$cellRows = [int][Math]::Ceiling($height / 20)
if ($motion -ne 'off' -and $cellRows -lt $Host.UI.RawUI.WindowSize.Height - 1) {
    $e = [char]27
    Write-Host ("`n" * $cellRows) -NoNewline   # make room, so nothing scrolls mid-way
    Write-Host "$e[$($cellRows)A$($e)7" -NoNewline
    $indent = ' ' * $pad
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $steps = 10
    foreach ($step in 1..$steps) {
        $now = $step / $steps; $before = ($step - 1) / $steps
        # wipe and unroll send only the new strip, which is much less to draw
        $parts = switch ($motion) {
            'wipe' { $card.Encode([int]($width * (1 - $now)), [int]($width * (1 - $before))) }
            'unroll' {
                $half = $width / 2
                $card.Encode([int]($half * (1 - $now)), [int]($half * (1 - $before)))
                $card.Encode([int]($half * (1 + $before)), [int]($half * (1 + $now)))
            }
            default {
                $changed = [ArafetchSixel]::Frame($pixels, $width, $height, $motion, $now)
                [ArafetchSixel]::new($changed, $width, $height).Encode()
            }
        }
        foreach ($part in $parts) { Write-Host "$($e)8$indent$part" -NoNewline }
        # keep a steady pace: wait only for what is left of this frame's time
        $wait = $step * 30 - $clock.ElapsedMilliseconds
        if ($wait -gt 0) { Start-Sleep -Milliseconds $wait }
    }
    Write-Host "$($e)8" -NoNewline
}
Write-Host ((' ' * $pad) + $image)
for ($i = 1; $i -lt $Padding; $i++) { Write-Host }
