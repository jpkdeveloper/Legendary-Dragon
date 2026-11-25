# Uploads a fresh web export to the Hetzner server.
#   1. In Godot: Project > Export > Web > Export Project (thread support OFF) into a folder.
#   2. Run:  ./deploy/upload.ps1 -BuildDir "C:\path\to\export" -Server "root@your.server.ip"
param(
  [Parameter(Mandatory=$true)][string]$BuildDir,
  [Parameter(Mandatory=$true)][string]$Server,
  [string]$RemoteDir = "/var/www/game"
)
if (-not (Test-Path (Join-Path $BuildDir "index.html"))) { throw "No index.html in $BuildDir" }
# Upload the big files first and index.html last, so players never see a mismatched set.
$files = Get-ChildItem $BuildDir -File | Sort-Object { if ($_.Name -eq "index.html") { 1 } else { 0 } }
foreach ($f in $files) {
  Write-Host "Uploading $($f.Name) ($([math]::Round($f.Length/1MB,1)) MB)"
  scp $f.FullName "${Server}:${RemoteDir}/$($f.Name)"
}
Write-Host "Done."
