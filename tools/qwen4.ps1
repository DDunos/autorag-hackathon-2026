# Colab에 띄운 로컬 Qwen4(llama.cpp) 설정으로 autorag를 실행한다.
# 사용 예: .\tools\qwen4.ps1 search "질문"
# 터널 주소가 바뀌면 .tools\config.local-qwen4.json의 baseUrl 세 곳을 바꾼다.
# llama-server는 키를 검사하지 않지만 AutoRAG가 키 환경변수를 요구하므로 가짜 값을 넣는다.
$env:COLAB_OLLAMA_API_KEY = "local"
autorag @args --config "$PSScriptRoot\..\.tools\config.local-qwen4.json"
exit $LASTEXITCODE