# Measures a full `autorag refresh` (cold index) with a given MinSync binary.
# Isolated: its own config file and workspace under engines\bench\refresh, never ~/.autorag/config.json.
# Usage: .\tools\bench-refresh.ps1 -Engine cuda -EngineBin engines\cuda-0.7.10\bin -Tier sparse -Runs 3
param(
    [Parameter(Mandatory)] [string] $Engine,      # label: cpu / cuda
    [Parameter(Mandatory)] [string] $EngineBin,   # folder holding minsync.exe
    [ValidateSet('sparse', 'full')] [string] $Tier = 'sparse',
    [int] $Runs = 3,
    [string] $Corpus = 'C:\Users\SSAFY\Desktop\autorag\AutoRAG-pr\docs',
    [string] $Cli = 'C:\Users\SSAFY\Desktop\autorag\AutoRAG-pr\dist\cli\index.js'
)
$ErrorActionPreference = 'Stop'
$root = 'C:\Users\SSAFY\Desktop\autorag\engines\bench\refresh'
$bin = (Resolve-Path $EngineBin).Path
$env:Path = "$bin;" + $env:Path
$found = (Get-Command minsync).Source
if ((Split-Path $found) -ne $bin) { throw "minsync on PATH is $found, expected $bin" }
$version = (& minsync --version) -join ' '

# full = dense + SPLADE + BM25 (force the tier the hardware check would pick on an >= 8 GB GPU)
if ($Tier -eq 'full') {
    $env:AUTORAG_HARDWARE_OVERRIDE = '{"platform":"win32","arch":"x64","cores":20,"totalRamBytes":34359738368,"cudaGpus":[{"name":"bench","vramMib":16000}]}'
} else {
    Remove-Item env:AUTORAG_HARDWARE_OVERRIDE -ErrorAction SilentlyContinue
}

$results = @()
for ($i = 1; $i -le $Runs; $i++) {
    # A fresh workspace per run: a finished refresh leaves helper processes (Everything, the embedding
    # daemon) holding files in the old one, so it cannot be deleted and reused.
    $stamp = Get-Date -Format 'HHmmss'
    $ws = Join-Path $root "$Engine-$Tier-ws-$i-$stamp"
    $cfg = Join-Path $root "$Engine-$Tier-$i-$stamp.json"
    New-Item -ItemType Directory -Force $ws | Out-Null
    node $Cli init --config $cfg --workspace $ws --search-paths $Corpus *> (Join-Path $root "$Engine-$Tier-init.log")
    if ($LASTEXITCODE -ne 0) { throw "init failed, see $Engine-$Tier-init.log" }
    $log = Join-Path $root ("{0}-{1}-run{2}.log" -f $Engine, $Tier, $i)
    $sw = [Diagnostics.Stopwatch]::StartNew()
    node $Cli refresh --config $cfg *> $log
    $code = $LASTEXITCODE
    $sw.Stop()
    $row = [pscustomobject]@{ engine = $Engine; tier = $Tier; run = $i; seconds = [math]::Round($sw.Elapsed.TotalSeconds, 1); exit = $code; minsync = $version }
    $results += $row
    Write-Host ("{0} {1} run{2}: {3:N1}s exit {4}" -f $Engine, $Tier, $i, $sw.Elapsed.TotalSeconds, $code)
}
$csv = Join-Path $root 'results.csv'
$results | Export-Csv -Append -Encoding utf8 -NoTypeInformation $csv
$sorted = $results | Sort-Object seconds
Write-Host ("BENCH-DONE {0} {1} median {2}s" -f $Engine, $Tier, $sorted[[math]::Floor($sorted.Count / 2)].seconds)
