# Makes a throwaway copy of a world for testing risky changes (mod removals, worldgen, big recipe changes).
# Creates saves\<World> - TEST (replacing any previous test copy) and renames it in the
# world list so you can't mix it up with the real one.
# Usage:  pwsh tools/make-test-world.ps1
#         pwsh tools/make-test-world.ps1 -World "barn"
param([string]$World = "Survival Create")
$ErrorActionPreference = "Stop"

$saves = Join-Path (Split-Path $PSScriptRoot -Parent) "saves"
$source = Join-Path $saves $World
$testName = "$World - TEST"
$target = Join-Path $saves $testName
if (-not (Test-Path $source)) { Write-Error "World not found: $source" }

if (Get-Process -Name java, javaw -ErrorAction SilentlyContinue) {
    Write-Error "Minecraft (java) is running. Close the game first."
}

if (Test-Path $target) {
    Write-Host "Removing old test copy: $target"
    Remove-Item $target -Recurse -Force
}

Write-Host "Copying '$World' -> '$testName'"
robocopy $source $target /E /NFL /NDL /NJH /NP /R:1 /W:1 | Out-Null
if ($LASTEXITCODE -ge 8) { Write-Error "robocopy failed with exit code $LASTEXITCODE" }

# Rename the world inside level.dat (gzipped NBT, tag "LevelName") so the world list shows the TEST name.
$levelDat = Join-Path $target "level.dat"
$in = [IO.File]::OpenRead($levelDat)
$gz = New-Object IO.Compression.GZipStream($in, [IO.Compression.CompressionMode]::Decompress)
$ms = New-Object IO.MemoryStream; $gz.CopyTo($ms); $gz.Close(); $in.Close()
$bytes = $ms.ToArray()

$key = [byte[]](8, 0, 9) + [Text.Encoding]::ASCII.GetBytes("LevelName")
$pos = -1
for ($i = 0; $i -le $bytes.Length - $key.Length; $i++) {
    $match = $true
    for ($j = 0; $j -lt $key.Length; $j++) { if ($bytes[$i + $j] -ne $key[$j]) { $match = $false; break } }
    if ($match) { $pos = $i + $key.Length; break }
}
if ($pos -lt 0) {
    Write-Warning "Could not find the world name in level.dat - the copy works, but shows the same name as the original."
} else {
    $oldLen = $bytes[$pos] * 256 + $bytes[$pos + 1]
    $newName = [Text.Encoding]::UTF8.GetBytes($testName)
    $out = New-Object IO.MemoryStream
    $out.Write($bytes, 0, $pos)
    $out.WriteByte([byte]($newName.Length -shr 8)); $out.WriteByte([byte]($newName.Length -band 0xFF))
    $out.Write($newName, 0, $newName.Length)
    $rest = $pos + 2 + $oldLen
    $out.Write($bytes, $rest, $bytes.Length - $rest)
    $fs = [IO.File]::Create($levelDat)
    $gzOut = New-Object IO.Compression.GZipStream($fs, [IO.Compression.CompressionMode]::Compress)
    $data = $out.ToArray(); $gzOut.Write($data, 0, $data.Length); $gzOut.Close(); $fs.Close()
}

Write-Host "Done: '$testName' is ready. Delete it from the world list when you're finished testing." -ForegroundColor Green
