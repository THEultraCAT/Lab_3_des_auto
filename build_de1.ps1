<#
.SYNOPSIS
Build the Terasic DE1 project from a clean checkout with Quartus II 13.0.
.EXAMPLE
.\build_de1.ps1 -AlteraRoot C:\altera\13.0 -Simulate
#>
param(
    [string]$AlteraRoot = 'C:\altera\13.0',
    [switch]$Simulate
)

$ErrorActionPreference = 'Stop'
$AlteraRoot = (Resolve-Path -LiteralPath $AlteraRoot).Path
$quartus = Join-Path $AlteraRoot 'quartus/bin64'
$qsys = Join-Path $AlteraRoot 'quartus/sopc_builder/bin/qsys-generate.exe'
$bash = Join-Path $AlteraRoot 'quartus/bin/cygwin/bin/bash.exe'
$shell = (Join-Path $AlteraRoot 'nios2eds/nios2_command_shell.sh').Replace('\', '/')

function Invoke-BuildTool([string]$Executable, [string[]]$Arguments) {
    & $Executable @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Executable exited with code $LASTEXITCODE."
    }
}

Push-Location -LiteralPath $PSScriptRoot
$previousShellOptions = $env:SHELLOPTS
try {
    Invoke-BuildTool $qsys @('nios_system.qsys', '--synthesis=VERILOG', '--simulation=VERILOG')
    $env:SHELLOPTS = 'igncr'
    Invoke-BuildTool $bash @($shell, 'bash', 'software/build.sh')

    Invoke-BuildTool (Join-Path $quartus 'quartus_map.exe') @('intersection_de1')
    Invoke-BuildTool (Join-Path $quartus 'quartus_fit.exe') @('intersection_de1')
    Invoke-BuildTool (Join-Path $quartus 'quartus_cdb.exe') @('--update_mif', 'intersection_de1')
    Invoke-BuildTool (Join-Path $quartus 'quartus_asm.exe') @('intersection_de1')
    Invoke-BuildTool (Join-Path $quartus 'quartus_sta.exe') @('intersection_de1')

    if ($Simulate) {
        $vsim = Join-Path $AlteraRoot 'modelsim_ase/win32aloem/vsim.exe'
        [void](New-Item -ItemType Directory -Force -Path 'results')
        Invoke-BuildTool $vsim @('-c', '-onfinish', 'exit', '-l', 'results/modelsim_verified.log', '-do', 'do sim/run.do')
    }
} finally {
    $env:SHELLOPTS = $previousShellOptions
    Pop-Location
}
