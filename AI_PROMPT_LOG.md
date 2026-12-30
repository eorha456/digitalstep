# AI_PROMPT_LOG.md

AI 기반 명세서 작성 및 구현 실습 과정을 기록하는 로그입니다.

| 일시 | 단계 | 요청 요약 | 채택 / 수정 / 거부 결과 | 비고 |
| :--- | :--- | :--- | :--- | :--- |
| 2026-12-30 | 계획(Plan) | 고정 스택·금지 사항 기반 구현 전 실행 계획 수립 | 채택 (`implementation_plan.md`) | 코드 생성 전 설계 점검 완료 |
| 2026-12-30 | 확정 | Q1~Q11 추천 방향성 확정 | 채택 (`SPEC.md` 반영) | `http`, `setState`, 2회 힌트, 300초, 3회 이하 `PASSED` |
| 2026-12-30 | 1단계 | `server/` 이동, YAML 프로필 분리, `docs/` 5종 골격 생성 | 완료 | Gradle 테스트 통과 |
| 2026-12-30 | 2단계 | 엔티티 4종, ENUM 3종, Repository 4종, `data.sql`, ERD 작성 | 완료 | Gradle 테스트 통과 |
| 2026-12-30 | 3단계 | 예외 처리, CORS, DTO 12종, Service/Controller, API 테스트 | 완료 | `TC-001~005`, `weakestStep` 통과 |
| 2026-12-30 | 4단계 | Flutter `app/` 5개 화면 및 `http` 연동 소스 생성 | 완료 | Flutter 3.50.4 설치 및 `flutter analyze` 에러 0건 |
| 2026-12-30 | 5단계 | `TEAM_ROLES.md`, Render `Dockerfile`, TiDB SQL, 배포 가이드 완성 | 완료 | Render/TiDB 실제 대시보드 배포 및 `TC-001~005` 실연동 남음 |
