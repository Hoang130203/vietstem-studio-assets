# Rebuilds release archives under dist-assets/ and updates sizes + SHA256 hashes in manifest.json.
param(
    [string]$Version = "v1.0.0",
    [string]$Repo = "Hoang130203/vietstem-studio-assets"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root "dist-assets"
$tmp = Join-Path $dist ".tmp"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

function Get-FileMeta([string]$path) {
    $fi = Get-Item $path
    $hash = (Get-FileHash -Path $path -Algorithm SHA256).Hash.ToLower()
    return @{ size = $fi.Length; sha256 = $hash }
}

# 1. agent-skills-v1.zip
$skillsStage = Join-Path $tmp "agent-skills"
if (Test-Path $skillsStage) { Remove-Item $skillsStage -Recurse -Force }
New-Item -ItemType Directory -Force -Path $skillsStage | Out-Null
Copy-Item (Join-Path $root "skills") $skillsStage -Recurse
Copy-Item (Join-Path $root "sidecar") $skillsStage -Recurse
Copy-Item (Join-Path $root "scripts") $skillsStage -Recurse
Copy-Item (Join-Path $root "LICENSES") $skillsStage -Recurse
$skillsZip = Join-Path $dist "agent-skills-v1.zip"
if (Test-Path $skillsZip) { Remove-Item $skillsZip -Force }
Compress-Archive -Path "$skillsStage\*" -DestinationPath $skillsZip -CompressionLevel Optimal

Write-Host "Rebuilt agent-skills-v1.zip" -ForegroundColor Green
$meta = Get-FileMeta $skillsZip
Write-Host ("  size={0} sha256={1}" -f $meta.size, $meta.sha256)

# Update manifest.json hashes for all existing zips in dist-assets/
$manifestPath = Join-Path $root "manifest.json"
if (Test-Path $manifestPath) {
    $manifest = Get-Content $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($comp in $manifest.components) {
        $zipPath = Join-Path $dist $comp.filename
        if (Test-Path $zipPath) {
            $m = Get-FileMeta $zipPath
            $comp.sizeBytes = $m.size
            $comp.sha256 = $m.sha256
            Write-Host ("Updated {0}: {1} bytes, sha256={2}" -f $comp.id, $m.size, $m.sha256)
        }
    }
    $manifest | ConvertTo-Json -Depth 10 | Set-Content $manifestPath -Encoding UTF8
}
