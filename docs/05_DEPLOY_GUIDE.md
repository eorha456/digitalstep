# 05_DEPLOY_GUIDE.md — 로컬 실행 및 Render + TiDB 배포 가이드

## 1. 로컬 개발 환경 실행 (`local` 프로필)
- `server/`에서 실행 시 기본 프로필 `local` 적용 (H2 인메모리 `MODE=MySQL`, `create-drop`, `data.sql` 자동 적재)
- H2 콘솔: `http://localhost:8080/h2-console` (`local` 프로필에서만 활성화)
- 서버 테스트 명령 (JDK 25 필요):
  ```powershell
  cd server
  .\gradlew.bat test --no-daemon
  ```

## 2. TiDB 스키마 선반영 (`prod` 프로필 배포 전 필수)
`application-prod.yml`은 `ddl-auto: validate`이므로 테이블이 미리 생성되어 있어야 합니다.
1. TiDB SQL Editor에서 [schema_tidb.sql](../server/src/main/resources/sql/schema_tidb.sql) 실행
2. 초기 데이터 적재 시 [seed_tidb.sql](../server/src/main/resources/sql/seed_tidb.sql) **최초 1회만** 실행

## 3. Render 배포 설정
- **Service Type**: Web Service (`Docker`)
- **Root Directory**: `server`
- **Dockerfile Path**: `Dockerfile` ([Dockerfile](../server/Dockerfile), Temurin 25 기반)
- **환경변수 키 (값은 Render 대시보드에만 입력, Git 커밋 절대 금지)**:
  - `SPRING_PROFILES_ACTIVE` = `prod`
  - `PORT` = `8080`
  - `DB_URL` = TiDB JDBC URL (예: TLS/SSL 파라미터 포함)
  - `DB_USERNAME` = TiDB 사용자명
  - `DB_PASSWORD` = TiDB 비밀번호
  - `CORS_ALLOWED_ORIGINS` = 웹 배포/테스트 Origin 목록(쉼표 구분)
- **배포 확인**: `GET https://<render-service-url>/api/scenarios` 응답 `200`, `/h2-console` 비활성화 확인

## 4. Flutter `baseUrl` 전환 (`--dart-define=API_BASE_URL=...`)
- **Android 에뮬레이터 (로컬 서버)**: `http://10.0.2.2:8080`
- **Chrome (로컬 서버)**: `http://localhost:8080`
- **실배포 (Render 서버)**: `https://<render-service-url>` (요청 타임아웃 **30초**)
- 실행 예시:
  ```powershell
  cd app
  flutter pub get
  flutter analyze
  flutter run -d chrome --dart-define=API_BASE_URL=https://<render-service-url>
  ```
