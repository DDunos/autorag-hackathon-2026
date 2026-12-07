# Qwen(DashScope) 설정으로 autorag를 실행한다. 어떤 창에서 실행해도 키가 잡히게 한다.
# 사용 예: .\tools\qwen.ps1 search "질문"   /   .\tools\qwen.ps1 tui
if (-not $env:DASHSCOPE_API_KEY) {
    $env:DASHSCOPE_API_KEY = [Environment]::GetEnvironmentVariable('DASHSCOPE_API_KEY', 'User')
}
if (-not $env:DASHSCOPE_API_KEY) {
    Write-Error "DASHSCOPE_API_KEY가 없습니다. 사용자 환경변수에 먼저 등록하세요."
    exit 1
}
autorag @args --config "$HOME\.autorag\config.qwen.json"
exit $LASTEXITCODE
