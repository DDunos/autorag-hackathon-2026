# Installs the toolchain needed to build the MinSync embedding engine with CUDA.
# Does not touch the existing AutoRAG / MinSync CPU install.
$ErrorActionPreference = 'Continue'
$log = Join-Path $PSScriptRoot 'setup-gpu-build.log'
function Step($name, [scriptblock]$block) {
  "=== $name : start $(Get-Date -Format s)" | Tee-Object -FilePath $log -Append
  & $block 2>&1 | Tee-Object -FilePath $log -Append
  "=== $name : exit $LASTEXITCODE $(Get-Date -Format s)" | Tee-Object -FilePath $log -Append
}
Step 'vs-buildtools' { winget install --id Microsoft.VisualStudio.2022.BuildTools --source winget --accept-package-agreements --silent --override "--quiet --wait --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" }
Step 'rustup'        { winget install --id Rustlang.Rustup --source winget --accept-package-agreements --silent }
Step 'cuda-12.9'     { winget install --id Nvidia.CUDA --version 12.9 --source winget --accept-package-agreements --silent }
Step 'protobuf'      { winget install --id Google.Protobuf --source winget --accept-package-agreements --silent }
"ALL-INSTALL-STEPS-FINISHED" | Tee-Object -FilePath $log -Append
