[CmdletBinding()]
param(
    [ValidateSet('none', 'spec', 'plan', 'tasks')][string]$Require = 'spec',
    [string]$Feature,
    [string]$Template,
    [switch]$Json
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-AdevaRoot
if (-not $Feature) { $Feature = Get-CurrentFeature $root }
if (-not $Feature) { throw 'No hay spec activa. Ejecuta adeva-specify o indica -Feature NNN-nombre.' }

$featureDir = Join-Path $root "specs\$Feature"
if (-not (Test-Path $featureDir)) {
    $match = Get-ChildItem (Join-Path $root 'specs') -Directory | Where-Object { $_.Name -like "$Feature*" } | Select-Object -First 1
    if (-not $match) { throw "No existe la spec '$Feature' en specs/." }
    $Feature = $match.Name
    $featureDir = $match.FullName
}
Set-CurrentFeature $root $Feature

$docs = [ordered]@{
    spec       = 'spec.md'
    qa         = 'qa-review.md'
    plan       = 'plan.md'
    tasks      = 'tasks.md'
    validation = 'validation.md'
    changelog  = 'changelog.md'
}
$nextCommand = @{ spec = 'adeva-specify'; plan = 'adeva-plan'; tasks = 'adeva-tasks' }

$required = switch ($Require) {
    'spec'  { @('spec') }
    'plan'  { @('spec', 'plan') }
    'tasks' { @('spec', 'plan', 'tasks') }
    default { @() }
}
foreach ($doc in $required) {
    if (-not (Test-Path (Join-Path $featureDir $docs[$doc]))) {
        throw "Falta $($docs[$doc]) en specs/$Feature. Ejecuta primero $($nextCommand[$doc])."
    }
}

$templatePath = $null
if ($Template) {
    $name = if ($Template.EndsWith('.md')) { $Template } else { "$Template.md" }
    $source = Join-Path $root ".adeva\templates\$name"
    if (-not (Test-Path $source)) { throw "No existe la plantilla $name." }
    $templatePath = Join-Path $featureDir $name
    if ($name -eq 'checklist.md') {
        New-Item -ItemType Directory -Force (Join-Path $featureDir 'checklists') | Out-Null
        $templatePath = Join-Path $featureDir 'checklists\requirements.md'
    }
    if (-not (Test-Path $templatePath)) {
        $heading = '[SPEC-' + $Feature.Substring(0, 3) + ']'
        $specPath = Join-Path $featureDir 'spec.md'
        if (Test-Path $specPath) {
            $firstLine = ((Read-Utf8File $specPath) -split "`r?`n")[0]
            if ($firstLine -match '^#\s+(\[SPEC-\d{3}\].*)$') { $heading = $Matches[1].Trim() }
        }
        $content = [regex]::Replace((Read-Utf8File $source), '\[SPEC-NNN\] <[^>]+>', { param($m) $heading })
        Write-Utf8File $templatePath $content
    }
}

$available = @($docs.Values | Where-Object { Test-Path (Join-Path $featureDir $_) })
$contextFile = Join-Path $root 'contexts\SYSTEM_CONTEXT.md'

$result = [ordered]@{
    PROJECT_ROOT   = $root
    FEATURE        = $Feature
    FEATURE_DIR    = $featureDir
    CONSTITUTION   = Join-Path $root '.adeva\memory\constitution.md'
    SYSTEM_CONTEXT = if (Test-Path $contextFile) { $contextFile } else { $null }
    AVAILABLE_DOCS = $available
    TEMPLATE_FILE  = $templatePath
}
if ($Json) { $result | ConvertTo-Json -Compress } else { $result.GetEnumerator() | ForEach-Object { "$($_.Key): $($_.Value -join ', ')" } }
