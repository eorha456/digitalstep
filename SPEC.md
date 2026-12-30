# SPEC.md — 시니어 키오스크 연습 앱 단일 기준 명세서

> 확정 일자: 2026-12-30  
> 프로젝트 구조: 모노레포 (`server/`: Spring Boot 4.2.1 / Java 25, `app/`: Flutter, `docs/`: 산출물 5종)

## 1. 확정 기술 결정 (Q1~Q11)

| 번호 | 항목 | 확정 값 |
| :--- | :--- | :--- |
| Q1 | Flutter REST 통신 패키지 | `http` |
| Q2 | Flutter 상태관리 | 기본 `setState` |
| Q3 | 오터치 · 힌트 기준 | 같은 단계에서 누적 **2회** 오터치 시 힌트 자동 표시 (강제 종료 없음) |
| Q4 | 제한 시간 | 시나리오 전체 **300초(5분)**, 초과 시 `TIMEOUT` 종료 |
| Q5 | 결과 판정 기준 | 모든 단계 완료 + 총 오터치 **3회 이하** = `PASSED`, **4회 이상** = `RETRY_RECOMMENDED` |
| Q6 | 이력 구분 (`OOS-001` 비로그인) | 단일 공용 이력 조회 |
| Q7 | 초기 시드 시나리오 | 카페 주문 **1개 시나리오 / 5단계** (`매장/포장 → 메뉴 → 옵션 → 확인 → 모의 결제`) |
| Q8 | 이력 페이지 크기 / 시간대 | 페이지당 **10건** / **`Asia/Seoul`** |
| Q9 | `local` 프로필 기본 DB / DDL | H2 인메모리 (`MODE=MySQL`) / `create-drop` + 샘플 자동 등록 |
| Q10 | 저장소 폴더 분리 | `server/`, `app/`, `docs/` 분리 완료 |
| Q11 | Render 요청 타임아웃 | **30초** |

## 2. 문서 연결
- [01_PRD.md](docs/01_PRD.md)
- [02_API_SPEC.md](docs/02_API_SPEC.md)
- [03_DB_ERD.md](docs/03_DB_ERD.md)
- [04_TEST_CASES.md](docs/04_TEST_CASES.md)
- [05_DEPLOY_GUIDE.md](docs/05_DEPLOY_GUIDE.md)
- [AI_PROMPT_LOG.md](AI_PROMPT_LOG.md)
