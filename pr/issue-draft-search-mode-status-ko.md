<!--
초안입니다. 아직 올리지 않았습니다. 올리기 전에 본인 말로 고쳐 주세요.
AI_POLICY.md는 사람이 손보지 않은 AI 작성 이슈를 닫을 수 있다고 합니다.
템플릿: Feature request. 제목은 아래 제안을 참고하세요.
-->

제목: [Feature Request] `autorag status`에 현재 검색 등급(dense / sparse / BM25) 표시하기

**어떤 문제와 관련된 요청인가요?**

제 검색이 dense 임베딩을 쓰는지 AutoRAG에서 알 수 없었습니다. 제 노트북(RTX 4050, VRAM 6 GB)에서는 GPU가 8 GB 미만이라 `src/minsync/hardware.ts`가 `sparse+bm25` 등급을 고르고, dense 모델은 꺼집니다. 저는 소스를 읽고서야 알았습니다. `autorag status`와 `autorag setup`은 등급도 이유도 보여주지 않습니다.

관련해서 하나 더 있습니다. `src/agent/agent.ts`의 `embeddingDiagnostics` 위 주석은 "AutoRAG does not start the daemon itself"라고 하는데, `docs/indexing/embedding-backends.md`는 공유 임베더가 필요할 때 데몬을 띄운다고 합니다. 제가 잘못 읽었을 수도 있지만 둘이 맞지 않아 보입니다.

**원하는 해결 방법**

`autorag status`에 `retrieval` 필드를 추가합니다.

- `tier`: `full`, `sparse+bm25`, `bm25-only` 중 하나
- `dense`, `sparse`, `bm25`: 켜짐 여부
- `auto`: 하드웨어 탐지가 골랐는지 설정이 골랐는지. 탐지가 골랐으면 `reason`도 포함(`evaluateMinSyncHardwareTier`가 이미 만드는 문자열)

사람이 읽는 출력에는 한 줄이 추가됩니다. 예:
`retrieval: sparse+bm25 (dense=off sparse=on bm25=on; auto: No >= 8 GB CUDA GPU; running SPLADE + BM25 without local dense model)`

에이전트가 이미 결정한 내용을 보여주기만 합니다. 임베딩 백엔드, 등급 규칙, 의존성은 바꾸지 않습니다. 브랜치에 구현해 두었습니다(`AutoRAGRefreshStatus`에 필드 하나, 출력 한 줄, 테스트, `docs/reference/cli.md`에 문단 하나).

**검토한 다른 방법**

- 필드 대신 info 진단으로 내기. 진단 목록이 비어 있는지 확인하는 테스트가 여럿 있어서, 필드 쪽이 영향이 적다고 봤습니다.
- 작은 GPU에서도 dense가 켜지도록 기본값 바꾸기. 임베딩 백엔드 변경(AGENTS.md의 Ask first)이라 제외했습니다. 제 6 GB GPU에서 잰 수치는 임베딩 장치에 관한 다른 이슈에 있습니다.

**추가 정보**

PR을 열기 전에 여쭙니다.
1. status JSON에 새 필드를 추가해도 되나요? 이름으로 `retrieval`이 괜찮은가요?
2. `autorag setup`과 TUI 하단에도 표시해야 할까요?
3. 위 주석(과 `embedding-unavailable` 메시지)이 오래된 내용인가요? 같은 PR에서 고치기를 원하시나요?

테스트는 수정한 파일만 Windows에서 실행했습니다.

코드 분석과 초안 작성에 Claude Code를 사용했고, 변경 내용은 제가 직접 검토했습니다.
