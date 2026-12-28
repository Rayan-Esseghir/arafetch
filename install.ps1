# Adds the "arafetch" command to your PowerShell profile
#   .\install.ps1               command only
#   .\install.ps1 -Startup      also show a poem when pwsh opens
#   .\install.ps1 -Uninstall    remove from the profile
param([switch]$Startup, [switch]$Uninstall)

$font = "$PSScriptRoot\Amiri-Regular.ttf"
if (-not $Uninstall -and -not (Test-Path $font)) {
    try {
        Invoke-WebRequest 'https://raw.githubusercontent.com/google/fonts/main/ofl/amiri/Amiri-Regular.ttf' -OutFile $font
    } catch { Write-Warning 'Could not download Amiri, a system font will be used.' }
}

if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Force $PROFILE | Out-Null }

# Remove any earlier arafetch lines (including the old auto-start)
$lines = @(Get-Content $PROFILE -Encoding UTF8 |
    Where-Object { $_ -notmatch '^\s*(# arafetch|function arafetch\b.*|arafetch)\s*$' })

if (-not $Uninstall) {
    $script = "$PSScriptRoot\arafetch.ps1".Replace("'", "''")
    $lines += '# arafetch', "function arafetch { & '$script' @args }"
    if ($Startup) { $lines += 'arafetch' }
}
Set-Content $PROFILE $lines -Encoding UTF8

Write-Host 'Done. Run this to apply it here:  . $PROFILE' -ForegroundColor Green
