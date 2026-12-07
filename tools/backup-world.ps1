# Milestone world backup: copies a world folder to Desktop\Modpack Backups\<world> <date time>.
# These copies are never rotated or deleted automatically (unlike SimpleBackups).
# Usage:  pwsh tools/backup-world.ps1                    (backs up "Survival Create")
#         pwsh tools/backup-world.ps1 -World "barn"
#         pwsh tools/backup-world.ps1 -Note "before removing AE2"
param(
    [string]$World = "Survival Create",
    [string]$Note = "",
    [string]$Destination = (Join-Path ([Environment]::GetFolderPath('Desktop')) "Modpack Backups")
)
$ErrorActionPreference = "Stop"

$profileDir = Split-Path $PSScriptRoot -Parent
$source = Join-Path $profileDir "saves\$World"
if (-not (Test-Path $source)) { Write-Error "World not found: $source" }

if (Get-Process -Name java, javaw -ErrorAction SilentlyContinue) {
    Write-Error "Minecraft (java) is running. Close the game first - copying a world while it is open can produce a broken backup."
}

$stamp = Get-Date -Format "yyyy-MM-dd HH-mm"
$name = if ($Note) { "$World $stamp - $Note" } else { "$World $stamp" }
$target = Join-Path $Destination $name
New-Item -ItemType Directory -Force $Destination | Out-Null

Write-Host "Backing up '$World' -> $target"
robocopy $source $target /E /NFL /NDL /NJH /NP /R:1 /W:1 | Out-Null
if ($LASTEXITCODE -ge 8) { Write-Error "robocopy failed with exit code $LASTEXITCODE" }

$srcCount = (Get-ChildItem $source -Recurse -File).Count
$dstCount = (Get-ChildItem $target -Recurse -File).Count
if ($srcCount -ne $dstCount) { Write-Error "File count mismatch: source $srcCount, backup $dstCount" }

$size = "{0:N1} GB" -f ((Get-ChildItem $target -Recurse -File | Measure-Object Length -Sum).Sum / 1GB)
Write-Host "Done: $dstCount files, $size" -ForegroundColor Green
