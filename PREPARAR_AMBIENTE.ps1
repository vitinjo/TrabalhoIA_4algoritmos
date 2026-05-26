$ErrorActionPreference = "Stop"

$RaizProjeto = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RaizProjeto

function Pause-Final {
    Write-Host ""
    Read-Host "Pressione ENTER para fechar"
}

function Encontrar-Python {
    $python = Get-Command "python.exe" -ErrorAction SilentlyContinue
    if ($python -and $python.Source) {
        return @{ Cmd = $python.Source; Args = @() }
    }

    $py = Get-Command "py.exe" -ErrorAction SilentlyContinue
    if ($py -and $py.Source) {
        return @{ Cmd = $py.Source; Args = @("-3") }
    }

    $bases = @(
        "$env:LOCALAPPDATA\Programs\Python",
        "$env:ProgramFiles\Python",
        "${env:ProgramFiles(x86)}\Python",
        "C:\Python",
        "D:\Python",
        "D:\programas\Python"
    )

    foreach ($base in $bases) {
        if ([string]::IsNullOrWhiteSpace($base) -or -not (Test-Path $base)) {
            continue
        }

        $encontrado = Get-ChildItem -Path $base -Recurse -Filter "python.exe" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -notmatch "\\WindowsApps\\" } |
            Select-Object -First 1 -ExpandProperty FullName

        if ($encontrado) {
            return @{ Cmd = $encontrado; Args = @() }
        }
    }

    return $null
}

function Encontrar-Rscript {
    $comando = Get-Command "Rscript.exe" -ErrorAction SilentlyContinue
    if ($comando -and $comando.Source) {
        return $comando.Source
    }

    $bases = @(
        "$env:ProgramFiles\R",
        "${env:ProgramFiles(x86)}\R",
        "$env:LOCALAPPDATA\Programs\R",
        "D:\programas\R",
        "D:\Program Files\R",
        "C:\R",
        "D:\R"
    )

    foreach ($base in $bases) {
        if ([string]::IsNullOrWhiteSpace($base) -or -not (Test-Path $base)) {
            continue
        }

        $encontrado = Get-ChildItem -Path $base -Recurse -Filter "Rscript.exe" -ErrorAction SilentlyContinue |
            Select-Object -First 1 -ExpandProperty FullName

        if ($encontrado) {
            return $encontrado
        }
    }

    return $null
}

Write-Host ""
Write-Host "==============================================="
Write-Host "Projeto Credito Default - Preparar ambiente"
Write-Host "==============================================="
Write-Host ""
Write-Host "Este arquivo apenas instala/verifica dependencias."
Write-Host "Ele NAO executa cadernos e NAO roda modelos."
Write-Host ""

$PythonInfo = Encontrar-Python
if (-not $PythonInfo) {
    Write-Host "ERRO: Nao encontrei o Python neste computador." -ForegroundColor Red
    Write-Host ""
    Write-Host "Instale o Python pelo site:"
    Write-Host "https://www.python.org/downloads/"
    Write-Host ""
    Write-Host "Marque a opcao 'Add python.exe to PATH' durante a instalacao."
    Pause-Final
    exit 1
}

$Rscript = Encontrar-Rscript
if (-not $Rscript) {
    Write-Host "ERRO: Nao encontrei o Rscript.exe neste computador." -ForegroundColor Red
    Write-Host ""
    Write-Host "Instale o R pelo site:"
    Write-Host "https://cran.r-project.org/bin/windows/base/"
    Write-Host ""
    Write-Host "Depois execute novamente: PREPARAR_AMBIENTE.bat"
    Pause-Final
    exit 1
}

$Python = $PythonInfo.Cmd
$PythonArgs = $PythonInfo.Args

Write-Host "Python encontrado:"
& $Python @PythonArgs -c "import sys; print(sys.executable)"
Write-Host ""
Write-Host "Rscript encontrado:"
Write-Host $Rscript -ForegroundColor Green
Write-Host ""

Write-Host "Instalando/verificando pacotes Python..."
& $Python @PythonArgs -m pip install -r (Join-Path $RaizProjeto "02_Codigos\Python\requirements.txt")
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRO: falha ao instalar pacotes Python." -ForegroundColor Red
    Pause-Final
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "Instalando/verificando pacotes R e kernel do R..."
& $Rscript (Join-Path $RaizProjeto "02_Codigos\R\instalar_pacotes.R")
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRO: falha ao instalar pacotes R." -ForegroundColor Red
    Pause-Final
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "==============================================="
Write-Host "Ambiente preparado com sucesso."
Write-Host "Agora rode os cadernos ou scripts manualmente."
Write-Host "==============================================="
Pause-Final
