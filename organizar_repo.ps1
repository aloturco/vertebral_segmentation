# Copia los archivos originales del trabajo E1 dentro de esta carpeta con la
# estructura del repositorio. Los originales NO se modifican.
#
# Uso (PowerShell, dentro de esta carpeta):
#   powershell -ExecutionPolicy Bypass -File .\organizar_repo.ps1
#   (opcional) -Origen "otra\ruta\E1"   -SinGit

param(
    [string]$Origen = "G:\Otros ordenadores\Mi PC\semestre 2025-2\Biomec\E1",
    [switch]$SinGit
)

$ErrorActionPreference = "Stop"
$Destino = $PSScriptRoot

if (-not (Test-Path -LiteralPath $Origen)) {
    Write-Error "No se encuentra la carpeta de origen: $Origen"
}

$mapa = [ordered]@{
    "informe" = @(
        "E1-AlejandroLoturco_RubenCaro.pdf"
    )
    "01_segmentacion_3DSlicer" = @(
        "2026-08-06-Scene.mrml", "2026-08-06-Scene.png",
        "2026-08-08-Scene.mrml", "2026-08-08-Scene.png",
        "2026-08-15-Scene.mrml", "2026-08-15-Scene.png",
        "Crop Volume ROI.mrk.json", "Crop Volume ROI_1.mrk.json",
        "Segmentation.seg.nrrd", "Segmentation_1.seg.nrrd",
        "Vertebra cropped.nrrd", "Vertebra cropped_1.nrrd"
    )
    "01_segmentacion_3DSlicer\stl" = @(
        "Segmentation_L4.stl", "Segmentation_L5.stl", "Segmentation_Other.stl"
    )
    "02_densidad_modulo" = @(
        "Table.csv", "Table.schema.csv"
    )
    "03_mallado_Meshmixer" = @(
        "L4_MS.mix", "L5_MS.mix", "L5_MS_v2.mix",
        "L5_v2.stl", "L5_MS_v2.stl", "L5_V1.png"
    )
    "04_dispositivo_Fusion360" = @(
        "antegra.f3z"
    )
}

$faltantes = @()
foreach ($carpeta in $mapa.Keys) {
    $dest = Join-Path $Destino $carpeta
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($archivo in $mapa[$carpeta]) {
        $src = Join-Path $Origen $archivo
        if (Test-Path -LiteralPath $src) {
            Copy-Item -LiteralPath $src -Destination $dest -Force
            Write-Host "  OK  $carpeta\$archivo"
        } else {
            $faltantes += $archivo
            Write-Warning "No encontrado: $archivo"
        }
    }
}

Write-Host ""
Write-Host "Copia terminada. Faltantes: $($faltantes.Count)"
Write-Host "Omitidos a proposito: desktop.ini y 'E1-Spinal device and vertebra segmentation.pdf' (version anterior del informe)."

if (-not $SinGit) {
    if (Get-Command git -ErrorAction SilentlyContinue) {
        Push-Location $Destino
        if (-not (Test-Path ".git")) { git init -b main | Out-Null }
        git add .
        git commit -m "E1 Biomecanica Computacional: segmentacion vertebral y dispositivo lumbar" | Out-Null
        Pop-Location
        Write-Host ""
        Write-Host "Repositorio git creado con el primer commit."
        Write-Host "Siguiente paso: crear el repo vacio en GitHub y ejecutar:"
        Write-Host "  git remote add origin https://github.com/TU_USUARIO/E1-segmentacion-vertebral-dispositivo-lumbar.git"
        Write-Host "  git push -u origin main"
    } else {
        Write-Warning "Git no esta instalado. Instalalo desde https://git-scm.com o usa GitHub Desktop."
    }
}

# Este script ya cumplio su funcion; no hace falta subirlo al repositorio.
