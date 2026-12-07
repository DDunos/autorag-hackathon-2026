<!--
초안입니다. 아직 올리지 않았습니다. 올리기 전에 본인 말로 고쳐 주세요.
AI_POLICY.md는 사람이 손보지 않은 AI 작성 이슈를 닫을 수 있다고 합니다.
템플릿: Feature request. 제목은 아래 제안을 참고하세요.
-->

제목: [Feature Request] 판단 모델에 자격 증명이 없을 때, 설정된 키 환경변수 이름을 알려주기

**어떤 문제와 관련된 요청인가요?**

제 설정은 판단 모델을 직접 지정한 엔드포인트로 보내고 `apiKeyEnv: "DASHSCOPE_API_KEY"`를 씁니다. 터미널을 연 뒤에 키를 저장해서 프로세스가 키를 보지 못했고, `autorag search`가 이렇게 실패했습니다.

`decision-model-unavailable (missing-credential) ... No API key for provider: dashscope`

이어지는 해결 안내에는 `OPENROUTER_API_KEY`, `OPENAI_API_KEY`, `TYPESAFE_API_KEY`, `AI_GATEWAY_API_KEY`가 나옵니다. 제 설정이 읽는 변수는 그중에 없습니다. 그 터미널에서 `DASHSCOPE_API_KEY`를 설정하면 된다는 것을 알아채는 데 시간이 걸렸습니다.

**원하는 해결 방법**

`missing-credential`과 `unauthorized`에 한해서, 지금 메시지는 그대로 두고 아래를 덧붙입니다.

- 원인 한 줄
- 설정이 실제로 읽는 변수 이름(`apiKeyEnv`, 없으면 `<PROVIDER>_API_KEY`)
- 그 변수를 설정하는 명령(bash/zsh용, PowerShell용)
- 터미널을 연 뒤에 저장한 키는 그 터미널에서 보이지 않는다는 안내

`--json`에는 `remedy` 객체(`env`, `commands.bash`, `commands.powershell`)가 들어갑니다. 변수 이름만 출력하고 값은 절대 출력하지 않습니다. 다른 실패 사유는 그대로입니다.

브랜치에 구현해 두었습니다(새 파일 `src/cli/credential-remedy.ts`, `output.ts`와 `commands/search.ts`에 몇 줄, 문구가 아니라 `reason`과 `remedy.env` 같은 값을 확인하는 테스트, `docs/guide/troubleshooting.md`에 한 행).

**검토한 다른 방법**

- `decision-model-check.ts`의 `REMEDIES` 문구 고치기. 그 계층은 설정을 모르기 때문에 변수 이름을 알려줄 수 없습니다.
- 문서만 추가. 사용자가 그 페이지를 찾아야 합니다.

**추가 정보**

PR을 열기 전에 여쭙니다.
1. `autorag search`의 오류 출력이 여러 줄이어도 괜찮은가요, 아니면 한 줄을 유지해야 하나요?
2. TUI와 MCP 서버에도 같은 안내를 보여줘야 할까요? 제 브랜치는 CLI만 다룹니다.

테스트는 수정한 파일만 Windows에서 실행했습니다.

코드 분석과 초안 작성에 Claude Code를 사용했고, 변경 내용은 제가 직접 검토했습니다.
