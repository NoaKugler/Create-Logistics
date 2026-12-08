# Builds a .mrpack of this profile for sharing with the friend.
# Run it with the "Export" Quick Command in Orca, or from any terminal:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\export-mrpack.ps1
# Output: Downloads\<modpackName> <modpackVersion>.mrpack (both from config\bcc-common.toml).
# Close Minecraft first so configs are saved; needs internet for the Modrinth lookup.
#
# What goes in: the folders listed below, minus everything .gitignore excludes
# (worlds, logs, caches, per-player settings). Mods that exist on Modrinth are
# linked as downloads, exactly like the Modrinth App's own export; anything
# else (CurseForge jars, the patched Create jar) is bundled into the file.

param([string]$OutputDir = (Join-Path $env:USERPROFILE 'Downloads'))   # where the .mrpack goes

# ---------------- settings (change once, then forget) ----------------
$Folders         = @('mods', 'config', 'kubejs', 'defaultconfigs', 'datapacks',
                      'resourcepacks', 'shaderpacks', 'schematics')
$MinecraftVersion = '1.21.1'
$NeoForgeFallback = '21.1.236'   # used only if logs/latest.log can't tell us
# ----------------------------------------------------------------------

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = Split-Path -Parent $PSScriptRoot

# --- git (system install, or the one bundled with GitHub Desktop) ---
$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git) {
    $git = Get-ChildItem "$env:LOCALAPPDATA\GitHubDesktop" -Filter git.exe -Recurse -ErrorAction SilentlyContinue |
           Select-Object -First 1 -ExpandProperty FullName
}
if (-not $git) { throw 'Could not find git (install Git or GitHub Desktop).' }

# --- pack name / version / loader ---
$bcc = Get-Content (Join-Path $root 'config\bcc-common.toml') -Raw
$name    = if ($bcc -match 'modpackName\s*=\s*"([^"]+)"')    { $Matches[1] } else { 'Create Logistics' }
$version = if ($bcc -match 'modpackVersion\s*=\s*"([^"]+)"') { $Matches[1] } else { 'dev' }
$neoforge = $NeoForgeFallback
$log = Join-Path $root 'logs\latest.log'
if (Test-Path $log) {
    $m = Select-String -Path $log -Pattern 'fml\.neoForgeVersion, ([0-9.]+)' -List
    if ($m) { $neoforge = $m.Matches[0].Groups[1].Value }
}
Write-Host "Exporting $name $version (Minecraft $MinecraftVersion, NeoForge $neoforge)"

$dirty = & $git -C $root status --porcelain
if ($dirty) { Write-Host "Note: there are uncommitted changes; they are included in the export." -ForegroundColor Yellow }

# --- collect files: tracked + new-but-not-ignored, inside the chosen folders ---
$raw = (& $git -C $root -c core.quotepath=off ls-files -z --cached --others --exclude-standard) -join ''
$files = $raw.Split([char]0) | Where-Object {
    $_ -and ($Folders -contains $_.Split('/')[0]) -and ($_ -notmatch '^mods/.*\.disabled$') -and
    (Test-Path -LiteralPath (Join-Path $root $_) -PathType Leaf)
} | Sort-Object -Unique

# --- look up mod jars on Modrinth by SHA-1 ---
$jars = @($files | Where-Object { $_ -match '^mods/[^/]+\.jar$' })
$sha1 = @{}
foreach ($j in $jars) { $sha1[$j] = (Get-FileHash -LiteralPath (Join-Path $root $j) -Algorithm SHA1).Hash.ToLower() }

$found = @{}
try {
    $body = @{ hashes = @($sha1.Values); algorithm = 'sha1' } | ConvertTo-Json -Compress
    $resp = Invoke-RestMethod -Method Post -Uri 'https://api.modrinth.com/v2/version_files' `
        -Body $body -ContentType 'application/json' -UserAgent 'create-logistics-mrpack-export/1.0'
    foreach ($j in $jars) {
        $ver = $resp.($sha1[$j])
        if (-not $ver) { continue }
        $f = $ver.files | Where-Object { $_.hashes.sha1 -eq $sha1[$j] } | Select-Object -First 1
        if ($f -and $f.url) { $found[$j] = $f }
    }
} catch {
    Write-Host "Could not reach Modrinth ($($_.Exception.Message)); bundling all mods into the file instead." -ForegroundColor Yellow
}

$index = [ordered]@{
    formatVersion = 1
    game          = 'minecraft'
    versionId     = $version
    name          = $name
    files         = @(foreach ($j in $jars) {
        if (-not $found.ContainsKey($j)) { continue }
        $f = $found[$j]
        [ordered]@{
            path      = $j
            hashes    = [ordered]@{ sha1 = $f.hashes.sha1; sha512 = $f.hashes.sha512 }
            downloads = @($f.url)
            fileSize  = [long]$f.size
        }
    })
    dependencies  = [ordered]@{ minecraft = $MinecraftVersion; neoforge = $neoforge }
}

# --- write the .mrpack ---
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$out = Join-Path $OutputDir "$name $version.mrpack"
if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force }

$zip = [IO.Compression.ZipFile]::Open($out, 'Create')
try {
    $entry = $zip.CreateEntry('modrinth.index.json')
    $w = New-Object IO.StreamWriter($entry.Open(), (New-Object Text.UTF8Encoding($false)))
    $w.Write(($index | ConvertTo-Json -Depth 10))
    $w.Dispose()

    $bundled = 0
    foreach ($f in $files) {
        if ($found.ContainsKey($f)) { continue }
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip, (Join-Path $root $f), "overrides/$f", [IO.Compression.CompressionLevel]::Optimal)
        $bundled++
    }
} finally {
    $zip.Dispose()
}

$sizeMb = [math]::Round((Get-Item -LiteralPath $out).Length / 1MB, 1)
$extraJars = @($jars | Where-Object { -not $found.ContainsKey($_) })
Write-Host ''
Write-Host "Done: $out ($sizeMb MB)" -ForegroundColor Green
Write-Host "  $($found.Count) mods linked from Modrinth, $bundled files bundled."
if ($extraJars.Count) {
    Write-Host "  Mod jars bundled because they aren't on Modrinth (or were modified):"
    $extraJars | ForEach-Object { Write-Host "    $($_.Substring(5))" }
}
