param([string]$Excel)
$ErrorActionPreference = 'Stop'
$proyecto = Split-Path $PSScriptRoot -Parent
if (!$Excel) { $Excel = Join-Path $proyecto '..\..\Capiz UC.xlsx' }
$excelRuta = (Resolve-Path -LiteralPath $Excel).Path
$generador = Join-Path $proyecto 'UC_ROM\generar_control.py'

# El runtime de Codex incluye Python aunque el lanzador "py" este sin configurar.
$runtime = Get-AppxPackage -Name 'OpenAI.CodexPrimaryRuntime*' |
    Sort-Object Version -Descending |
    ForEach-Object { Join-Path $_.InstallLocation 'dependencies\python\python.exe' } |
    Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (!$runtime) {
    $instalado = 'C:\Program Files\WindowsApps\OpenAI.CodexPrimaryRuntime.v26-1123-915-0_26.1123.915.0_x64__3k8sg7r9htsxt\dependencies\python\python.exe'
    if (Test-Path -LiteralPath $instalado) { $runtime = $instalado }
    else { $runtime = (Get-Command python -ErrorAction Stop).Source }
}
$copiaExcel = [IO.Path]::GetTempFileName()
try {
    Copy-Item -LiteralPath $excelRuta -Destination $copiaExcel -ErrorAction Stop
    & $runtime $generador $copiaExcel
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo convertir el Excel.' }
} finally {
    Remove-Item -LiteralPath $copiaExcel
}

$ghdl = 'C:\ghdl-0.31-mcode-win32\ghdl-0.31-mcode-win32\bin\ghdl.exe'
if (!(Test-Path -LiteralPath $ghdl)) { $ghdl = (Get-Command ghdl).Source }
$biblioteca = Join-Path $proyecto 'work.ghdl'
$null = New-Item -ItemType Directory -Path $biblioteca -Force
$fuentes = foreach ($m in @('PC','MEM_P','IR','MAR','MEM_D','registros','ALU','REG_FLAGS','UC_ROM','UC','CPU_UC','PUERTOS_IO','CPU_IO')) {
    Join-Path $proyecto "$m\$m.vhd"
}
$pruebas = @(
    @{ Entidad = 'CPU_UC_tb'; Carpeta = $PSScriptRoot; Onda = 'CPU_UC.vcd' }
    @{ Entidad = 'PUERTOS_IO_tb'; Carpeta = (Join-Path $proyecto 'PUERTOS_IO'); Onda = 'PUERTOS_IO.vcd' }
)
$bancos = foreach ($prueba in $pruebas) {
    Join-Path $prueba.Carpeta ($prueba.Entidad + '.vhd')
}
& $ghdl -a --std=93 "--workdir=$biblioteca" @fuentes @bancos
if ($LASTEXITCODE -ne 0) { throw 'Error al compilar los modulos.' }
foreach ($prueba in $pruebas) {
    $onda = Join-Path $prueba.Carpeta $prueba.Onda
    & $ghdl -r --std=93 "--workdir=$biblioteca" $prueba.Entidad --assert-level=error "--vcd=$onda"
    if ($LASTEXITCODE -ne 0) { throw "Error durante la simulacion de $($prueba.Entidad)." }
    Write-Host "Onda guardada en $onda"
}
