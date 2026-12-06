<#
.SYNOPSIS
    Build, test and run the Downhill MTB Connect IQ app.

.DESCRIPTION
    build  Compile bin\DownhillMtb-<device>.prg, signed with your developer key.
    test   Compile the unit-test build and run every (:test) function in the simulator.
    run    Build, then launch the app in the simulator.

    The developer key is never stored in the repo. Its path comes from (first match wins):
      1. -KeyPath
      2. the GARMIN_DEV_KEY environment variable
      3. the first line of .dev-key-path in the repo root (gitignored)

    The SDK comes from CIQ_SDK_HOME, else the SDK Manager's current SDK.

.EXAMPLE
    .\build.ps1 test
    .\build.ps1 build -Device fenix7
#>
param(
    [Parameter(Position = 0)]
    [ValidateSet('build', 'test', 'run')]
    [string]$Command = 'build',
    [string]$Device = 'fenix7',
    [string]$KeyPath
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$binDir = Join-Path $root 'bin'

function Get-SdkBin {
    $sdk = $env:CIQ_SDK_HOME
    if (-not $sdk) {
        $cfg = Join-Path $env:APPDATA 'Garmin\ConnectIQ\current-sdk.cfg'
        if (-not (Test-Path $cfg)) { throw "Connect IQ SDK not found. Set CIQ_SDK_HOME or install an SDK with the SDK Manager." }
        $sdk = (Get-Content $cfg -Raw).Trim()
    }
    $bin = Join-Path $sdk 'bin'
    if (-not (Test-Path (Join-Path $bin 'monkeyc.bat'))) { throw "monkeyc not found in $bin" }
    return $bin
}

function Get-KeyPath {
    $path = $KeyPath
    if (-not $path) { $path = $env:GARMIN_DEV_KEY }
    $localCfg = Join-Path $root '.dev-key-path'
    if (-not $path -and (Test-Path $localCfg)) { $path = (Get-Content $localCfg -TotalCount 1).Trim() }
    if (-not $path) { throw "No developer key configured. Set GARMIN_DEV_KEY or write the key's path to .dev-key-path (see README)." }
    if (-not (Test-Path $path)) { throw "Developer key not found at '$path'." }
    return $path
}

function Invoke-Compile([string]$output, [switch]$UnitTest) {
    $bin = Get-SdkBin
    New-Item -ItemType Directory -Force $binDir | Out-Null
    $compileArgs = @('-f', (Join-Path $root 'monkey.jungle'), '-d', $Device, '-o', $output, '-y', (Get-KeyPath), '-l', '3', '-w')
    if ($UnitTest) { $compileArgs += '-t' }
    & (Join-Path $bin 'monkeyc.bat') @compileArgs
    if ($LASTEXITCODE -ne 0) { throw "monkeyc failed (exit $LASTEXITCODE)." }
}

function Start-Simulator {
    if (Get-Process simulator -ErrorAction SilentlyContinue) { return }
    Start-Process (Join-Path (Get-SdkBin) 'simulator.exe')
    # monkeydo needs the simulator to be listening before it can push an app.
    Start-Sleep -Seconds 5
}

function Invoke-MonkeyDo([string]$prg, [string[]]$extra) {
    $monkeydo = Join-Path (Get-SdkBin) 'monkeydo.bat'
    & $monkeydo $prg $Device @extra 2>&1 | Tee-Object -Variable output | Out-Host
    return ($output | Out-String)
}

switch ($Command) {
    'build' {
        $prg = Join-Path $binDir "DownhillMtb-$Device.prg"
        Invoke-Compile $prg
        Write-Host "Built $prg"
    }
    'run' {
        $prg = Join-Path $binDir "DownhillMtb-$Device.prg"
        Invoke-Compile $prg
        Start-Simulator
        & (Join-Path (Get-SdkBin) 'monkeydo.bat') $prg $Device
    }
    'test' {
        $prg = Join-Path $binDir "DownhillMtb-$Device-test.prg"
        Invoke-Compile $prg -UnitTest
        Start-Simulator
        $result = Invoke-MonkeyDo $prg @('/t')
        # monkeydo exits 0 even when tests fail, so judge by the runner's summary line.
        if ($result -cnotmatch 'PASSED \(passed=[1-9]\d*, failed=0, errors=0\)') {
            Write-Error 'Unit tests failed.'
            exit 1
        }
        Write-Host 'Unit tests passed.'
    }
}
