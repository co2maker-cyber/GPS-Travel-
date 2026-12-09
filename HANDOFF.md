# HANDOFF — 여행 기록장 GPS-Travel (2026-12-09)

## 목표
- 친구와 여행 중 함께 기록하는 앱: 동행·이동경로·사진 촬영 위치 기록
- 아이폰 홈화면 앱(PWA) + 친구 실시간 공유(Supabase)

## 현황
✓ GitHub 저장소 co2maker-cyber/GPS-Travel- (끝에 하이픈, public), main 브랜치, 최신 커밋 e24470b
✓ GitHub Pages 켜짐 → https://co2maker-cyber.github.io/GPS-Travel-/ 정상 배포 확인
✓ Leaflet 1.9.4 + OSM 타일 지도, Nominatim 장소검색·역지오코딩, 지도에서 찍기, 지금 내 위치
✓ 사진 EXIF(exifr 7.1.3) GPS·시간 → 가까운 장소 자동 배치, IndexedDB 저장(trips/photos/base 스토어, DB 'trip-log' v2)
✓ 백업/가져오기(JSON), 여행 파일 보내기, 요약 복사, uMap용 GeoJSON
✓ 아이폰 PWA: apple meta, safe-area, 설치 안내 다이얼로그(카톡 인앱 감지), 입력 16px, 휴대폰은 공유시트로 파일 저장
✓ 실시간 공유 코드 작성·푸시: 초대코드 6자리, #join-CODE 링크, 오프라인 큐(base 비교 diff), 실시간 구독+20초 폴링
✓ 가짜 백엔드 2폰 테스트 통과(참여·추가·동시수정·오프라인→온라인·삭제 반영)
△ Supabase 실서버 미설정 — config.js supabaseUrl/supabaseKey 빈 값 → 공유 기능 비활성 상태
✗ 실제 아이폰 설치·공유시트·위치권한 미검증
✗ 라이브 Nominatim 검색 미검증 — 헤드리스 UA 차단(curl은 200·CORS 허용 확인). UA 위장 테스트는 권한 거부됨, 재시도 금지

## 결정사항
- Supabase 채택(사용자 선택 "실시간 공유") — 무료, 익명 로그인, RLS, 실시간
- 익명 로그인(signInAnonymously) — 친구 회원가입 불필요
- 사진 버킷 비공개 + signed URL — 사생활
- 새 참여자는 첫 pull 전 trip 정보 push 안 함(diff에서 b.trip 비면 생략) — 참여 시 제목 지워지던 버그 수정
- 다운로드 파일명 ASCII(trip-log-backup-날짜.json) — 한글명 일부 브라우저에서 "download"로 바뀜
- 동시수정 = 마지막 저장 우선(항목 단위)

## 이슈/주의
- 이 세션은 GitHub 저장소 생성·Pages API 불가(403). 기존 저장소 push만 가능
- sw.js 수정 시 CACHE 이름 올릴 것(현재 trip-log-v4)
- Supabase 무료: 1주 미사용 시 일시정지 → 대시보드 Restore. 저장공간 1GB
- service_role/secret 키 절대 받지 말 것. anon/publishable 키만
- Claude 아티팩트 버전(https://claude.ai/artifact/XqQQUrW113WH8doHbaSEco, slug f9b448d4-f783-42a9-8b56-afbe7864f828)은 별개 구버전, OSM 타일 CSP 차단. 데이터 이관 안 됨
- 사용자: 한국어, 커밋 메시지 한국어

## 다음 할 일
1. 사용자에게 Supabase Project URL + anon(publishable) 키 받기 (README "친구와 함께 기록하기 설정" 1~4단계: 프로젝트 생성 Seoul, supabase/schema.sql 실행, Anonymous sign-ins 켜기)
2. /home/user/gps-travel-/config.js 에 값 입력 → 커밋·push
3. *.supabase.co 접근 가능 여부 확인 후 실서버로 2컨텍스트 테스트(/tmp/claude-0/s/096592784007/scratchpad/two-phones.js 참고, 가짜 백엔드 라우팅 제거)
4. 라이브 사이트 반영 확인(curl로 config 반영 대기)
5. 사용자 실기기 확인 요청: 아이폰 홈화면 추가, 초대 링크 참여, 사진 업로드

## 참조
- 저장소 클론: /home/user/gps-travel- (세션 등록됨)
- 파일: /home/user/gps-travel-/index.html — 앱 전체(HTML·CSS·JS, 동기화 모듈 포함: ensureAuth/diff/push/pull/mergeList/sync/watch/startShare/joinTrip/leaveTrip)
- 파일: /home/user/gps-travel-/supabase/schema.sql — 테이블 trips/members/stops/photos, is_member(), join_trip RPC, RLS, storage 버킷 'photos', realtime publication
- 파일: /home/user/gps-travel-/config.js — window.TRIP_CONFIG {supabaseUrl, supabaseKey}
- 파일: /home/user/gps-travel-/sw.js, manifest.webmanifest, icon-180/192/512.png, README.md
- 라이브러리: @supabase/supabase-js@2.49.4 UMD(jsDelivr), leaflet 1.9.4(cdnjs)
- 명령: `cd /home/user/gps-travel- && python3 -m http.server 8767` (로컬 테스트)
- 푸시: `git -c push.negotiate=true push origin main`, 커밋 author co2maker-cyber <co2maker-cyber@users.noreply.github.com>
