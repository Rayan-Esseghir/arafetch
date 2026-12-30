# Builds the PowerShell Gallery package in .\dist\arafetch
#   .\build-module.ps1
#   Publish-Module -Path .\dist\arafetch -NuGetApiKey <your key>
$out = "$PSScriptRoot\dist\arafetch"
New-Item -ItemType Directory -Force $out | Out-Null
foreach ($f in 'arafetch.ps1', 'looks.ps1', 'poems.json', 'eras.json', 'meanings.json', 'translations.json', 'LICENSE') {
    Copy-Item "$PSScriptRoot\$f" $out -Force -ErrorAction Stop
}
# Amiri ships only together with its license (OFL)
if (Test-Path "$PSScriptRoot\Amiri-Regular.ttf") {
    Invoke-WebRequest 'https://raw.githubusercontent.com/google/fonts/main/ofl/amiri/OFL.txt' -OutFile "$out\Amiri-OFL.txt" -ErrorAction Stop
    Copy-Item "$PSScriptRoot\Amiri-Regular.ttf" $out -Force
}
Set-Content "$out\arafetch.psm1" @'
Set-Alias arafetch "$PSScriptRoot\arafetch.ps1"
Set-Alias af "$PSScriptRoot\arafetch.ps1"
Export-ModuleMember -Alias arafetch, af
'@
New-ModuleManifest "$out\arafetch.psd1" -RootModule arafetch.psm1 -ModuleVersion 2.1.0 `
    -Author 'Rayan-Esseghir' -Description 'Random Arabic poetry in Windows Terminal' `
    -PowerShellVersion 7.0 -AliasesToExport arafetch, af -FunctionsToExport @() -CmdletsToExport @() `
    -ProjectUri 'https://github.com/Rayan-Esseghir/arafetch'
Test-ModuleManifest "$out\arafetch.psd1"
