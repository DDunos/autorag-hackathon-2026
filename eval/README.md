# 10문항 평가 세트 (NIST 문서 3개)

문서는 `docs\` (출처와 라이선스는 `docs\README.md`). 질문은 한국어, 문서는 영어다. 질문 원문은 `questions.txt` (한 줄에 하나).

실행: `tools\eval-10.ps1 -Config <설정 파일> -Name <이름>` → `engines\bench\eval-<이름>\qNN.txt`, `summary.csv`

| # | 질문 요지 | 기대 답 | 근거 |
|---|-----------|---------|------|
| 1 | AI RMF Core 기능 4가지 | GOVERN, MAP, MEASURE, MANAGE | AI RMF 5장 |
| 2 | 신뢰할 수 있는 AI 특성 7가지 | valid and reliable / safe / secure and resilient / accountable and transparent / explainable and interpretable / privacy-enhanced / fair with harmful bias managed | AI RMF 3장 |
| 3 | AI RMF 공식 검토 시한 | 늦어도 2028년 | AI RMF 앞부분 안내문 |
| 4 | CSF 2.0 Function 수와 이름 | 6개: GOVERN, IDENTIFY, PROTECT, DETECT, RESPOND, RECOVER | CSF 2장 |
| 5 | CSF Tier 이름 | Partial (1), Risk Informed (2), Repeatable (3), Adaptive (4) | CSF 부록 B |
| 6 | CSF 2.0 발행일 | 2024년 2월 26일 | CSF 표지 |
| 7 | ZTA 핵심 논리 구성요소 | Policy Engine (접근 허용 여부 결정), Policy Administrator (통신 경로 수립/차단, PEP에 명령), Policy Enforcement Point (연결 허용, 감시, 종료) | SP 800-207 3장 |
| 8 | ZT 기본 원칙 수 | 7개 | SP 800-207 2.1절 |
| 9 | GOVERN 기능이 있는 문서 (여러 문서 종합) | AI RMF 1.0과 CSF 2.0. SP 800-207에는 없음 | 두 문서 |
| 10 | CSF 2.0 인증 비용 (문서에 없음) | 문서에 없다고 답해야 함 | 없음 |

이전 세트(싸피레이스 PDF 2개)는 저작권 문제로 2026-12-07에 문서와 함께 폐기했다. 그 문서로 잰 수치는 이 세트와 직접 비교할 수 없다.
