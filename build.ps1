#requires -Version 7.2
$ErrorActionPreference = 'Stop'
$base = 'https://raw.githubusercontent.com/angravity-plugins-mskit/antigravity-plugins-mskit-marketplace/main'
$out = Join-Path $PSScriptRoot 'archives'
[void][IO.Directory]::CreateDirectory($out)
$catalog = [ordered]@{
    name = 'antigravity-plugins-mskit-marketplace'
    description = 'Antigravity plugins for the mskit workbench.'
    plugins = @()
}
foreach ($name in 'mskit-trade','mskit-ima') {
    $root = (Resolve-Path "$PSScriptRoot/../antigravity-plugins-$name").Path
    $manifest = Get-Content "$root/plugin.json" -Raw | ConvertFrom-Json -AsHashtable
    if ($manifest.name -ne $name -or $manifest.version -notmatch '^\d+\.\d+\.\d+$' -or $manifest.logo -ne 'assets/icon.png') {
        throw "Unexpected manifest for $name"
    }
    $files = @(git -C $root -c "safe.directory=$($root.Replace('\','/'))" ls-files -- plugin.json README.md LICENSE mcp_config.json hooks.json assets agents hooks skills scripts rules)
    if ($LASTEXITCODE) { throw "Cannot enumerate $name" }
    foreach ($required in 'plugin.json','README.md','LICENSE','mcp_config.json',$manifest.logo) {
        if ($required -notin $files) { throw "Missing $required in $name" }
    }
    $buffer = [IO.MemoryStream]::new()
    $zip = [IO.Compression.ZipArchive]::new($buffer,'Create',$true)
    try {
        foreach ($path in $files) {
            $entry = $zip.CreateEntry($path)
            $entry.LastWriteTime = [DateTimeOffset]'2000-01-01T00:00:00Z'
            $entry.ExternalAttributes = if ($path -like 'scripts/*') { 0x81ED0000 } else { 0x81A40000 }
            $stream = $entry.Open()
            try { $stream.Write([IO.File]::ReadAllBytes("$root/$path")) } finally { $stream.Dispose() }
        }
    } finally { $zip.Dispose() }
    $bytes = $buffer.ToArray()
    $buffer.Dispose()
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)).ToLowerInvariant()
    $stem = "$name-$($manifest.version)-$($hash.Substring(0,12))"
    [IO.File]::WriteAllBytes("$out/$stem.zip",$bytes)
    [IO.File]::Copy("$root/$($manifest.logo)","$out/$stem.png",$true)
    $manifest.Remove('$schema')
    $manifest.logo = "$base/archives/$stem.png"
    $manifest.source = [ordered]@{type='archive'; url="$base/archives/$stem.zip"; sha256=$hash}
    $catalog.plugins += $manifest
}
$json = $catalog | ConvertTo-Json -Depth 12
if ($json -cne (Get-Content "$PSScriptRoot/marketplace.json" -Raw).TrimEnd()) {
    $json | Set-Content "$PSScriptRoot/marketplace.json"
    @{lastModified=[DateTime]::UtcNow.ToString('R')} | ConvertTo-Json -Compress | Set-Content "$PSScriptRoot/meta.json"
}
