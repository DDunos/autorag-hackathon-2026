# 시연 순서 (2026-12-10)

리허설: 2026-12-09 밤, 이 PC에서 직접 실행한 결과 기준.

## 0. 무대 오르기 전 (10분 전)

1. **새 PowerShell 창**을 연다 (키를 바꾸기 전에 열린 창은 옛 키를 쥐고 있을 수 있음. `tools\qwen.ps1`이 이제 저장된 키를 먼저 쓰도록 고쳐 두었다)
2. 폴더 이동
   ```powershell
   cd C:\Users\SSAFY\Desktop\autorag
   ```
3. API 연결 확인. `health: ok`가 나오면 된다 (약 10~30초)
   ```powershell
   .\tools\qwen.ps1 health
   ```
4. Qwen4(Colab) 확인. 런타임이 살아 있으면 `{"status":"ok"}`
   ```powershell
   .\.tools\colab-venv\Scripts\colab.exe ssh --force -s qwen4 -i .tools\colab_ssh_key -- curl -s localhost:11434/health
   ```
   - 런타임이 끊겼으면: `colab\AutoRag_Qwen4_L4.ipynb`를 Colab에서 L4로 실행 → 나온 터널 주소를 `.tools\config.local-qwen4.json`의 `baseUrl` 세 곳에 `<주소>/v1`로 넣는다. 모델 받는 데 5분 정도
5. 화면 글자 크게 (Ctrl + 마우스 휠)

## 1. 색인 상태 보여주기 (약 5초)

```powershell
.\tools\qwen.ps1 status
```
가리킬 곳: `status: success`, `stale: false` → 문서 3개(NIST AI RMF, CSF 2.0, SP 800-207)가 이미 색인되어 있음.

`embedding-unavailable` 경고가 같이 나오는데, 키워드 검색으로 잘 동작하니 넘어간다. 질문 나오면 "임베딩 데몬은 꺼 둔 상태, 키워드+sparse로도 정답" 정도로.

## 2. GPU 색인 속도 (라이브 X, 표로 보여주기)

전체 refresh는 라이브로 돌리지 않는다. PDF 3개를 새로 색인하면 GPU 빌드로도 4분 넘게 걸린다(리허설 263.7초, 파싱 시간 포함).

보여줄 표 (AutoRAG `docs/` 68개 문서, 3회 중앙값, MinSync 0.7.10):

| 엔진 빌드 | 장치 | 전체 refresh |
|-----------|------|--------------|
| 기본 (릴리스와 같은 CPU 빌드) | cpu | 616초 |
| `--features cuda` 직접 빌드 | cuda:0 (RTX 4050 6GB) | **58.5초 (약 10.5배)** |

임베딩만 보면 dense 18.8배, sparse 10.5배 (64개 기준 28.4초 → 1.51초). VRAM은 1.4GB만 써서 6GB 노트북 GPU로 충분 → 이게 PR의 근거.

## 3. Qwen API로 질문 (Qwen3.7-plus + 판단 Qwen3.8-flash)

질문마다 1~2분. 답이 나오는 동안 무엇을 하는지 설명한다 (질문 분해 → 검색 → 답 검증).

**질문 A (정답 확인용, 71초)**
```powershell
.\tools\qwen.ps1 search "NIST CSF 2.0에서 Respond(RS) 기능에 속하는 카테고리 이름과 식별자를 모두 알려줘."
```
가리킬 곳: 표의 RS.MA / RS.AN / RS.CO / RS.MI 4개 (정답), 맨 아래 출처 `page 27, Appendix A. CSF Core`.

**질문 B (다른 문서, 59초)**
```powershell
.\tools\qwen.ps1 search "NIST SP 800-207이 소개하는 제로 트러스트 배치(deployment) 모델 4가지는 뭐야?"
```
가리킬 곳: Device Agent/Gateway, Enclave, Resource Portal, Device Application Sandboxing 4개와 절 번호(3.2.1~3.2.4), 출처 `NIST.SP.800-207 page 22-23`.

**질문 C (문서에 없는 것, 119초. 시간이 남을 때만)**
```powershell
.\tools\qwen.ps1 search "세 문서 중 한국 개인정보보호법(PIPA)을 언급한 문서는 어떤 거야?"
```
가리킬 곳: 마지막 굵은 줄 "어느 곳에서도 언급하지 않습니다" + 키워드 8종을 찾아봤다는 설명. 지어내지 않는다는 점.
주의: 2분 걸리고 중간에 "Search for ..." 줄이 길게 찍힌다. 시간이 빠듯하면 뺀다.

## 4. 로컬 Qwen4 (Colab L4, 오픈 가중치 Qwen4-35B-A3B 3비트)

질문 B를 그대로 다시 묻는다 (리허설 114초, 정답 4개, 깔끔한 한국어):
```powershell
.\tools\qwen4.ps1 search "NIST SP 800-207이 소개하는 제로 트러스트 배치(deployment) 모델 4가지는 뭐야?"
```
가리킬 곳: API 버전과 같은 4개, 같은 출처(page 22-23) → 외부 API 없이 내 GPU 서버로도 같은 RAG가 된다. 오히려 §3.1의 접근 방식 3가지와 헷갈리지 말라는 설명까지 붙었다.
약점(솔직히 말하기): API보다 약 2배 느리다. 질문 A로 물었을 때는 "인cident", "支援" 같은 영어/중국어 조각이 섞였다 (3비트 양자화). 그래서 무대에서는 질문 B를 쓴다.

시간이 없으면 미리 돌려 둔 결과 `engines\bench\demo-rehearsal\qwen4-q3.txt`를 열어 보여준다.

## 5. 마무리 멘트 거리

- PR: `autorag status`/TUI에 실행 장치(cpu/cuda) 표시, GPU가 있는데 CPU로 돌면 `embedding-cpu-only` 경고, GPU 색인 가이드 문서
- 근거: 같은 PC에서 refresh 616초 → 58.5초

## 문제가 생기면

| 증상 | 대처 |
|------|------|
| `401 Invalid API-key` | 새 PowerShell 창에서 다시. 그래도 안 되면 `[Environment]::GetEnvironmentVariable('DASHSCOPE_API_KEY','User')`가 새 키인지 확인 |
| 질문이 2분 넘게 안 끝남 | Ctrl+C 후 리허설 결과 파일을 보여준다: `engines\bench\demo-rehearsal\q1.txt`, `q3.txt`, `q5.txt` |
| Qwen4 연결 실패 (터널 주소 바뀜/런타임 끊김) | 4번 생략하고 `qwen4-q3.txt`를 보여준다 |
| 인터넷 불안정 | 전부 결과 파일로 진행. 색인 상태(1번)와 표(2번)는 오프라인으로 가능 |

## 하지 말 것

- `autorag init --force` (설정이 지워진다)
- 무대에서 전체 refresh 돌리기
- 키를 화면에 찍기 (`$env:DASHSCOPE_API_KEY` 출력 금지)
