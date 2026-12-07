<!--
초안입니다. 아직 올리지 않았습니다. 올리기 전에 본인 말로 고쳐 주세요.
AI_POLICY.md는 사람이 손보지 않은 AI 작성 이슈를 닫을 수 있다고 합니다.
템플릿: Feature request. 제목은 아래 제안을 참고하세요.
-->

제목: [Feature Request] 기본 모델(OpenRouter)에 키가 없으면 판단과 질문 분해에 세션 모델 사용하기

**어떤 문제와 관련된 요청인가요?**

provider 하나에만 로그인했더니(처음엔 Anthropic, 나중엔 직접 설정한 Qwen 엔드포인트) `autorag search`가 `decision-model-unavailable (missing-credential)`로 실행을 거부했습니다.

원인은 이렇습니다. Jev는 sLLM으로 폴백하지만, 기본 sLLM과 기본 분해 모델이 둘 다 `openrouter/qwen/qwen3.7-flash`입니다. `OPENROUTER_API_KEY`(또는 Dazzi)가 없으면 폴백도 같이 실패합니다. 그래서 동작하는 모델이 하나 있어도, 첫 검색을 하려면 `jev.sllm.model`과 `queryDecomposition.model`을 먼저 알아야 합니다.

**원하는 해결 방법**

사용자가 `jev.sllm.model`이나 `queryDecomposition.model`을 설정하지 않았고 기본 모델에 자격 증명이 없으면, 둘 다 세션 모델(답변하는 모델)을 씁니다. 사용자가 둘 중 하나라도 설정했으면 아무것도 바뀌지 않습니다. 기본 모델에 자격 증명이 있어도 아무것도 바뀌지 않습니다.

브랜치에 구현해 두었습니다. `src/cli/config.ts`의 작은 헬퍼를 `resolveSllmDecisionModel`과 `resolveQueryDecompositionModel`이 사용합니다. 테스트는 `test/cli/config.jev.test.ts`와 `test/cli/config.query-decomposition.test.ts`, 문서는 `docs/guide/models.md`에 두 문장입니다.

**검토한 다른 방법**

- `/model`에서 판단 모델을 고르는 화면. 유용하지만 범위가 큽니다. 제 브랜치에는 없습니다.
- 오류 문구만 개선(별도 이슈). 도움은 되지만 첫 검색은 여전히 실패합니다.

**추가 정보**

PR을 열기 전에 여쭙니다.
1. 세션 모델은 보통 기본 flash 모델보다 크고 느립니다. 폴백으로서 이 추가 비용이 괜찮은가요, 아니면 opt-in이어야 하나요?
2. `decision-model-fallback`처럼, 세션 모델이 판단하고 있다는 경고 진단을 내야 할까요?
3. 판단 모델용 `/model` 선택 화면을 후속 작업으로 원하시나요?

테스트는 수정한 파일만 Windows에서 실행했습니다.

코드 분석과 초안 작성에 Claude Code를 사용했고, 변경 내용은 제가 직접 검토했습니다.
