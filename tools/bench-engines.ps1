# Benchmarks dense + sparse embedding speed for three MinSync builds (cpu default, mkl, cuda).
# Read-only with respect to the AutoRAG index: only starts temporary loopback servers and stops them.
param([string[]]$Variants = @('cpu','mkl','cuda'), [int]$N = 64, [int]$Runs = 2)
$ErrorActionPreference = 'Stop'
$root = 'C:\Users\SSAFY\Desktop\autorag'
$ws = Join-Path $root '.autorag\minsync'
$out = Join-Path $root 'engines\bench'
New-Item -ItemType Directory -Force $out | Out-Null
$bins = @{
  cpu  = Join-Path $root '.autorag\bin\minsync.exe'
  mkl  = Join-Path $root 'engines\mkl\bin\minsync.exe'
  cuda = Join-Path $root 'engines\cuda\bin\minsync.exe'
}
$env:Path = 'C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9\bin;' + $env:Path
$texts = 1..$N | ForEach-Object { "SSAFY RACE test sentence number $_ about tracks, obstacles, steering and throttle control in the simulator. " * 6 }
$body = @{ inputs = $texts } | ConvertTo-Json
$warm = @{ inputs = @('warm up one', 'warm up two') } | ConvertTo-Json
$results = @()
$port = 47810
foreach ($v in $Variants) {
  foreach ($kind in 'dense','sparse') {
    $port++
    $state = Join-Path $out "state-$v-$kind"
    if (Test-Path $state) { Remove-Item -Recurse -Force $state }
    $log = Join-Path $out "serve-$v-$kind.log"
    $args = @('serve','-v','--port',"$port",'--state-dir',$state,'--idle-timeout','300')
    if ($kind -eq 'sparse') { $args += '--sparse' }
    $p = Start-Process -FilePath $bins[$v] -ArgumentList $args -WorkingDirectory $ws -RedirectStandardOutput $log -RedirectStandardError "$log.err" -PassThru -WindowStyle Hidden
    $health = $null; $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($sw.Elapsed.TotalSeconds -lt 180 -and -not $p.HasExited) {
      Start-Sleep -Milliseconds 500
      try { $health = Invoke-RestMethod -Uri "http://127.0.0.1:$port/health" -TimeoutSec 3; break } catch {}
    }
    $loadSec = [math]::Round($sw.Elapsed.TotalSeconds, 1)
    if ($null -eq $health) {
      $err = (Get-Content "$log.err" -Tail 5 -ErrorAction SilentlyContinue) -join ' | '
      $results += [pscustomobject]@{ variant=$v; kind=$kind; device='FAILED'; features=''; loadSec=$loadSec; runs=''; bestSec=''; perSec=''; cpuSec=''; gpuMemMiB=''; note=$err }
      if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
      continue
    }
    $ep = if ($kind -eq 'sparse') { 'embed_sparse' } else { 'embed' }
    $uri = "http://127.0.0.1:$port/$ep"
    try {
      Invoke-WebRequest -UseBasicParsing -Method Post -Uri $uri -ContentType 'application/json' -Body $warm -TimeoutSec 300 | Out-Null
      $cpu0 = (Get-Process -Id $p.Id).CPU
      $times = @()
      foreach ($r in 1..$Runs) {
        $t = [Diagnostics.Stopwatch]::StartNew()
        Invoke-WebRequest -UseBasicParsing -Method Post -Uri $uri -ContentType 'application/json' -Body $body -TimeoutSec 600 | Out-Null
        $times += [math]::Round($t.Elapsed.TotalSeconds, 2)
      }
      $cpu1 = (Get-Process -Id $p.Id).CPU
      $gpuMem = (& nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits) -join ''
      $best = ($times | Measure-Object -Minimum).Minimum
      $results += [pscustomobject]@{ variant=$v; kind=$kind; device=$health.device; features=($health.build.features -join '+'); loadSec=$loadSec; runs=($times -join '/'); bestSec=$best; perSec=[math]::Round($N/$best,1); cpuSec=[math]::Round(($cpu1-$cpu0)/$Runs,1); gpuMemMiB=$gpuMem.Trim(); note='' }
    } catch {
      $results += [pscustomobject]@{ variant=$v; kind=$kind; device=$health.device; features=($health.build.features -join '+'); loadSec=$loadSec; runs=''; bestSec=''; perSec=''; cpuSec=''; gpuMemMiB=''; note=$_.Exception.Message }
    }
    Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
  }
}
$results | Export-Csv -NoTypeInformation -Encoding utf8 (Join-Path $out 'results.csv')
$results | Format-Table -AutoSize | Out-String -Width 250
