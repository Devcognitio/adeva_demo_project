$ErrorActionPreference = 'Stop'

function Get-AdevaRoot {
    $dir = $PSScriptRoot
    while ($dir) {
        if (Test-Path (Join-Path $dir '.adeva\memory')) { return $dir }
        $parent = Split-Path $dir -Parent
        if ($parent -eq $dir) { break }
        $dir = $parent
    }
    throw 'No se encontro la carpeta .adeva. Ejecuta install.ps1 en el proyecto.'
}

function Write-Utf8File([string]$Path, [string]$Content) {
    [IO.File]::WriteAllText($Path, $Content, (New-Object Text.UTF8Encoding($false)))
}

function Read-Utf8File([string]$Path) {
    [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
}

function Get-CurrentFeature([string]$Root) {
    $state = Join-Path $Root '.adeva\feature.json'
    if (-not (Test-Path $state)) { return $null }
    (Read-Utf8File $state | ConvertFrom-Json).feature
}

function Set-CurrentFeature([string]$Root, [string]$Feature) {
    $json = @{ feature = $Feature; updated = (Get-Date -Format 'yyyy-MM-dd') } | ConvertTo-Json
    Write-Utf8File (Join-Path $Root '.adeva\feature.json') $json
}
