param(
    [string]$WorkspaceFile = "",
    [switch]$WhatIf
)

$ErrorActionPreference = "Stop"

# ------------------------------------------------------------
# Identification des dossiers à traiter
# ------------------------------------------------------------

$projectFolders = @()

if ($WorkspaceFile) {

    # Mode workspace : lecture du fichier .code-workspace
    $workspacePath = (Resolve-Path $WorkspaceFile).Path
    $workspaceRoot = Split-Path $workspacePath -Parent

    # Support des commentaires JSONC du fichier workspace
    $workspaceContent = Get-Content $workspacePath -Raw
    $workspaceContent = [regex]::Replace(
        $workspaceContent,
        '(?m)^\s*//.*$',
        ''
    )

    $workspace = $workspaceContent | ConvertFrom-Json

    foreach ($folder in $workspace.folders) {

        if ($folder.path) {
            $path = Join-Path $workspaceRoot $folder.path

            if (Test-Path $path -PathType Container) {
                $projectFolders += (Resolve-Path $path).Path
            }
        }
    }
}
else {
    # Mode projet simple
    $projectFolders += (Get-Location).Path
}

$projectFolders = @($projectFolders | Select-Object -Unique)

# ------------------------------------------------------------
# Nettoyage des packages
# ------------------------------------------------------------

$totalDeleted = 0
$totalKept = 0

foreach ($projectFolder in $projectFolders) {

    $packageFolder = Join-Path $projectFolder ".alpackages"

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host "PROJET : $projectFolder" -ForegroundColor Cyan
    Write-Host "=================================================="

    if (-not (Test-Path $packageFolder -PathType Container)) {
        Write-Host "Aucun dossier .alpackages"
        continue
    }

    $packages = @(
        Get-ChildItem -LiteralPath $packageFolder -Filter "*.app" -File |
        ForEach-Object {

            if ($_.BaseName -match '^(.+)_(\d+\.\d+\.\d+\.\d+)$') {

                [PSCustomObject]@{
                    File    = $_
                    Name    = $Matches[1]
                    Version = [version]$Matches[2]
                }
            }
            else {
                Write-Warning "Format non reconnu : $($_.Name)"
            }
        }
    )

    $toDelete = @(
        $packages |
        Group-Object Name |
        ForEach-Object {
            $_.Group |
            Sort-Object Version -Descending |
            Select-Object -Skip 1
        }
    )

    # --------------------------------------------------------
    # Suppression
    # --------------------------------------------------------

    Write-Host ""
    Write-Host "--- FICHIERS SUPPRIMES ---" -ForegroundColor Yellow

    foreach ($package in $toDelete) {

        if ($WhatIf) {
            Write-Host "SIMULATION : $($package.File.Name)" -ForegroundColor Yellow
        }
        else {
            try {
                Remove-Item -LiteralPath $package.File.FullName -ErrorAction Stop
                Write-Host "SUPPRIME : $($package.File.Name)" -ForegroundColor Red
                $totalDeleted++
            }
            catch {
                Write-Warning "Erreur suppression : $($package.File.Name) - $_"
            }
        }
    }

    # --------------------------------------------------------
    # Extensions conservees
    # --------------------------------------------------------

    Write-Host ""
    Write-Host "--- EXTENSIONS CONSERVEES ---" -ForegroundColor Green

    $remaining = @(
        Get-ChildItem -LiteralPath $packageFolder -Filter "*.app" -File |
        Sort-Object Name
    )

    foreach ($file in $remaining) {
        Write-Host "CONSERVE : $($file.Name)" -ForegroundColor Green
    }

    $totalKept += $remaining.Count
}

# ------------------------------------------------------------
# Bilan global
# ------------------------------------------------------------

Write-Host ""
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "BILAN GLOBAL" -ForegroundColor Cyan
Write-Host "=================================================="
Write-Host "Projets analyses : $($projectFolders.Count)"
Write-Host "Fichiers supprimes : $totalDeleted"
Write-Host "Fichiers conserves : $totalKept"

if ($WhatIf) {
    Write-Host "Mode simulation : aucune suppression effectuee" -ForegroundColor Yellow
}