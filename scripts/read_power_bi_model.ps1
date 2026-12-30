# Read the Power BI model with Microsoft's own library and save it as one JSON file.
# This fails if Power BI's model format is not followed.
# Usage: pwsh scripts/read_power_bi_model.ps1 <folder with the library> <output file>
param([string]$Library, [string]$Output)
$ErrorActionPreference = "Stop"

Get-ChildItem $Library -Filter "Microsoft.AnalysisServices*.dll" | ForEach-Object { Add-Type -Path $_.FullName }
$definition = Join-Path $PSScriptRoot "../power_bi/title_races.SemanticModel/definition"
$database = [Microsoft.AnalysisServices.Tabular.TmdlSerializer]::DeserializeDatabaseFromFolder((Resolve-Path $definition).Path)

$problems = $database.Model.Validate().Errors
if ($problems.Count) {
    $problems | ForEach-Object { Write-Output $_.Message }
    exit 1
}
[Microsoft.AnalysisServices.Tabular.JsonSerializer]::SerializeDatabase($database) | Set-Content $Output
Write-Output "Read $($database.Model.Tables.Count) tables and $($database.Model.Relationships.Count) relationships"
