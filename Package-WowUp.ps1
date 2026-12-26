# Build the Forever zip WowUp-CF installs and updates from a GitHub release.
# WowUp accepts a zip whose name ends in -forever.zip or -camelot.zip.
# The zip must contain a Gild folder with Gild_Forever.toc.

$ErrorActionPreference = "Stop"

$source = Split-Path -Parent $MyInvocation.MyCommand.Path
$tocPath = Join-Path $source "Gild_Forever.toc"
if (-not (Test-Path $tocPath)) {
    throw "Gild_Forever.toc is missing: $tocPath"
}

$versionLine = Select-String -Path $tocPath -Pattern '^## Version:\s*(.+)$' | Select-Object -First 1
if (-not $versionLine) {
    throw "Gild_Forever.toc has no Version line."
}
$version = $versionLine.Matches[0].Groups[1].Value.Trim()
if (-not $version) {
    throw "Gild version is empty."
}

$files = @(
    "Gild.toc",
    "Gild_Forever.toc",
    "Gild_Camelot.toc",
    "Logo.tga",
    "Logo.png",
    "Catalog.lua",
    "Drops.lua",
    "Guide.lua",
    "Profile.lua",
    "Prices.lua",
    "Bags.lua",
    "Market.lua",
    "Ledger.lua",
    "Fish.lua",
    "Session.lua",
    "Advisor.lua",
    "UI.lua",
    "Launcher.lua",
    "Core.lua",
    "README.md"
)

$dist = Join-Path $source "dist"
$stageRoot = Join-Path $dist "stage"
$stageAddon = Join-Path $stageRoot "Gild"
$zipName = "Gild-$version-forever.zip"
$zipPath = Join-Path $dist $zipName

if (Test-Path $stageRoot) {
    Remove-Item -Path $stageRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $stageAddon -Force | Out-Null

foreach ($name in $files) {
    $path = Join-Path $source $name
    if (-not (Test-Path $path)) {
        throw "Gild file is missing: $path"
    }
    Copy-Item -Path $path -Destination (Join-Path $stageAddon $name) -Force
}

if (Test-Path $zipPath) {
    Remove-Item -Path $zipPath -Force
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($stageRoot, $zipPath)
Remove-Item -Path $stageRoot -Recurse -Force

Write-Host "Wrote $zipPath"
Write-Host "Attach that zip to a GitHub release. In WowUp-CF, use Get Addons, Install from URL, and paste the repository URL."
