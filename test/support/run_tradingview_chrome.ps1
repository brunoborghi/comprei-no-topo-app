# Flutter 3.50.3 on Windows checks a backslash path against "canvaskit/".
# Provide the four assets through the runner's fallback static test directory.
param([string]$Test = 'test/tradingview_web_lifecycle_test.dart')
$ErrorActionPreference = 'Stop'
$flutter = (Get-Command flutter.bat -CommandType Application | Select-Object -First 1).Source
$sdk = Split-Path -Parent (Split-Path -Parent $flutter)
$source = Join-Path $sdk 'bin/cache/flutter_web_sdk/canvaskit'
$tests = Split-Path -Parent $PSScriptRoot
$destination = Join-Path $tests 'canvaskit'
$chromium = Join-Path $destination 'chromium'
$copies = [System.Collections.Generic.List[string]]::new()

# Never reuse or clean up a pre-existing directory.
if (Test-Path -LiteralPath $destination) { throw "A pasta $destination já existe." }
New-Item -ItemType Directory -Path $destination | Out-Null
try {
    New-Item -ItemType Directory -Path $chromium | Out-Null
    foreach ($asset in @('canvaskit.js', 'canvaskit.wasm', 'chromium/canvaskit.js', 'chromium/canvaskit.wasm')) {
        $copy = Join-Path $destination $asset
        [System.IO.File]::Copy((Join-Path $source $asset), $copy)
        $copies.Add($copy)
    }
    Push-Location -LiteralPath (Split-Path -Parent $tests)
    try {
        & $flutter test --platform chrome --no-pub -r expanded $Test
        $result = $LASTEXITCODE
    } finally {
        Pop-Location
    }
} finally {
    foreach ($copy in $copies) { Remove-Item -LiteralPath $copy }
    # Directory.Delete without recursion fails safely on unexpected contents.
    [System.IO.Directory]::Delete($chromium)
    [System.IO.Directory]::Delete($destination)
}
exit $result
