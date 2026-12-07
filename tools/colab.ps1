# Colab에 띄운 Ollama(qwen3:8b) 설정으로 autorag를 실행한다.
# 사용 예: .\tools\colab.ps1 search "질문"   /   .\tools\colab.ps1 tui
# Colab 터널 주소가 바뀌면 ~/.autorag/config.colab.json의 baseUrl 세 곳을 새 주소 + /v1로 바꾼다.
# Ollama는 키를 검사하지 않지만 AutoRAG가 키 환경변수를 요구하므로 가짜 값을 넣는다.
$env:COLAB_OLLAMA_API_KEY = "ollama"
autorag @args --config "$HOME\.autorag\config.colab.json"
exit $LASTEXITCODE
