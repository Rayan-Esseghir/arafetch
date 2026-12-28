# Builds the PowerShell Gallery package in .\dist\arafetch
#   .\build-module.ps1
#   Publish-Module -Path .\dist\arafetch -NuGetApiKey <your key>
$out = "$PSScriptRoot\dist\arafetch"
New-Item -ItemType Directory -Force $out | Out-Null
foreach ($f in 'arafetch.ps1', 'poems.json', 'eras.json', 'meanings.json', 'LICENSE') {
    Copy-Item "$PSScriptRoot\$f" $out -Force -ErrorAction Stop
}
Set-Content "$out\arafetch.psm1" @'
Set-Alias arafetch "$PSScriptRoot\arafetch.ps1"
Export-ModuleMember -Alias arafetch
'@
New-ModuleManifest "$out\arafetch.psd1" -RootModule arafetch.psm1 -ModuleVersion 2.0.0 `
    -Author 'Rayan-Esseghir' -Description 'Random Arabic poetry in Windows Terminal' `
    -PowerShellVersion 7.0 -AliasesToExport arafetch -FunctionsToExport @() -CmdletsToExport @() `
    -ProjectUri 'https://github.com/Rayan-Esseghir/arafetch'
Test-ModuleManifest "$out\arafetch.psd1"
