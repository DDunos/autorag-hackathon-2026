<!--
초안입니다. 아직 올리지 않았습니다. 올리기 전에 본인 말로 고쳐 주세요.
AI_POLICY.md는 사람이 손보지 않은 AI 작성 이슈를 닫을 수 있다고 합니다.
템플릿: Feature request. 제목은 아래 제안을 참고하세요.
-->

제목: [Feature Request] `autorag status`에 임베딩 실행 장치(cpu/cuda)를 표시하고, NVIDIA GPU가 쓰이지 않을 때 알려주기

**어떤 문제와 관련된 요청인가요?**

제 Windows 노트북(i7-13700H, RTX 4050 Laptop 6 GB)에서 `autorag refresh`가 느렸는데, AutoRAG만 봐서는 이유를 알 수 없었습니다. MinSync 데몬의 `/health`를 직접 호출하고 나서야 `"device":"cpu"`, `"build":{"features":[]}`인 것을 확인했습니다. 배포되는 MinSync 바이너리에 CUDA 빌드가 없어서 GPU가 전혀 쓰이지 않습니다.

어긋나는 점도 하나 있습니다. `src/minsync/hardware.ts`는 `nvidia-smi`가 8 GB 이상 GPU를 찾으면 dense 모델을 켭니다("full" 등급). 그런데 배포 바이너리는 그 dense 모델을 결국 CPU로 돌립니다. GPU가 가장 큰 사용자가 가장 느린 경로를 타게 됩니다.

`autorag status`는 backend, provider, model, dimension은 보여주지만 장치는 보여주지 않습니다. GPU가 있는데 쉬고 있다는 것도, 어떻게 해야 하는지도 알려주지 않습니다.

MinSync를 `cargo install minsync --locked --features cuda`로 직접 빌드하니(0.7.6, 0.7.10 둘 다 소스 수정 없이) 알아서 `cuda:0`을 골랐습니다 (`/health`가 `"device":"cuda:0"`, `"build":{"features":["cuda"]}`, dtype bf16 응답). 같은 텍스트 64개(각 약 600자)를 `minsync serve`로 측정한 결과입니다.

| 빌드 | dense (Qwen3-Embedding-0.6B) | sparse (KURE-Sparse-nano) | VRAM |
|---|---|---|---|
| 릴리스 (cpu) | 28.4 s | 24.6 s | - |
| `--features cuda` | 1.51 s | 2.34 s | 약 1.4 GB / 약 0.9 GB |

main(82c7a6b)에서 전체 `autorag refresh`도 쟀습니다. 이 저장소의 `docs/`(68개 파일)를 빈 색인에서 시작, `sparse+bm25` 등급, MinSync 0.7.10을 `--features cuda` 있이/없이 빌드, 각 3회입니다.

| 빌드 | 장치 | 3회 | 중앙값 |
|---|---|---|---|
| 기본 | cpu | 739.5 / 616.0 / 601.0 s | 616.0 s |
| `--features cuda` | cuda:0 | 59.8 / 58.5 / 58.4 s | 58.5 s |

약 10.5배입니다. PC 한 대, 문서 세트 하나 기준이고 dense 등급은 재지 않았습니다.

**원하는 해결 방법**

AutoRAG 쪽만 건드리는 작은 변경입니다. 임베딩 백엔드, 설치기, 의존성은 바꾸지 않습니다.

1. `autorag status`(와 `--json`)에 MinSync가 `/health`로 이미 알려주는 장치와 빌드 feature를 표시합니다. 예: `device: cpu (build features: none)`
2. `nvidia-smi`가 CUDA GPU를 찾았는데(`src/minsync/hardware.ts`가 이미 확인함) 엔진이 CPU로 돌 때 진단을 냅니다. 예: `embedding-cpu-only`. 이유를 설명하고 문서 페이지로 연결합니다.
3. 문서 페이지를 추가합니다. 지금 GPU로 색인하는 방법(CUDA로 빌드한 `minsync`를 PATH에 두기. `binary.ts`가 이미 PATH를 먼저 봄. 또는 `minSync.embedder`를 GPU TEI/OpenAI 호환 서버로 지정)과 위 수치를 담습니다.

테스트는 문구가 아니라 파싱된 값(`device`, `features`, 진단 id)을 확인합니다.

**검토한 다른 방법**

- GPU와 툴체인이 있을 때 `cargo install minsync --features cuda`를 실행하는 설치기 opt-in 옵션. 범위가 크고 설치 동작을 건드립니다. 원하실 때만 하겠습니다.
- `MINSYNC_DENSE_MIN_CUDA_VRAM_MIB`(8000) 낮추기. 제 6 GB GPU에서 dense 모델은 약 1.4 GB만 썼습니다. 다만 8 GB 기준의 근거를 몰라서 제외했습니다.
- GPU 프리빌트 바이너리는 MinSync 쪽 일입니다(NomaDamas/MinSync#111).

**추가 정보**

PR을 열기 전에 여쭙니다.
1. 장치 표시와 진단 추가가 AGENTS.md의 "embedding backend change"(Ask first)에 해당하나요, 아니면 바로 PR을 내도 되나요?
2. 선호하는 진단 id와 문서 위치가 있나요?
3. dense 등급의 VRAM 8 GB 기준에는 어떤 이유가 있나요?

코드 분석과 벤치마크 실행에 Claude Code를 사용했고, 수치는 제가 직접 확인했습니다.
