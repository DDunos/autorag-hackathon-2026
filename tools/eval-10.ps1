# Runs the test questions (eval\questions.txt) with one AutoRAG config and records time and answer text.
# Usage: .\tools\eval-10.ps1 -Config "$HOME\.autorag\config.qwen.json" -Name qwen-api
param(
    [Parameter(Mandatory)] [string] $Config,
    [Parameter(Mandatory)] [string] $Name,
    # Question numbers to run (1-based). Default: all. Does not rewrite summary.csv when set.
    [int[]] $Only = @()
)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
foreach ($k in 'DASHSCOPE_API_KEY', 'COLAB_OLLAMA_API_KEY') {
    # The user-level value wins: a shell opened before the key was replaced still holds the old one.
    $v = [Environment]::GetEnvironmentVariable($k, 'User')
    if ($v) { Set-Item "env:$k" $v }
}
if (-not $env:COLAB_OLLAMA_API_KEY) { $env:COLAB_OLLAMA_API_KEY = 'ollama' }

# Questions: one per line in eval\questions.txt (expected answers in eval\README.md).
$questions = @(Get-Content -Encoding utf8 (Join-Path $PSScriptRoot '..\eval\questions.txt') | Where-Object { $_.Trim() })
$out = Join-Path $PSScriptRoot "..\engines\bench\eval-$Name"
New-Item -ItemType Directory -Force $out | Out-Null
$rows = @()
for ($i = 0; $i -lt $questions.Count; $i++) {
    if ($Only.Count -gt 0 -and $Only -notcontains ($i + 1)) { continue }
    $q = $questions[$i]
    $file = Join-Path $out ("q{0:D2}.txt" -f ($i + 1))
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $text = & autorag search $q --config $Config 2>&1 | Out-String
    $sw.Stop()
    $code = $LASTEXITCODE
    $secs = [math]::Round($sw.Elapsed.TotalSeconds, 1)
    Set-Content -Encoding utf8 $file ("Q: " + $q + "`nexit: " + $code + "`nseconds: " + $secs + "`n`n" + $text)
    $rows += [pscustomobject]@{ n = $i + 1; seconds = [math]::Round($sw.Elapsed.TotalSeconds, 1); exit = $code; question = $q }
    Write-Host ("q{0:D2} {1,6:N1}s exit {2}" -f ($i + 1), $sw.Elapsed.TotalSeconds, $code)
}
if ($Only.Count -eq 0) { $rows | Export-Csv -Encoding utf8 -NoTypeInformation (Join-Path $out 'summary.csv') }
Write-Host "EVAL-DONE $out"
