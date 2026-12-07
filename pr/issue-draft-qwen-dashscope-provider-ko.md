<!--
초안입니다. 아직 올리지 않았습니다. 올리기 전에 본인 말로 고쳐 주세요.
AI_POLICY.md는 사람이 손보지 않은 AI 작성 이슈를 닫을 수 있다고 합니다.
템플릿: Feature request. 제목은 아래 제안을 참고하세요.
-->

제목: [Feature Request] Alibaba Cloud Model Studio(DashScope) 키를 위한 내장 Qwen provider

**어떤 문제와 관련된 요청인가요?**

저는 종량제 Alibaba Cloud Model Studio(DashScope) 키를 쓰고 있습니다. AutoRAG에는 이 키를 위한 provider가 없습니다. pi-ai 카탈로그에 `qwen-token-plan`(엔드포인트와 키 종류가 다름)과 `openrouter`의 `qwen/*`가 있지만, 둘 다 DashScope 키를 받지 않습니다.

지금도 동작은 합니다. 다만 전부 손으로 설정해야 합니다. `provider`, `id`, `baseUrl`, `apiKeyEnv`를 세 군데(`model`, `jev.sllm.model`, `queryDecomposition.model`)에 적어야 했고, Qwen 모델이 `/model`과 `autorag models list`에 나오지 않습니다. 리전 때문에도 시간을 썼습니다. 제 키는 `dashscope-intl.aliyuncs.com`(싱가포르)에서만 통과하고 중국, 미국 호스트에서는 401이 납니다.

**원하는 해결 방법**

Upstage provider(bf494dc)와 같은 방식으로 등록되는 `dashscope` provider입니다.

- id는 `dashscope`, 키는 `DASHSCOPE_API_KEY`, 기본 base URL은 `https://dashscope-intl.aliyuncs.com/compatible-mode/v1`, 다른 리전은 `DASHSCOPE_BASE_URL`로 변경
- 내장 채팅 모델 몇 개(qwen3.7-plus, qwen3.8-flash, qwen3.8-max, qwen3.7-max, qwen4-max)와 `/models` 실시간 조회. 그래서 `/model`과 `autorag models list --provider dashscope`에 나타남
- `docs/guide/models.md`에 짧은 절 추가: 키 발급 방법, 리전 표, 401과 403의 의미

새 의존성은 없습니다. 기존 OpenAI 호환 경로를 그대로 씁니다.

브랜치에서 이미 동작합니다(새 파일 `src/providers/dashscope.ts` 하나, `registerUpstageProvider` 호출 옆마다 등록, 테스트, 문서). 실제 키로 `autorag models list --provider dashscope`가 모델 30개를 보여줬고, `dashscope/qwen3.7-plus`로 `autorag health`가 통과했습니다.

**검토한 다른 방법**

- 문서만 추가: 수동 `baseUrl` 설정 방법을 설명. 간단하지만 모델이 여전히 `/model`에 나오지 않습니다.
- pi-ai에 DashScope provider가 들어오기를 기다리기.

**추가 정보**

PR을 열기 전에 여쭙니다.
1. 내장 provider 추가를 받아 주시나요, 아니면 pi-ai 쪽에 두는 것을 선호하시나요?
2. id로 `dashscope`가 적절한가요? 기본값이 싱가포르 엔드포인트여도 괜찮은가요?
3. 어떤 모델을 내장할까요? 목록이 자주 바뀌어서 짧게 두고 실시간 조회에 맡겼습니다.

확인하지 못한 것: main에서 이 provider로 `autorag search` 전체 실행(제 로컬 MinSync가 main 요구 버전보다 낮음). 테스트는 수정한 파일만 Windows에서 실행했습니다.

코드 분석과 초안 작성에 Claude Code를 사용했고, 제 키로 직접 테스트했습니다.
