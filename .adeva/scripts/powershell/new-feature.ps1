[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Name,
    [string]$Title = $Name,
    [string]$WorkItem = 'N/A',
    [int]$Number = 0,
    [switch]$Json
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-AdevaRoot
$specsDir = Join-Path $root 'specs'
New-Item -ItemType Directory -Force $specsDir | Out-Null

$slug = ($Name.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
if (-not $slug) { throw 'The short name contains no valid characters (a-z, 0-9).' }

if ($Number -le 0) {
    $existing = Get-ChildItem $specsDir -Directory | Where-Object { $_.Name -match '^(\d{3})-' } |
        ForEach-Object { [int]$Matches[1] }
    $Number = if ($existing) { ($existing | Measure-Object -Maximum).Maximum + 1 } else { 1 }
}

$id = '{0:D3}' -f $Number
$feature = "$id-$slug"
$featureDir = Join-Path $specsDir $feature
if (Test-Path $featureDir) { throw "The spec $feature already exists." }
New-Item -ItemType Directory $featureDir | Out-Null

$today = Get-Date -Format 'yyyy-MM-dd'
$spec = Read-Utf8File (Join-Path $root '.adeva\templates\spec.md')
$heading = "[SPEC-$id] $Title"
$spec = [regex]::Replace($spec, '\[SPEC-NNN\] <[^>]+>', { param($m) $heading })
$spec = $spec.Replace('<ID in Jira / Azure DevOps / GitHub or N/A>', $WorkItem)
$spec = $spec.Replace('| **Created** | <YYYY-MM-DD> |', "| **Created** | $today |")
$specPath = Join-Path $featureDir 'spec.md'
Write-Utf8File $specPath $spec

$registry = Join-Path $specsDir 'README.md'
if (Test-Path $registry) {
    $row = "| [SPEC-$id]($feature/spec.md) | $Title | $WorkItem | 2. Spec | draft | $today |"
    $lines = New-Object Collections.Generic.List[string]
    $lines.AddRange([string[]]((Read-Utf8File $registry) -split "`r?`n"))
    $insertAt = $lines.FindIndex([Predicate[string]]{ param($l) $l.StartsWith('| :---') }) + 1
    if ($insertAt -gt 0) {
        while ($insertAt -lt $lines.Count -and $lines[$insertAt].StartsWith('|')) { $insertAt++ }
        $lines.Insert($insertAt, $row)
        Write-Utf8File $registry ($lines -join "`n")
    }
}

Set-CurrentFeature $root $feature

$result = [ordered]@{ FEATURE = $feature; SPEC_ID = "SPEC-$id"; FEATURE_DIR = $featureDir; SPEC_FILE = $specPath }
if ($Json) { $result | ConvertTo-Json -Compress } else { $result.GetEnumerator() | ForEach-Object { "$($_.Key): $($_.Value)" } }
