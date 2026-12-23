[CmdletBinding()]
param (
    [Parameter(Mandatory=$false)]
    [string]$ZipName,

    [Parameter(Mandatory=$false)]
    [switch]$Help
)

if ($Help) {
    Write-Host "Usage: zipExtractor.ps1 [-ZipName] <path to zip> [-Help]"
    Write-Host ""
    Write-Host "  -ZipName <string>   The path of the zip file to extract."
    Write-Host "  -Help               Display this help message."
    return
}

$ErrorActionPreference = "Stop"
$ProgramsPath = "C:\User Programs"

if (-not $ZipName) {
    # If the zip file name is not provided as an argument, ask the user for it
    $ZipName = Read-Host "Enter the path of the zip file to extract"
}

$Created = $false
try {
    $ZipName = "$ZipName".Trim().Trim('"')
    if (-not $ZipName -or -not (Test-Path -LiteralPath $ZipName -PathType Leaf)) {
        throw "Could not find the zip file '$ZipName'. Check the path and try again."
    }
    $Zip = Get-Item -LiteralPath $ZipName
    if ($Zip.Extension -ne ".zip") {
        throw "'$($Zip.Name)' is not a .zip file."
    }

    # Extract to a directory named after the zip file, and never into an existing one
    $ZipDirectory = Join-Path -Path $ProgramsPath -ChildPath $Zip.BaseName
    if (Test-Path -LiteralPath $ZipDirectory) {
        throw "$ZipDirectory already exists. Rename or remove it first, so nothing is overwritten."
    }

    # This also creates the programs directory if it doesn't exist
    New-Item -Path $ZipDirectory -ItemType Directory | Out-Null
    $Created = $true

    Write-Host "Extracting files from $($Zip.Name) to $ZipDirectory"
    # Expand-Archive fails when the directory name contains [ or ], so call .NET directly
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Zip.FullName, $ZipDirectory)
    Write-Host "Extraction complete."
}
catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception -is [UnauthorizedAccessException]) {
        Write-Host "Run this with admin privileges, for example with gsudo."
    }
    # Remove the half-extracted directory. It did not exist before this run.
    if ($Created) {
        Remove-Item -LiteralPath $ZipDirectory -Recurse -Force -ErrorAction SilentlyContinue
    }
    exit 1
}
