# 이어서 작업하기 (2026-12-24 기준)

이 PC에서 더 작업할 수 없게 되어 남긴 인수인계 문서다. 새 환경에서는 아래 프롬프트를 AI 코딩 도구(Codex, Claude Code 등)의 첫 메시지로 붙여 넣으면 된다.

## 붙여 넣을 프롬프트

```text
너는 Codex를 오래 써 온 10년차 개발자이고, 내 프로젝트를 이어받아 도와준다. 답변은 한국어로, 짧고 쉬운 문장으로 해 줘.

[저장소]
1. https://github.com/DDunos/autorag-hackathon-2026
   AutoRAG 해커톤 작업 공간. 실험 스크립트, 벤치 결과, 작업 노트, AutoRAG에 낼 PR 패치.
2. https://github.com/DDunos/universal-autorag
   recall. 여러 AI 도구의 과거 대화를 한 곳에 색인해 어떤 AI에게든 관련 기억을 넣어 주는 로컬 도구 (Python).

[먼저 할 일]
1. 저장소 1의 HANDOFF.md를 끝까지 읽고, CLAUDE.md에서 필요한 부분을 찾아 읽어. main에 HANDOFF.md가 없으면 claude/project-thread-qmihit 브랜치를 봐.
2. recall 작업이면 저장소 2의 AGENTS.md, README.md, docs/DESIGN.md를 읽어.
3. 지금 상태를 다섯 줄 안으로 요약하고, 무엇부터 할지 추천안 하나를 이유와 함께 말해 줘. 내가 고르기 전에는 코드를 바꾸지 마.

[규칙]
- 두 저장소는 공개다. API 키, 터널 주소, 개인정보, 실제 대화 내용을 커밋하지 마.
- 커밋 메시지에 AI 공동 작성자(Co-Authored-By) 줄을 넣지 마.
- AutoRAG 이슈와 PR 글은 내가 직접 고쳐서 올린다. 초안까지만 써 줘.
- 문서의 수치는 측정 조건과 함께 인용하고, 확인하지 않은 것은 확인하지 않았다고 말해.
- 문서에 적힌 버전과 업스트림 상태는 2026-12-24 기준이다. 작업 전에 최신 상태를 다시 확인해.
```

## 1. 지금 상태

| 항목 | 상태 |
|------|------|
| AutoRAG PR 5개 | 코드 완성, 로컬 커밋까지만 함. 이슈와 PR은 **아직 안 올림** (2026-12-24에 GitHub 검색으로 확인, 0건) |
| 벤치와 10문항 평가 | 끝남. `engines/bench/`, `eval/RESULTS.md` |
| 시연 순서 | `DEMO.md`. 리허설 답변 원문은 `engines/bench/demo-rehearsal/` |
| recall | 동작함. 12월 9일 수정분의 상태는 4번 참고 |

해커톤(2026-12-10) 당일의 제출 여부와 결과는 이 저장소에 기록이 없다.

## 2. AutoRAG PR 패치

`pr/patches/`에 기능마다 하나씩 있다. 모두 업스트림 `82c7a6b`(librarian 2.16.4)에서 갈라낸 것이고, 그 커밋 위에 적용하면 원래 브랜치와 파일이 완전히 같아지는 것을 확인했다.

```powershell
git clone -c core.autocrlf=false https://github.com/Marker-Inc-Korea/AutoRAG.git AutoRAG-pr
cd AutoRAG-pr
git switch -c feat/embedding-device-status 82c7a6b
git am --keep-cr ..\pr\patches\embedding-device-status.patch
```

최신 업스트림(`963d963`, 2.18.3 이후, 90커밋 앞섬)과 시험 병합한 결과:

| 패치 | 내용 | 충돌 | 메모 |
|------|------|------|------|
| `embedding-device-status` | 실행 장치 표시, `embedding-cpu-only` 진단, GPU 가이드 | 없음 | 가장 먼저 낼 후보. 실측 수치가 근거 |
| `qwen-dashscope-provider` | DashScope(Qwen) provider | `src/agent/pi-session.ts` | 최신 `src`, `docs`에 dashscope 언급 없음 |
| `search-mode-status` | `autorag status`에 검색 모드 표시 | `test/cli/output.test.ts` | |
| `friendly-credential-errors` | 키 오류에 환경변수 이름과 명령 안내 | `docs/guide/troubleshooting.md` | |
| `decision-model-session-fallback` | 판단 모델을 답변 모델로 대신함 | `src/cli/config.ts` | 업스트림 #2450(2.17.3)이 비슷한 문제를 이미 고침. **필요한지부터 확인** |

충돌이 없어도 최신 코드에서 테스트를 돌린 것은 아니다. MinSync 최소 버전도 0.7.9에서 0.8.0으로 올라가서 벤치 수치(0.7.10)는 다시 재는 편이 좋다.

내는 순서
1. 이슈를 먼저 올린다. 초안은 `pr/issue-draft-*.md` (한국어는 `-ko`). 본인 말로 고쳐야 한다 (업스트림 `AI_POLICY.md`)
2. 최신 main으로 리베이스하고 충돌을 푼다
3. `bun run check`, `bun run lint`, `bun run typecheck`와 테스트를 돌린다. 테스트는 Linux에서 (Windows는 수정 전 main도 일부 실패)
4. PR 본문에 쓴 AI 도구, 직접 확인한 내용, 실행한 명령을 적는다 (`AI_POLICY.md` 필수)
5. 커밋에 DCO 서명(`git commit -s`)이 필요하다. 패치의 커밋 메시지에는 `Co-Authored-By: Claude` 줄이 남아 있으니 빼려면 `git commit --amend`로 지운다. AI 사용 사실은 PR 본문에 적는다

## 3. 새 환경 준비

1. Node 24 이상, `npm install -g @autorag/librarian`
2. DashScope 키를 환경변수 `DASHSCOPE_API_KEY`에 등록. 키는 저장소에 없다. 기존 키는 싱가포르 주소(`dashscope-intl`)에서 동작했다
3. `tools/config.qwen.example.json`을 `~/.autorag/config.qwen.json`으로 복사하고 `<repo>`, `<home>`을 실제 경로로 바꾼다. 그다음 `autorag refresh --config <그 파일>`, `.\tools\qwen.ps1 search "질문"`
4. 로컬 Qwen4를 쓰려면 `colab/AutoRag_Qwen4_L4.ipynb`를 Colab L4에서 실행하고, `tools/config.local-qwen4.example.json`을 `.tools/config.local-qwen4.json`으로 복사해 터널 주소를 넣는다. `contextWindow`는 32768 이상이어야 한다
5. GPU 색인을 다시 재려면 `tools/setup-gpu-build.ps1`, `tools/build-cuda-latest.cmd`, `tools/bench-refresh.ps1` 순서

`autorag init --force`는 설정을 지우므로 쓰지 않는다.

## 4. recall

- 코드와 설명은 https://github.com/DDunos/universal-autorag
- 설치는 그 저장소의 `setup.ps1`, 테스트는 `pytest`
- 색인(`~/.recall/recall.db`)과 설정(`~/.recall/config.toml`)은 PC마다 따로 생긴다. 옛 PC의 색인은 개인 대화라 올리지 않았다. 새 PC에서 `recall index`를 하면 그 PC의 기록으로 새로 만든다
- 12월 7일에 올린 버전 뒤로 세 가지를 고쳤다 (테스트 58개 통과). 그 저장소의 `claude/project-thread-qmihit` 브랜치에 있고, main에는 아직 합치지 않았다 (2026-12-24 기준)
  1. Google 로그인 코드와 토큰을 색인 전에 가림 (`redact.py`)
  2. "예전에 어떻게 고쳤지?" 같은 대화체 질문에서도 기억을 넣음 (`textproc.py`)
  3. Claude Code 기록의 태그 잡음 제거 (`sources/base.py`)
- 알려진 한계: 긴 질문은 관련성 기준을 못 넘어 기억이 안 들어갈 수 있다. `recall proxy`는 12월 9일 리허설에서 실행하지 않았다. Gemini CLI, Cursor 등의 기록 읽기는 가짜 기록으로만 시험했다

## 5. 올리지 않은 것

- API 키, 터널 주소가 든 설정, Colab SSH 키
- 직접 빌드한 엔진과 빌드 캐시 (`tools/`의 스크립트로 다시 만들 수 있음)
- 저작권 때문에 삭제한 옛 예시 문서와 그 내용을 인용한 답변
