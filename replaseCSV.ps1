#Requires -Version 5.1
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8


Add-Type -AssemblyName System.Windows.Forms

function Select-File($title, $filter) {
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = $title
    $dialog.Filter = $filter
    $dialog.Multiselect = $false

    if ($dialog.ShowDialog() -eq "OK") {
        return $dialog.FileName
    } else {
        Write-Host "Файл не выбран. Скрипт остановлен." -ForegroundColor Red
        exit 1
    }
}

$CsvPath = Select-File "Выберите CSV файл" "CSV files (*.csv)|*.csv|All files (*.*)|*.*"
$TxtPath = Select-File "Выберите TXT файл со списком значений" "Text files (*.txt)|*.txt|All files (*.*)|*.*"


Write-Host "=== Filtering CSV by column ===" -ForegroundColor Cyan

$Column_name = Read-Host 'Enter the columne name'

# Check files
if (!(Test-Path $CsvPath)) {
    Write-Host "ERROR: CSV file not found: $CsvPath" -ForegroundColor Red
    exit 1
}

if (!(Test-Path $TxtPath)) {
    Write-Host "ERROR: TXT file not found: $TxtPath" -ForegroundColor Red
    exit 1
}

# Paths
$dir = Split-Path $CsvPath
$backup = Join-Path $dir ("backup_" + (Get-Date -Format 'yyyyMMdd_HHmmss') + ".csv")
$output = Join-Path $dir "filtered.csv"

# Backup
Copy-Item $CsvPath $backup
Write-Host "Backup created: $backup" -ForegroundColor Yellow

# Load data
$csv = Import-Csv $CsvPath -Delimiter ';'
$allowed = Get-Content $TxtPath | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }

# Check column exists
if (-not ($csv[0].PSObject.Properties.Name -contains $Column_name)) {
    Write-Host "ERROR: Column '$Column_name' not found in CSV" -ForegroundColor Red
    exit 1
}

# Filter
$filtered = $csv | Where-Object { $allowed -contains $_.$Column_name }

# Save result
$filtered | Export-Csv $output -NoTypeInformation -Encoding UTF8

# Stats
$removed = $csv.Count - $filtered.Count

Write-Host "Done." -ForegroundColor Green
Write-Host "Total rows: $($csv.Count)"
Write-Host "Rows kept: $($filtered.Count)"
Write-Host "Rows removed: $removed"
Write-Host "Output saved to: $output" -ForegroundColor Cyan
