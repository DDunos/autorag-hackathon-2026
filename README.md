# AutoRAG 해커톤 작업 공간

Build with Qwen: AutoRAG Hackathon 2026 (오픈소스 트랙) 준비 과정의 실험 스크립트, 측정 결과, 작업 노트입니다.

## 폴더

| 경로 | 내용 |
|------|------|
| `CONTINUE_PROMPT.md` | 해커톤 PR 작업을 이어갈 때 붙여 넣는 프롬프트 |
| `HANDOFF.md` | 다른 환경에서 이어갈 때 쓸 프롬프트, 현재 상태, 남은 일 |
| `DEMO.md` | 시연 순서와 리허설 결과 |
| `CLAUDE.md` | 작업 노트. 결정, 조사 결과, 측정값을 날짜순으로 기록 |
| `docs/` | 예시 문서 (NIST 공개 문서 3개). 출처와 라이선스는 `docs/README.md` |
| `eval/` | 10문항 질문, 기대 답, 결과 (`RESULTS.md`) |
| `tools/` | GPU 빌드, 임베딩/refresh 벤치, 10문항 실행 스크립트 (PowerShell) |
| `colab/` | Colab에서 로컬 Qwen 서버(llama.cpp, Ollama)를 띄우는 스크립트 |
| `engines/bench/` | 벤치 결과 (CSV, JSON)와 10문항 답변 원문 |
| `pr/` | AutoRAG 이슈 초안 (영어, 한국어)과 PR 코드 패치 (`pr/patches/`) |

## 주요 결과

- MinSync를 `--features cuda`로 빌드하면 RTX 4050 (6GB)에서 전체 `autorag refresh`가 약 10.5배 빨라짐 (616.0초 → 58.5초, 68개 문서, 3회 중앙값)
- 10문항: Qwen API 9/10, 로컬 Qwen4 (Colab L4, 3비트) 9/10. 상세는 `eval/RESULTS.md`

## 포함하지 않은 것

- API 키, 터널 주소가 든 설정 파일 (`.tools/`, `~/.autorag/`)
- AutoRAG 저장소 클론 (`AutoRAG/`, `AutoRAG-pr/`). 원본은 https://github.com/Marker-Inc-Korea/AutoRAG
- 직접 빌드한 엔진 바이너리와 빌드 캐시 (`engines/` 대부분)
- 저작권 문제로 삭제한 옛 예시 문서와 그 문서를 인용한 답변 기록
