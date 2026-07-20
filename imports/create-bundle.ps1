[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $PSScriptRoot 'recipe-import-bundle.zip')
)

$items = @(
    'recipes.jsonl',
    'recipes',
    'images',
    'sources',
    'unit-mapping.json'
) | ForEach-Object { Join-Path $PSScriptRoot $_ }

$missing = $items | Where-Object { -not (Test-Path -LiteralPath $_) }
if ($missing) {
    throw "Cannot create import bundle; missing: $($missing -join ', ')"
}

if (Test-Path -LiteralPath $Destination) {
    Remove-Item -LiteralPath $Destination -Force
}

Compress-Archive -LiteralPath $items -DestinationPath $Destination -CompressionLevel Optimal
Get-Item -LiteralPath $Destination
