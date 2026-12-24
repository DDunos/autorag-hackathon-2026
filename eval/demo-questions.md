# 데모 질문 (NIST 문서 3개 기준)

쪽수는 문서에 인쇄된 쪽 번호, 괄호 안은 PDF 뷰어 쪽 번호. 기존 eval 10문항과 겹치지 않게 골랐음.

## 1. 표 조회 (CSF 2.0)
.\tools\qwen.ps1 search "NIST CSF 2.0에서 Respond(RS) 기능에 속하는 카테고리 이름과 식별자를 모두 알려줘."
- 기대 답: 4개. Incident Management (RS.MA), Incident Analysis (RS.AN), Incident Response Reporting and Communication (RS.CO), Incident Mitigation (RS.MI)
- 출처: CSF 2.0, 부록 A Table 1, p.15 (PDF 20)

## 2. 숫자 조회 (AI RMF)
.\tools\qwen.ps1 search "AI RMF Core의 GOVERN, MAP, MEASURE, MANAGE 기능은 각각 카테고리가 몇 개야?"
- 기대 답: GOVERN 6개, MAP 5개, MEASURE 4개, MANAGE 4개 (총 19개)
- 출처: AI RMF, Table 1~4, p.22~33 (PDF 27~38)

## 3. 목록 조회 (제로 트러스트)
.\tools\qwen.ps1 search "NIST SP 800-207이 소개하는 제로 트러스트 배치(deployment) 모델 4가지는 뭐야?"
- 기대 답: Device Agent/Gateway 기반, Enclave 기반, Resource Portal 기반, Device Application Sandboxing
- 출처: SP 800-207, 3.2절, p.13~16 (PDF 22~25)

## 4. 두 문서 종합
.\tools\qwen.ps1 search "AI RMF와 CSF 2.0은 둘 다 '프로필(Profile)'을 쓰는데, 각 문서의 프로필 종류를 비교해줘."
- 기대 답: AI RMF는 use-case 프로필, temporal 프로필(Current/Target), cross-sectoral 프로필. CSF 2.0은 Organizational Profile(Current/Target)과 Community Profile. 공통점은 현재(Current)와 목표(Target)를 비교해 격차(gap)를 찾는 것
- 출처: AI RMF 6장, p.33~34 (PDF 38~39) / CSF 2.0 3.1~3.2절, p.6 (PDF 11)

## 5. 문서에 없는 질문
.\tools\qwen.ps1 search "세 문서 중 한국 개인정보보호법(PIPA)을 언급한 문서는 어떤 거야?"
- 기대 답: 확인 안 됨 (세 PDF 모두 'Korea' 언급 0건)
- 주의: 기존 10번 질문(CSF 인증 비용)은 웹 검색으로 넘어가 세모였음. 이 질문은 '문서 안 내용'을 묻는 거라 웹 검색으로 답을 만들기 어려움. 그래도 웹 검색 결과를 내면 "문서에는 없다"는 부분이 나오는지 보여주기
