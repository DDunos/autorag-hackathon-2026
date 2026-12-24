# Build with Qwen: AutoRAG Hackathon 2026 — 작업 노트

이 폴더(`C:\Users\SSAFY\Desktop\autorag`)는 해커톤 준비용 작업 공간이다. Claude와 장기적으로 함께 작업하기 위한 기준 문서로, 결정과 실험 결과가 생기면 계속 갱신한다.

## 0. 확정된 결정

- **2026-11-28 확정: 1번 트랙(오픈소스 트랙)으로 참가한다.** AutoRAG Agent 저장소(`AutoRAG/`)에 PR을 기여하는 것이 목표다.
- 이후 모든 작업(주제 선정, 실험, 신청서, 구현)은 오픈소스 트랙 기준으로 진행한다. 자유 주제 트랙 아이디어는 참고용으로만 남긴다.
- 구체적인 PR 주제는 아직 미확정. 유력 후보는 "색인 시 GPU 사용"(사용자 제안)과 "Qwen provider 지원 + eval 명령" (3번, 6번 항목 참고)
- 기여 시 `AutoRAG/AGENTS.md`, `AutoRAG/CONTRIBUTING.md`, `AutoRAG/AI_POLICY.md` 규칙을 따른다 (DCO sign-off, `bun run check && bun run lint && bun run typecheck`, worktree 금지, 새 런타임 의존성은 사전 문의)

## 1. 해커톤 요약

- 행사: Build with Qwen: AutoRAG Hackathon 2026 (소개: https://luma.com/pcd9sjr8)
- 일시/장소: 2026-12-10, 서울 COEX
- **참가 신청 마감: 2026-11-29 23:59 KST**
- 트랙
  - 오픈소스 트랙: AutoRAG Agent 저장소에 PR 기여
  - 자유 주제 트랙: RAG 기반 서비스 자유 개발
  - Qwen API 또는 AutoRAG Agent 활용 시 가산점
- 제출물 (당일 18:00 마감)
  - 오픈소스: PR 링크 + 데모 영상
  - 자유 주제: GitHub 저장소 + 데모 영상
- 심사: 트랙별 본선 5팀, 3분 피치. AutoRAG 사용 경험과 검증 가능한 계획을 선호

## 2. AutoRAG Agent 개요

- 저장소: https://github.com/Marker-Inc-Korea/AutoRAG
- AutoRAG 2.0은 "librarian" 에이전트(Node/Bun 기반 CLI). 예전 Python 최적화 도구는 `legacy/` 폴더에 있음
- 요구사항: Node 24+ 또는 Bun 1.2+
- 기본 사용법
  ```
  npm install -g @autorag/librarian
  autorag init --search-paths <폴더>
  autorag refresh
  autorag tui        # 안에서 /login, /model
  autorag search "질문"
  ```
- PDF, HWP 등 로컬 문서를 인덱싱해 질의응답

## 3. 후보 주제

### 오픈소스 트랙
- Qwen 모델 provider 지원 추가
- 검색 품질 평가(eval) 명령 추가
- 새 커넥터 (Notion, Google Drive 등)
- 한국어 검색 개선 (형태소/토크나이저 등)
- 파서 확장 (새 문서 포맷)

#### 유력 후보: 색인(refresh) 시 GPU 사용 (2026-11-29 사용자 제안)

- 문제의식: 임베딩이 CPU로만 돌아서 문서가 많아지면 `autorag refresh`가 오래 걸린다. 색인할 때 GPU를 쓰게 하자.
- 근거 (이 PC에서 직접 측정, 6번 항목 "CPU/GPU 사용 진단" 참고)
  - 약 600자 텍스트 64개 임베딩에 CPU로 28.2초 (약 9.5코어 사용). 청크 1개당 약 0.44초
  - RTX 4050 Laptop (VRAM 6GB)은 전혀 사용되지 않음. 엔진 `/health`가 `"device":"cpu"`, `"build":{"features":[]}` 응답 (CUDA 없이 빌드된 minsync 0.7.6 / inl-server 0.3.4)
  - 코드(`AutoRAG/src/minsync/hardware.ts`)는 CUDA VRAM 8GB 이상만 dense 등급으로 인정. 6GB급 노트북 GPU는 기준 미달
  - Qwen3-Embedding-0.6B는 1.19GB 모델이라 6GB VRAM에도 충분히 올라갈 것으로 예상 (미검증)
- 구현 전에 확인할 것
  - 임베딩 엔진은 AutoRAG 저장소가 아니라 MinSync / im-not-llm(Rust) 소유. GPU 빌드가 따로 배포되는지, AutoRAG 쪽 PR만으로 가능한 범위가 어디까지인지 (설치기 `src/minsync/installer.ts`가 받는 바이너리 선택, VRAM 기준 완화, `autorag status`에 실행 장치 표시 등)
  - 임베딩 백엔드 변경은 AGENTS.md의 "Ask first" 항목. 메인테이너에게 이슈로 먼저 문의 필요
  - 대안: 원격/로컬 GPU 임베딩 서버를 `minSync.embedder`(TEI/OpenAI 호환)로 연결하는 경로는 이미 지원됨. GPU TEI 서버 연동 가이드 + 벤치마크로 좁힐 수도 있음
- 데모 아이디어: 같은 문서 세트로 CPU 대 GPU refresh 시간 비교 (검증 가능한 수치)

##### 범위 조사 결과 (2026-11-29, 저장소 main c652f59 / librarian 2.16.0 / minsync 0.7.6 기준)

확인된 사실
- 임베딩 연산은 전부 MinSync(Rust, `NomaDamas/MinSync`)와 그 안의 im-not-llm(`NomaDamas/im-not-llm`, crate `inl-server`)이 수행. AutoRAG(TypeScript)는 바이너리를 설치하고, 설정 파일(`.minsync/config.toml`)을 쓰고, `minsync sync/query/serve`를 실행할 뿐
- **GPU 지원은 엔진에 이미 있다.** crates.io 기준 `minsync 0.7.6`의 feature: `cuda`, `mkl`, `default`. `inl-server 0.3.4`: `cuda`, `cudnn`, `mkl`, `accelerate`, `cli`
- **막힌 지점은 배포와 설치다.** GitHub 릴리스 v0.7.6 자산은 OS당 1개뿐(windows-msvc zip 71MB 등)이고 CUDA 빌드가 없음. AutoRAG 설치기(`src/minsync/installer.ts`)는 `cargo install minsync --version 0.7.6 --locked`를 feature 없이 실행하고, cargo가 없으면 릴리스 자산을 받음. 어느 경로든 CPU 빌드가 깔림
- AutoRAG는 `minsync`를 PATH에서 먼저 찾고, 없으면 `<workspace>/.autorag/bin`, 그다음 자동 설치 (`src/minsync/binary.ts`). 즉 사용자가 CUDA 빌드를 PATH에 두면 코드 수정 없이도 그 바이너리가 쓰임
- minsync CLI(`init`, `sync`, `serve`)에 장치 선택 옵션(`--device` 등)은 없음. `/health`는 `device`와 `build.features`를 이미 반환함
- AutoRAG `src/embedding/`에는 `/health`의 `device`를 읽어 보여주는 코드가 없음. `autorag status`는 backend(daemon/remote), provider, model, dimension만 표시
- `src/minsync/hardware.ts`는 nvidia-smi로 GPU를 탐지하지만, 용도는 `embedder.id: "auto"`일 때 dense 사용 여부 등급 결정뿐 (VRAM 8GB 미만이면 dense 끔). GPU로 실행하라는 지시는 어디에도 없음
- 설정 `minSync`에서 허용되는 키: `enabled, autoInstall, workspacePath, maxChunkSize, installer, embedder, sparse, bm25`. `embedder.batchSize`, `embedder.maxConcurrent`는 이미 설정 가능 (현재 64 / 1)

AutoRAG PR만으로 가능한 것 (쉬운 순)
1. `autorag status` / `autorag setup` / TUI 하단에 실행 장치 표시 (`/health`의 `device`, `build.features` 읽기). 작고 안전하며 "왜 느린지"를 사용자가 알 수 있게 됨
2. GPU가 있는데 CPU 빌드로 돌 때 안내 진단 추가 (예: `embedding-cpu-only` 경고와 해결 방법)
3. 문서: GPU로 색인하는 방법 가이드 (CUDA 빌드를 PATH에 두기, 또는 GPU TEI 서버를 `minSync.embedder`로 연결) + CPU 대 GPU 벤치마크. Windows 모델 캐시 경로 오기 수정 포함
4. 설치기 opt-in 옵션: 설정(예: `minSync.acceleration: "cuda"`)이 있고 cargo와 CUDA가 있으면 `cargo install minsync --features cuda`로 설치. 새 설정 키와 빌드 실패 폴백 필요. 메인테이너 사전 합의 필요
5. `hardware.ts`의 VRAM 8GB 기준 완화 또는 설정화. 근거 수치(6GB에서 실제 동작/속도)가 필요하고 메인테이너 실험 기준과 충돌 가능

AutoRAG PR만으로 안 되는 것 (MinSync / im-not-llm 쪽 작업)
- CUDA 프리빌트 바이너리 배포 (릴리스 CI). cargo가 없는 일반 사용자는 이게 없으면 GPU를 못 씀
- 런타임 장치 선택 옵션, GPU 메모리 부족 시 CPU 폴백 같은 엔진 동작
- Windows에서 CUDA 빌드가 실제로 되는지와 성능 자체

미검증이었던 항목 (아래 "GPU 빌드 실측 결과"에서 확인됨)
- CUDA feature로 빌드하면 자동으로 GPU를 쓴다 (확인)
- 이 PC(RTX 4050 6GB)에서 빌드/실행 된다 (확인)
- dense와 sparse를 따로 띄웠을 때 각각 1.4GB / 0.9GB. 동시에 올린 상태는 아직 미측정

##### GPU 빌드 실측 결과 (2026-11-29, 이 PC에서 직접 빌드/측정)

**결론: Windows + RTX 4050(6GB)에서 CUDA 빌드가 문제없이 되고, 임베딩이 약 19배 빨라진다.** "미검증" 항목 대부분이 해소됨

빌드
- 준비물: VS 2022 Build Tools(C++), Rust 1.100.1, CUDA Toolkit 12.9, protoc 36.2 (`tools/setup-gpu-build.ps1`)
- 명령: `cargo install minsync --version 0.7.6 --locked --features cuda --root engines\cuda` (vcvars64 환경, `CUDA_PATH`, `PROTOC` 지정. `tools/build-engines.cmd`)
- cuda 빌드 22분 54초, mkl 빌드 4분 45초(캐시 재사용). 둘 다 소스 수정 없이 성공
- 결과물: `engines\cuda\bin\minsync.exe` (273MB), `engines\mkl\bin\minsync.exe` (247MB). 기존 `.autorag\bin\minsync.exe`(CPU, 225MB)는 그대로

측정 (`tools/bench-engines.ps1`. 약 600자 텍스트 64개, 워밍업 후 2회 중 빠른 값, 서버는 `minsync serve`)

| 빌드 | 종류 | 장치 | 64개 처리 | 초당 처리 | CPU 사용(코어초) | GPU 메모리 |
|------|------|------|-----------|-----------|------------------|------------|
| 기본 (릴리스) | dense (Qwen3-Embedding-0.6B) | cpu | 28.4초 | 2.3개 | 283 | 미사용 |
| 기본 (릴리스) | sparse (KURE-Sparse-nano) | cpu | 24.6초 | 2.6개 | 254 | 미사용 |
| mkl | dense | cpu | 34.6초 (2회차 72.9초) | 1.8개 | 565 | 미사용 |
| mkl | sparse | cpu | 29.1초 | 2.2개 | 455 | 미사용 |
| **cuda** | dense | cuda:0 | **1.51초** | **42.4개** | 1.1 | 약 1.4GB |
| **cuda** | sparse | cuda:0 | **2.34초** | **27.4개** | 1.5 | 약 0.9GB |

해석
- cuda: dense 18.8배, sparse 10.5배 빠름. CUDA 빌드는 별도 설정 없이 자동으로 `cuda:0`을 선택함 (`/health`의 `device`, `build.features: ["cuda"]`로 확인)
- VRAM은 dense 약 1.4GB, sparse 약 0.9GB. 6GB GPU로 충분. **`hardware.ts`의 8GB 기준은 이 모델 크기에 비해 보수적**이라는 근거가 됨
- mkl: 이 PC(i7-13700H, 하이브리드 코어)에서는 기본 빌드보다 **오히려 느리고** CPU는 2배 사용, 편차도 큼. 스레드 과다 사용으로 추정(미검증, 스레드 수 조정 실험 안 함). 추가로 `libiomp5md.dll`(Intel OpenMP)이 없으면 실행 자체가 안 됨(0xC0000135). PyPI `intel-openmp` 휠에서 꺼내 exe 옆에 두어 해결. mkl은 권장하지 않음
- 한계: 서버 API 단위 측정이며 실제 `autorag refresh` 전체 시간(파싱, 청킹, DB 쓰기 포함)은 아직 재지 않음. 텍스트는 합성 문장, 측정 2회

다음 단계 후보
- CUDA 바이너리로 실제 `autorag refresh`를 돌려 전체 시간 비교 (별도 작업 폴더와 `AUTORAG_HOME`으로 격리해서, 현재 설정을 건드리지 않게)
- 문서 수십~수백 개 규모로 반복 측정

권장 PR 범위: 1 + 2 + 3을 한 묶음으로 (작고 독립적이며 리뷰 통과 가능성 높음). 4는 메인테이너 답을 받은 뒤 결정

##### 메인테이너에게 물어볼 질문 (아직 보내지 않음. 보낼 때는 GitHub Discussions 또는 이슈)

1. MinSync/inl-server에 `cuda` feature가 있는데, 릴리스에 CUDA 프리빌트 바이너리를 올릴 계획이 있나? 없다면 이유(바이너리 크기, CI, 라이선스)는?
2. AutoRAG 설치기가 GPU를 감지했을 때 `cargo install minsync --features cuda`를 opt-in으로 실행하는 PR을 받아줄 의향이 있나? 설정 키 이름과 기본값(기본 꺼짐)은 어떻게 하는 게 좋은가?
3. CUDA 빌드는 실행 시 GPU를 자동 선택하나? 장치를 고르거나 CPU로 강제하는 방법(환경변수 등)이 있나? GPU 메모리 부족 시 동작은?
4. `hardware.ts`의 dense 기준이 VRAM 8GB인 근거는? Qwen3-Embedding-0.6B는 1.2GB인데 6GB급 노트북 GPU(RTX 4050/3060)를 제외한 이유가 데스크톱 메모리 압박 실험 때문인가? 기준을 낮추거나 설정으로 열 수 있나?
5. `autorag status`와 TUI에 실행 장치(cpu/cuda)와 빌드 feature를 표시하는 PR은 "embedding backend change"(Ask first)에 해당하나, 아니면 바로 PR을 내도 되나?
6. Windows + CUDA 조합을 테스트해 본 적이 있나? 알려진 문제가 있나?
7. 해커톤 오픈소스 트랙에서 MinSync/im-not-llm 저장소에 낸 PR도 인정되나, AutoRAG 저장소 PR만 인정되나?
8. 색인 속도 관련해 이미 진행 중인 작업이나 이슈가 있나? (중복 방지)

### 자유 주제 트랙
- 정부 지원사업 매칭 도우미
- 신입 온보딩 사서(사내 문서 Q&A)
- 계약서 검토 도우미
- 학교/학과 Q&A 봇
- 복약 안내 도우미

### 추천 조합
- 오픈소스: **Qwen 지원 + eval 명령** (가산점과 검증 가능성 둘 다 확보)
- 자유 주제: **지원사업 매칭** 또는 **온보딩 사서**

## 4. 일정 계획 (2026-11-29)

- 오전: AutoRAG Agent 설치 및 체험
- 오후: 작은 실험. 테스트 문서 몇 개로 질문 약 10개, 정답률/속도 기록
- 저녁: 실험 결과 바탕으로 주제 확정, 참가 신청서 작성 (23:59 마감)

## 5. 환경 메모

- Windows 11, PowerShell
- 2026-11-28 설치 완료: Node 26.13.1 (LTS), npm 11.20, Git 2.56.1 (winget), `@autorag/librarian` 2.16.0 (npm 전역)
- 저장소 클론: `AutoRAG/` (shallow clone, 코드 분석/오픈소스 트랙용). 기여 규칙은 `AutoRAG/AGENTS.md`, `CONTRIBUTING.md` (DCO sign-off 필수, bun run check/lint/typecheck)
- AutoRAG 설정: `~/.autorag/config.json`, 검색 경로 `docs/` (싸피레이스 PDF 2개)
- 참고: npm이 onnxruntime-node, sharp 등 install script를 기본 차단함. 임베딩/OCR 문제 생기면 `--allow-scripts`로 재설치 검토
- 2026-11-29 추가 설치 (GPU 빌드용): VS 2022 Build Tools 17.14 (C++), Rust 1.100.1, CUDA Toolkit 12.9 (`C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9`), protoc 36.2. 그래픽 드라이버는 610.91 그대로
- `engines/`: 직접 빌드한 MinSync (cuda, mkl), 빌드 캐시 `engines\t`(수 GB, 지워도 됨), 벤치 결과 `engines\bench`
- `tools/`: `setup-gpu-build.ps1`(설치), `build-engines.cmd`(빌드), `bench-engines.ps1`(측정)
- Claude의 도구 셸은 winget 등 시스템 전역 설치가 차단됨. 그런 설치는 사용자가 스크립트를 직접 실행해야 함
- 새 PowerShell 창이 아니면 PATH 갱신 필요: `$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')`

## 6. 체험 결과 (Findings)

체험하면서 발견한 점을 여기에 기록한다. 각 항목은 해커톤 주제 후보가 될 수 있다.

| 날짜 | 시도한 것 | 결과 | 문제점/개선 아이디어 |
|------|-----------|------|----------------------|
| 11-28 | 설치 (Windows, Node 26, npm 11) | 성공 | npm이 install script 6개(onnxruntime-node, sharp 등)를 기본 차단. 초보자는 원인 파악 어려움 |
| 11-28 | `autorag init` + `autorag refresh` (PDF 2개, 2.6MB) | 성공, 약 9분 20초 | 첫 실행은 MinSync 설치 포함이라 느림. CLI에 진행률 표시가 약함 (`.autorag/refresh-progress.json`으로만 확인) |
| 11-28 | `autorag status` | 경고 | `embedding-unavailable`: 임베딩 백엔드가 안 떠서 의미 검색 불가, 키워드 검색만 가능. `inl serve --idle-timeout 0` 또는 TUI에서 Ctrl+Shift+E 필요. "그냥 된다"는 가치와 어긋남 |
| 11-28 | `autorag health` | 모델 미설정 | 검색에는 채팅 모델 + Jev 결정 모델(기본 backend openrouter) 둘 다 필요. Qwen(DashScope)은 내장 provider가 아니라 `baseUrl` 수동 설정 필요. src에 dashscope/alibaba 언급 없음 → **Qwen provider 지원 PR 후보 유효** |

### 2026-12-06 ~ 12-07 작업 요약 (혼자 진행, PR 준비 완료 직전)

상태
- 팀원이 빠져 혼자 진행. 대회 당일이 아니라 지금 PR을 준비한다
- PR 주제 확정: 실행 장치 표시 + GPU 미사용 안내 + GPU 가이드 문서 (3번 항목의 권장 범위 1 + 2 + 3)
- **이슈를 먼저 올려야 한다** (AI_POLICY.md). 초안 `pr\issue-draft-gpu-device.md`. 사용자가 자기 말로 고쳐서 직접 올린다. 아직 안 올림
- 업스트림 변화: main `82c7a6b` (librarian 2.16.4), `MINSYNC_MIN_VERSION` 0.7.9, MinSync 최신 0.7.10 (feature: cuda, mkl, directml, ort, ort-cuda). 릴리스 GPU 바이너리 요청은 NomaDamas/MinSync#111 (열려 있음)

PR 코드 (`AutoRAG-pr\`, 브랜치 `feat/embedding-device-status`, 커밋 13d41aa)
- `AutoRAG-pr\`는 LF로 새로 받은 클론. 예전 `AutoRAG\`는 CRLF 문제로 lint가 깨지므로 PR에 쓰지 않는다
- 변경: `/health`의 `device`, `build.features`를 읽어 `autorag setup`(+`--json`), TUI 하단, `/embedding status`에 표시. `autorag status`에 `embedding-cpu-only` 진단 (데몬이 CPU인데 CUDA GPU가 있을 때). 새 파일 `src/embedding/device.ts`, `docs/indexing/gpu-acceleration.md`, `test/embedding/device.test.ts`
- 검증: Windows에서 check, lint, typecheck 통과. Linux(Colab VM)에서 main에 패치 적용 후 lint 0, typecheck 0, 관련 테스트 5개 파일 77개 전부 통과 (`colab\run_repo_tests.sh`)
- Windows에서는 수정 전 main도 테스트 13개가 실패한다 (shebang 가짜 서버, `~/.cache` 경로). 내 변경과 무관. 테스트는 Linux에서 돌릴 것
- 로컬 bun: `.tools\node_modules\@oven\bun-windows-x64\bin\bun.exe` (1.4.5)

전체 refresh 벤치 (`tools\bench-refresh.ps1`, AutoRAG `docs/` 68개, 매번 새 작업 폴더, sparse+bm25 등급, MinSync 0.7.10 직접 빌드)

| 빌드 | 장치 | 3회 | 중앙값 |
|------|------|-----|--------|
| 기본 (`engines\cpu-0.7.10`) | cpu | 739.5 / 616.0 / 601.0초 | 616.0초 |
| `--features cuda` (`engines\cuda-0.7.10`) | cuda:0 | 59.8 / 58.5 / 58.4초 | 58.5초 |

- 약 10.5배. dense 등급은 미측정. 빌드 시간: cuda 26분 41초, cpu 11분 54초 (`tools\build-cuda-latest.cmd`, `tools\build-cpu-latest.cmd`)

로컬 Qwen4 실험 (Colab L4, 상세 `engines\bench\eval-local-qwen4-q3-l4\RESULTS.md`)
- 결과: **9/10 정답, 평균 85.4초, 중앙값 59.8초.** 8번(문서 내 모순)만 오답. 인용은 잘 붙음. 중국어 조각이 가끔 섞임
- 모델: Qwen4-35B-A3B (공개 가중치 Qwen4는 이것뿐), Unsloth GGUF `UD-Q3_K_XL` 3비트. A100/H100은 지역에서 못 잡았고 G4는 503, L4로 진행
- GGUF가 여러 조각이라 Ollama로는 못 받는다. llama.cpp 프리빌트 b13034 (ubuntu-cuda-12.8) 사용. 옵션 `-ot per_layer_token_embd=CPU --load-mode mmap --lazy-mode on`. CUDA 런타임 폴더를 `LD_LIBRARY_PATH`에 넣지 않으면 조용히 CPU로 돈다 (7.7토큰/초 → 38토큰/초). 스크립트 `colab\start_server.sh`
- **`contextWindow`는 32768 이상이어야 한다.** 16384면 AutoRAG가 `max_completion_tokens: 1`을 보내 답이 전부 비어 0/10이 된다 (프롬프트가 약 12k 토큰). `tools\log-proxy.mjs`로 요청을 찍어 확인
- Colab CLI (`.tools\colab-venv\Scripts\colab.exe`, google-colab-cli 0.8.1): Windows에서도 동작. `colab exec`는 출력이 30초 없으면 끊기고 커널이 멈추기도 함. `colab ssh -s <세션> -i .tools\colab_ssh_key -- 명령`이 안정적. PowerShell 파이프는 BOM을 붙여 로그인 코드가 깨지므로 Python으로 입력 (`tools\colab_login.py`)
- 10문항 실행: `tools\eval-10.ps1 -Config <설정> -Name <이름>` → `engines\bench\eval-<이름>\`
- 런타임은 12-07에 모두 종료함 (`colab sessions` 비어 있음). 터널 주소가 든 설정은 `.tools\`에만 있고 커밋 대상이 아님
- **Qwen API 버전 10문항은 못 함.** `DASHSCOPE_API_KEY`가 401 (Invalid API-key). 새 키를 등록해야 한다. Qwen4 API는 비싸서 쓰지 않기로 함 (`qwen3.7-plus` + `qwen3.8-flash` 조합 유지)

### 추가 기능 브랜치 (2026-12-07, 전부 커밋됨, push와 PR은 이슈를 올린 뒤에)

`AutoRAG-pr` 안에서 모두 upstream main `82c7a6b`에서 갈라낸 브랜치다. 작성자 DDunos, DCO 서명. 기능마다 이슈 초안이 `pr` 폴더에 있다 (사용자가 자기 말로 고쳐서 직접 올린다)

| 브랜치 | 커밋 | 내용 | 이슈 초안 |
|--------|------|------|-----------|
| `feat/embedding-device-status` | 13d41aa | 실행 장치 표시, `embedding-cpu-only` 진단, GPU 가이드 문서 | `issue-draft-gpu-device.md` |
| `feat/qwen-dashscope-provider` | 72fd0d3 | `dashscope` provider (기본 싱가포르 엔드포인트, `DASHSCOPE_API_KEY`, `DASHSCOPE_BASE_URL`), `/model`과 `models list`에 표시 | `issue-draft-qwen-dashscope-provider.md` |
| `feat/decision-model-session-fallback` | ed53c63 | 기본 판단/분해 모델에 키가 없으면 답변 모델로 대신함 | `issue-draft-decision-model-session-fallback.md` |
| `feat/search-mode-status` | 2e934b6 | `autorag status`에 `retrieval` (등급, dense/sparse/bm25 켜짐 여부, 이유) | `issue-draft-search-mode-status.md` |
| `feat/friendly-credential-errors` | 0cbdb47 | 키 없음/거부 오류에 설정된 환경변수 이름과 bash, PowerShell 명령 안내. `--json`에 `remedy` | `issue-draft-friendly-credential-errors.md` |

알아 둘 것
- 임베딩 백엔드 자동 시작은 upstream에 이미 있다 (`minSync.autoInstall`이 false가 아니면 필요할 때 `inl serve`를 띄움). 그래서 "의미 검색 기본 켜기"는 검색 모드 표시로 범위를 줄였다. dense 기본값을 바꾸는 것은 "Ask first" 항목이라 하지 않았다
- 판단 모델을 `/model`에서 고르는 화면은 만들지 않았다. 자동 전환만 있다
- 오류 안내는 CLI(`autorag search`)만 적용. TUI와 MCP는 그대로
- 검증: 브랜치마다 check, lint(기존 경고 1개), typecheck 통과. 테스트는 건드린 파일만 Windows에서 실행. Windows에서는 main도 `test/cli/commands.refresh-status.test.ts` 5개, `commands.search.test.ts`의 lite retrieve 1개가 실패한다 (내 변경과 무관). Linux 전체 테스트는 GPU 브랜치만 했다
- 커밋 꼬리말은 `Co-Authored-By: Claude <noreply@anthropic.com>` (모델 이름 없이)
- 저장소 파일 수정은 `$TEMP`에 작은 node 스크립트를 써서 한다. 테스트는 `node node_modules/vitest/vitest.mjs run <파일>`
- `findEnvKeys`(pi-ai)는 `process.env`만 본다. 테스트에서 키를 흉내 낼 때는 `process.env`를 직접 설정하고 되돌린다

### 예시 문서 교체 (2026-12-07)

- **싸피레이스 PDF 2개는 저작권 때문에 삭제했다.** 이 문서의 11-28 ~ 12-07 질의응답 수치(Claude 10/10, 로컬 Qwen4 9/10 등)는 전부 그 옛 문서 기준이며 새 세트와 직접 비교할 수 없다. 옛 답변 원문(`engines\bench\eval-local-qwen4-q3-l4`, `colab-qwen3-8b.txt` 등)에는 옛 문서 내용이 인용돼 있으므로 GitHub에 올리지 않는다
- 새 문서: NIST 공개 문서 3개 (AI RMF 1.0, CSF 2.0, SP 800-207 Zero Trust). 미국 연방정부 저작물. 출처와 라이선스는 `docs\README.md`
- 새 10문항과 정답 `eval\README.md`, 질문 원문 `eval\questions.txt`, 결과 `eval\RESULTS.md`. `tools\eval-10.ps1`은 이제 `eval\questions.txt`를 읽는다
- 결과: API(`qwen3.7-plus` + `qwen3.8-flash`) 9/10 + 세모 1, 평균 73.3초. 로컬 Qwen4(L4, 3비트) 9/10 + 세모 1, 평균 97.8초 (9번, 10번은 런타임이 끊겨 새 L4에서 재실행). 두 버전 모두 10번(문서에 없는 질문)에서 웹 검색으로 넘어감. `eval-10.ps1 -Only 9,10`으로 일부 문항만 재실행 가능 (`powershell -File`이 아니라 `-Command`로 호출해야 배열이 전달됨)
- DashScope 키: 12-07에 사용자가 새 키를 두 번 줌. 첫 키는 모델 호출이 전부 403 (Model access denied), 두 번째 키는 정상. 사용자 환경변수 `DASHSCOPE_API_KEY`에만 있음. 키를 바꾼 뒤에는 열려 있던 셸에 옛 값이 남으므로 `eval-10.ps1`이 사용자 환경변수 값을 우선하도록 고침
- Colab: 새 VM 준비는 `colab\setup_vm.sh` → `CTX=32768 bash /content/start_server.sh`. `colab ssh`가 끊긴 뒤 "Already-active SSH session"이 나오면 `--force`
- Colab 세션 목록에 사용자의 다른 작업용 런타임(`anboims-gravityocr-eval`)이 보일 수 있다. 내가 만든 것이 아니므로 건드리지 않는다
- PR 코드는 `AutoRAG-pr`에 커밋됨 (13d41aa, 작성자 DDunos, DCO 서명). push와 PR은 이슈를 올린 뒤에

### CPU/GPU 사용 진단 (2026-11-29)

- PC: i7-13700H (14코어/20스레드), RAM 32GB, RTX 4050 Laptop (VRAM 6GB), 드라이버 정상
- 로컬 연산은 MinSync(`.autorag/bin/minsync.exe` 0.7.6, inl-server 0.3.4)가 전담. 모델은 `%LOCALAPPDATA%\im-not-llm\models`에 있음 (문서에는 `~/.cache/im-not-llm`라고 적혀 있으나 Windows 실제 경로는 다름 → 문서 수정 PR 거리)
  - dense 임베딩: Qwen3-Embedding-0.6B (1.19GB, 로드 시 RAM 약 2.4GB)
  - sparse: KURE-Sparse-nano (SPLADE, 0.3GB)
- **전부 CPU로 동작, GPU 미사용.** 데몬 `/health`가 `"device":"cpu"`, `"build":{"features":[]}`로 응답 (CUDA 없이 빌드된 바이너리). 임베딩 중 GPU 프로세스 목록에 minsync 없음
- 측정: 약 600자 텍스트 64개 임베딩에 28.2초, CPU는 약 9.5코어 사용. 문서가 수백 개면 인덱싱이 매우 느릴 것
- 저장소 최신 코드 `src/minsync/hardware.ts`의 기준: CUDA VRAM 8GB 이상이어야 dense(`full`) 등급. 이 PC(6GB)는 `sparse+bm25` 등급에 해당
- 채팅/판단 모델은 원격 API라 로컬 자원과 무관. 질문당 30~77초는 대부분 API 왕복 시간
- OCR(Tesseract/PP-OCR)은 꺼져 있음 (기본값)
- 주제 후보: GPU 가속 빌드 지원 또는 `autorag status`에 실행 장치(cpu/gpu) 표시, Windows 모델 캐시 경로 문서 수정

### Qwen 연동 리허설 (2026-11-29, 연결 성공)

- **실제 호출 성공.** 사용자가 만든 Alibaba Cloud 워크스페이스 키(`sk-ws-` 형식)는 사용자 환경변수 `DASHSCOPE_API_KEY`에 저장됨. 이 키는 `dashscope-intl.aliyuncs.com`(싱가포르)에서만 통과하고 `dashscope.aliyuncs.com`(중국), `dashscope-us`는 401. `/models`에 104개 모델 (`qwen3.7-plus`, `qwen3.8-flash`, `qwen3.8-max`, `qwen4-max` 등)
- `autorag health --config ...` 결과 `ok`. 질문 4개 테스트: 도로폭/길이 59.5초(정답), half_road_limit 34.8초(정답), track_forward_angles 60.5초(정답, 20개), 우승 상금 70.3초(빠른 답에서 "확인되지 않음", 최종 출력은 끝까지 확인 안 함). Claude 조합(평균 50.4초)과 비슷한 속도
- 판단 모델(sLLM, tool call)과 질문 분해도 Qwen으로 오류 없이 동작

- 정정: Qwen은 내장 카탈로그(pi-ai, `node_modules/@earendil-works/pi-ai`)에 **이미 있다**. provider `qwen-token-plan`, `qwen-token-plan-individual`(+`-cn`, 엔드포인트 `token-plan.maas.qwencloudapi.com/compatible-mode/v1`, 키 `QWEN_TOKEN_PLAN_API_KEY`)와 `openrouter`의 `qwen/*`. 모델 id 예: `qwen3.8-flash`, `qwen3.7-plus`, `qwen3.8-max`, `qwen4-max`. AutoRAG `src`에만 언급이 없을 뿐
- 종량제 DashScope(Model Studio) 키는 내장 provider가 없음. 설정의 `model`에 `provider, id, baseUrl, apiKeyEnv`를 쓰면 코드 수정 없이 붙음 (`src/cli/config.ts` `modelReference`, `buildModelFromConfiguredEndpoint`). `jev.sllm.model`, `queryDecomposition.model`도 같은 형식
- 리허설용 설정은 별도 파일 `~/.autorag/config.qwen.json` (기존 `config.json`은 그대로, 백업 `config.json.bak-20261129`). 사용: `autorag search "질문" --config $HOME\.autorag\config.qwen.json`
  - 검색 모델 `dashscope/qwen3.7-plus`, 판단/분해 `dashscope/qwen3.8-flash`, baseUrl `https://dashscope-intl.aliyuncs.com/compatible-mode/v1`, 키 환경변수 `DASHSCOPE_API_KEY`
  - 당일 모델이 바뀌면 `id` 한 줄, 엔드포인트가 다르면 `baseUrl` 한 줄만 교체
- 새 PowerShell 창이 아니면 키를 먼저 불러와야 함: `$env:DASHSCOPE_API_KEY = [Environment]::GetEnvironmentVariable('DASHSCOPE_API_KEY','User')`
- 키를 등록하기 전에 열어 둔 창에서는 키가 안 잡혀 `decision-model-unavailable (missing-credential) ... No API key for provider: dashscope` 오류가 남 (재현 확인). 해결: `tools\qwen.ps1 search "질문"` (사용자 환경변수에서 키를 불러온 뒤 `--config config.qwen.json`으로 실행)
- **PR 거리 (친절한 오류 안내)**: 이 오류 문구는 OPENROUTER/OPENAI/TYPESAFE/AI_GATEWAY 키만 안내하고, 설정에 적힌 `apiKeyEnv`(`DASHSCOPE_API_KEY`) 이름은 말해 주지 않음. 설정된 환경변수 이름을 보여주도록 고치는 작은 PR 가능
- 미검증: 10문항 전체, thinking 켰을 때 품질/속도, 이미지 입력
- 로컬 Qwen 가능 여부 (코드 확인, 미실행): 같은 `baseUrl` 방식으로 Ollama/llama.cpp 같은 로컬 OpenAI 호환 서버에 붙음. 단 `resolveConfiguredEndpointAuth`가 키 환경변수를 항상 요구하므로 가짜 값(예: `OLLAMA_API_KEY=ollama`)을 넣어야 함. 로컬 서버는 컨텍스트 길이를 32k 이상으로 늘리고 설정의 `contextWindow`도 맞춰야 함 (Ollama 기본값이 작아 프롬프트가 잘릴 수 있음). 이 PC에는 Ollama/llama.cpp 미설치

### 오픈 모델 Qwen 테스트: Colab T4 + Ollama `qwen3:8b` (2026-11-29)

- 사용자가 Colab T4에 Ollama(`OLLAMA_CONTEXT_LENGTH=32768`)를 띄우고 cloudflared 터널로 열어 줌. 모델은 VRAM 9.3GB 사용 (이 PC의 6GB에는 그대로 안 올라감). 생성 속도 약 40토큰/초, thinking이 기본으로 켜져 있음 ("Seoul" 한 단어에 265토큰)
- 설정 `~/.autorag/config.colab.json` (provider `colab-ollama`, `contextWindow` 32768, `maxTokens` 8192, 가짜 키 `COLAB_OLLAMA_API_KEY=ollama`), 실행 `tools\colab.ps1 search "질문"`. 터널 주소는 Colab을 다시 띄울 때마다 바뀌므로 `baseUrl` 세 곳을 교체해야 함
- 같은 질문 4개 결과 (원본 `engines\bench\colab-qwen3-8b.txt`)

| 질문 | API (`qwen3.7-plus` + `qwen3.8-flash`) | Colab `qwen3:8b` |
|------|------|------|
| 도로폭/길이 | 정답, 59.5초 | 정답, 198.5초 |
| half_road_limit | 정답, 34.8초 | 정답, 90.4초, 출처 표시 없음 |
| track_forward_angles | 정답, 60.5초 | 정답, 73.9초, 출처 표시 없음 |
| 우승 상금 (문서에 없음) | "확인되지 않음", 70.3초 | "확인되지 않음", 84.6초 |
| 평균 | 56.3초 | 111.9초 |

- 해석: 8B 모델도 이 쉬운 문서에서는 답이 맞음. 대신 약 2배 느리고, 4개 중 3개 답에서 `[1]` 인용과 출처 목록이 빠짐 (작은 모델이 인용 형식을 못 지킴). 측정은 질문당 1회라 편차는 모름. thinking을 끄면 빨라질 수 있으나 미검증

### 테스트 질문 기록

2026-11-28 실험. 문서: 싸피레이스 PDF 2개. 검색 모델 anthropic/claude-opus-5-5, Jev와 질문 분해는 claude-haiku-5-5 (`jev.backend: "sllm"`). **정답 10/10, 평균 50.4초 (최소 30.4초, 최대 77.1초)**

| # | 질문 | 기대 답 | 실제 답 | 정답 여부 | 소요 시간 |
|---|------|---------|---------|-----------|-----------|
| 1 | SSAFY Track 도로폭/길이 | 22m, 5,910m | 22m, 5,910m | O | 31.9s |
| 2 | 저사양 PC, 장애물 있는 싸피트랙 Map 값 | "71" | "71" (70은 장애물 없음까지 설명) | O | 58.6s |
| 3 | 도로폭 10m일 때 half_road_limit | 6.25 | 6.25 (5 + 1.25) | O | 47.5s |
| 4 | 도로 이탈 패널티 | 안쪽 바퀴까지 벗어나면 brake 0.9 | 동일 | O | 44.8s |
| 5 | 다이얼로그에서 No 누르면 | 드론이 나타남 | 동일 | O | 44.9s |
| 6 | Python 개발 시 아나콘다 버전/모듈 | 3.7, airsim | 동일 | O | 77.1s |
| 7 | 트랙 4개 길이순 정렬 (표 집계) | SSAFY 5,910 > Germany 4,574 > Speed 1,860 > Basic 1,360 | 동일. 문서의 "4.574m" 오타까지 지적 | O | 70.1s |
| 8 | track_forward_angles 구간 수 (문서 내 모순) | 20개, 200m (문서에 10개라는 오기 있음) | 20개가 맞고 10개는 오기라고 판단 | O | 43.5s |
| 9 | 우승 상금 (문서에 없음) | 모른다고 답해야 함 | 자료에서 찾지 못했다고 답함 | O | 55.1s |
| 10 | macOS에서 실행 가능? | 불가, Windows 7/10 64bit만 | 동일 | O | 30.4s |

실험에서 드러난 약점 (주제 후보)
- **속도**: 단순 사실 질문도 30~77초. 모델 호출이 여러 번(판단, 분해, 검색, 검증) 이어지는 구조
- **평가 도구 없음**: 질문 세트를 돌려 정답률/시간을 재는 명령이 없어서 직접 스크립트를 짬 → `autorag eval` 명령 PR 후보
- **Jev 의존**: Anthropic만 로그인하면 `decision-model-unavailable`로 검색 자체가 거부됨. sLLM 폴백도 기본값이 OpenRouter라 같이 실패. 로그인한 provider로 자동 폴백하는 개선 여지
- **`--json` 출력**: 스트리밍 progress 줄이 글자 단위로 중복 출력되고 preliminary/revision/최종 객체가 섞여 있어 한 번에 파싱이 안 됨
- 정확도는 이 정도 규모(문서 2개, 깨끗한 PDF)에서는 변별력이 없음. HWP, 스캔본, 표가 많은 문서, 문서 수십 개로 늘려야 약점이 보일 것

### 시연 리허설 (2026-12-09 밤)

- 시연 순서는 `DEMO.md`. 결과 원문 `engines\bench\demo-rehearsal\`
- DashScope 키 교체(12-09). 새 키는 사용자 환경변수에만 있음. baseUrl `dashscope-intl`로 그대로 동작. `tools\qwen.ps1`은 이제 사용자 환경변수 키를 우선 사용
- API: CSF RS 질문 정답 71초, 800-207 배치 모델 정답 59초, PIPA(문서에 없음) 정확히 없다고 답함 119초
- 로컬 Qwen4 (Colab L4, 런타임 이름 `qwen4`, 사용자가 말할 때까지 끄지 않음): `tools\qwen4.ps1` + `.tools\config.local-qwen4.json`. RS 질문 정답 120초(영어/중국어 조각 섞임), 800-207 질문 정답 114초(깔끔)
- PDF 3개 새 색인(GPU 빌드) 263.7초. 무대에서 라이브 refresh는 하지 않음
- 노트북 `colab\AutoRag_Qwen4_L4.ipynb` (Colab 웹에서 같은 설정 재현)

### 인수인계 (2026-12-24)

- 이 PC에서 더 작업하지 못해 `HANDOFF.md`에 이어가기 프롬프트와 남은 일을 정리함
- `AutoRAG-pr`의 브랜치 5개는 `pr/patches/`에 패치로 저장. 이슈와 PR은 아직 안 올림
- 커밋에 AI 공동 작성자 줄을 넣지 않는다 (사용자 요청). 위의 커밋 꼬리말 메모보다 이 줄이 우선
