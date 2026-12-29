#requires -Version 7.0
# Adds the "arafetch" command to your PowerShell profile
#   .\install.ps1               install (asks about startup)
#   .\install.ps1 -NoStartup    command only
#   .\install.ps1 -Startup      also show a poem when pwsh opens
#   .\install.ps1 -Uninstall    remove from the profile
param([switch]$Startup, [switch]$NoStartup, [switch]$Uninstall)

$font = "$PSScriptRoot\Amiri-Regular.ttf"
if (-not $Uninstall -and -not (Test-Path $font)) {
    try {
        Invoke-WebRequest 'https://raw.githubusercontent.com/google/fonts/main/ofl/amiri/Amiri-Regular.ttf' -OutFile $font
    } catch { Write-Warning 'Could not download Amiri, a system font will be used.' }
}

if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Force $PROFILE | Out-Null }

# Remove any earlier arafetch lines (version 1 and 2)
$lines = @(Get-Content $PROFILE -Encoding UTF8 |
    Where-Object { $_ -notmatch '(# arafetch\s*$)|^\s*(function arafetch\b.*|arafetch)\s*$' })

if (-not $Uninstall) {
    if (-not $Startup -and -not $NoStartup) {
        $Startup = (Read-Host 'Show a poem when the terminal opens? (y/N)') -match '^\s*y'
    }
    $script = "$PSScriptRoot\arafetch.ps1"
    $quoted = $script.Replace("'", "''")
    $lines += "Set-Alias arafetch '$quoted' # arafetch"
    # "af" is the short name, unless something else already uses it
    $taken = Get-Command af -ErrorAction Ignore
    $shortName = -not $taken -or $taken.Definition -like '*arafetch.ps1'
    if ($shortName) { $lines += "Set-Alias af '$quoted' # arafetch" }
    if ($Startup) { $lines += 'arafetch # arafetch' }
}
Set-Content $PROFILE $lines -Encoding UTF8

# apply to this window too
Remove-Item Function:\arafetch, Alias:\arafetch -ErrorAction Ignore
if ($Uninstall -and (Get-Alias af -ErrorAction Ignore).Definition -like '*arafetch.ps1') { Remove-Item Alias:\af }
if ($Uninstall) {
    Write-Host 'Removed.' -ForegroundColor Green
} else {
    Set-Alias arafetch $script -Scope Global
    if ($shortName) { Set-Alias af $script -Scope Global }
    Write-Host 'Done. Type: arafetch   (or: arafetch help)' -ForegroundColor Green
}
