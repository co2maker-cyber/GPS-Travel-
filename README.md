# 여행 기록장

친구와 함께한 여행을 **누구랑 갔는지 · 어디를 들렀는지 · 어디서 사진을 찍었는지** 기록하는 웹앱이에요.
이동 경로와 사진 위치가 [OpenStreetMap](https://www.openstreetmap.org) 지도 위에 그려져요.

**바로 쓰기 (GitHub Pages를 켠 뒤):** https://co2maker-cyber.github.io/GPS-Travel-/

## 할 수 있는 것

- **여행 만들기:** 여행 이름, 날짜, 함께 간 친구를 적어요. 왼쪽 "함께한 친구"를 누르면 그 친구와 간 여행만 모아 봐요.
- **장소 추가:** 장소 이름을 쓰고 **검색**하면 OpenStreetMap에서 좌표를 찾아 줘요. **지도에서 찍기**나 **지금 내 위치**로도 위치를 정할 수 있어요.
- **이동 경로:** 장소를 순서대로 이은 경로가 지도에 그려지고, 대략적인 직선 거리를 보여 줘요. 각 장소에는 "다음 장소까지 길"(OSM 길찾기) 링크가 있어요.
- **GPS 경로 기록:** **● GPS 경로 기록**을 켜 두면 사진이 없어도 내가 움직인 길이 지도에 주황색 선으로 그려지고, 거리가 계산돼요. (웹에서는 화면을 켜 둬야 하고, 안드로이드 앱은 화면을 꺼도 기록돼요.)
- **사진:** 사진을 올리면 사진 안의 GPS와 촬영 시간을 읽어 가까운 장소에 자동으로 붙여요. 지도에는 사진 썸네일 핀이 표시돼요.
- **친구와 함께 기록:** 여행을 공유하면 6자리 초대 코드가 생겨요. 친구들이 코드나 초대 링크로 참여하면, 각자 휴대폰에서 올린 장소와 사진이 모두에게 바로 보여요. 누가 추가했는지도 표시돼요. 인터넷이 끊겨도 기록하고, 연결되면 자동으로 올라가요.
- **공유:**
  - 여행 파일 보내기: 사진까지 담긴 `.json` 파일을 친구에게 보내요. 친구는 앱에서 **파일 가져오기**로 열어요.
  - 요약 글 복사: 카카오톡에 붙여 넣기 좋은 글이에요.
  - 경로 파일(GeoJSON): [uMap](https://umap.openstreetmap.fr/ko/)에 넣으면 링크로 공유할 수 있는 OSM 지도가 만들어져요.
- **휴대폰 앱처럼 설치:** 휴대폰 브라우저 메뉴에서 "홈 화면에 추가"를 누르면 앱처럼 열려요.

## 안드로이드 앱으로 쓰기 (화면을 꺼도 GPS 기록)

1. 휴대폰으로 https://co2maker-cyber.github.io/GPS-Travel-/download/trip-log.apk 를 열어 내려받아요.
2. 내려받은 파일을 누르고, "출처를 알 수 없는 앱" 경고가 나오면 **설정 → 이 출처 허용**을 켠 뒤 **설치**를 눌러요.
3. **여행 기록장** 앱을 열고 **● GPS 경로 기록**을 누르면 위치·알림 권한을 물어요. 둘 다 허용해 주세요.
4. 기록 중에는 알림창에 "이동 경로를 기록하고 있어요"가 떠 있고, 화면을 끄거나 다른 앱을 써도 계속 기록돼요.

- 앱과 브라우저(홈 화면 웹앱)는 기록을 **따로** 보관해요. 웹앱에서 **전체 백업 내려받기** → 앱에서 **파일 가져오기**로 옮기세요.
- 배터리 절약 설정이 강하면 기록이 끊길 수 있어요. 설정 → 애플리케이션 → 여행 기록장 → 배터리 → **제한 없음**으로 두면 안정적이에요.

## 아이폰에서 앱으로 쓰기

1. **Safari**로 https://co2maker-cyber.github.io/GPS-Travel-/ 를 열어요. 카카오톡에서 링크를 눌렀다면 ⋯ 메뉴의 **다른 브라우저로 열기**로 Safari에서 열어 주세요.
2. 아래쪽 **공유 버튼**을 누르고 **홈 화면에 추가**를 눌러요. 목록에 없으면 맨 아래 **동작 편집**에서 추가할 수 있어요.
3. 홈 화면의 **여행기록** 아이콘으로 열면 주소창 없이 전체 화면 앱처럼 열려요.

- 앱 안의 **휴대폰에 앱으로 설치** 버튼을 누르면 같은 안내가 나와요. 안드로이드 Chrome에서는 바로 설치 버튼이 떠요.
- 아이폰에서는 Safari와 홈 화면 앱이 기록을 **따로** 보관해요. Safari에서 이미 기록했다면 **전체 백업 내려받기 → 파일에 저장** 후, 홈 화면 앱에서 **파일 가져오기**로 옮기세요.
- 홈 화면 앱으로 쓰면, 오래 열지 않은 사이트의 데이터를 지우는 Safari 규칙이 적용되지 않아요.
- 사진의 위치 정보는 아이폰 설정에 따라 빠질 수 있어요. 사진을 고를 때 화면 위 **옵션**에서 **위치**를 켜 두면 사진 위치가 함께 들어와요.

## 친구와 함께 기록하기 설정 (처음 한 번, 앱 관리자만)

함께 기록 기능은 무료 [Supabase](https://supabase.com) 서버를 써요. 아래 설정을 한 번만 하면 돼요.

1. https://supabase.com 에 가입하고 **New project**를 만들어요. Region은 **Northeast Asia (Seoul)**, 비밀번호는 아무거나 정해서 보관하세요.
2. 왼쪽 메뉴 **SQL Editor → New query**에 이 저장소의 [`supabase/schema.sql`](supabase/schema.sql) 내용을 전부 붙여 넣고 **Run**을 눌러요.
3. **Authentication → Sign In / Providers**(또는 Providers)에서 **Allow anonymous sign-ins**를 켜고 저장해요. 친구들이 회원가입 없이 쓰게 해 줘요.
4. **Project Settings → API**(또는 API Keys)에서 두 값을 복사해요.
   - **Project URL** (예: `https://abcd1234.supabase.co`)
   - **anon / publishable 키** (`eyJ...` 또는 `sb_publishable_...`로 시작)
5. [`config.js`](config.js)의 `supabaseUrl`, `supabaseKey`에 넣고 커밋하면 끝이에요.

> ⚠️ **service_role / secret 키는 절대 넣지 마세요.** anon(publishable) 키는 공개돼도 괜찮게 만들어져 있고, 접근 규칙(`schema.sql`)이 같은 여행 멤버에게만 기록과 사진을 열어 줘요.

**무료 플랜에서 알아 둘 점**
- 사진 저장 공간은 1GB예요. 사진 한 장이 0.3~0.5MB라서 대략 2,000장 넘게 올릴 수 있어요.
- 일주일 넘게 아무도 쓰지 않으면 프로젝트가 잠시 멈춰요. Supabase 대시보드에서 **Restore**를 누르면 다시 켜져요. 여행 직전에 한 번 열어 확인하세요.

### 휴대폰 앱과 웹 연동 (내 기기 연결)
위 서버 설정을 마친 뒤 쓸 수 있어요.
1. 한 기기(예: 안드로이드 앱)에서 왼쪽 **다른 기기와 연결 → 연결 코드 만들기**를 눌러 8자리 코드를 받아요.
2. 다른 기기(예: 웹)에서 **다른 기기와 연결**을 누르고 그 코드를 넣어요.
3. 이제 두 기기의 모든 여행(장소·사진·GPS 경로)이 자동으로 맞춰져요. 새로 만든 여행도, 지운 여행도 양쪽에 반영돼요.

- 여러 기기가 같은 길을 기록해도 거리는 가장 긴 기록 하나로 계산해요.
- 기록 중인 GPS 경로는 1분에 한 번씩 서버에 올라가요.

### 여행에서 쓰는 법
1. 한 사람이 여행을 만들고 **공유 → 함께 기록 시작**을 눌러요.
2. **초대 링크 보내기**로 카카오톡 단톡방에 링크를 보내요. 친구는 링크를 열고(아이폰은 Safari로) 이름을 넣으면 참여돼요. 코드를 직접 알려 주고 **초대 코드로 참여**에 넣어도 돼요.
3. 각자 장소·사진·메모를 올리면 모두에게 보여요. 같은 장소를 두 사람이 동시에 고치면 나중에 올린 쪽이 남아요.

## 데이터는 어디에 저장되나요?

- 기록과 사진은 먼저 **지금 쓰는 기기의 브라우저(IndexedDB)**에 저장돼요.
- **함께 기록**을 켠 여행만 Supabase 서버에도 올라가고, 그 여행의 멤버만 볼 수 있어요. 나머지 여행은 서버로 보내지지 않아요.
- 그래서 기기를 바꾸거나 브라우저 데이터를 지우면 기록이 사라져요. 왼쪽 아래 **전체 백업 내려받기**로 가끔 백업하고, 새 기기에서는 **파일 가져오기**로 복원하세요.
- 사진은 긴 변 1600px JPEG로 줄여서 저장해요. 줄일 때 사진 속 위치 정보는 지워지고, 앱이 읽어 둔 좌표만 기록에 남아요.

## 사용하는 외부 서비스

| 서비스 | 용도 | 비고 |
|---|---|---|
| OpenStreetMap 타일 (`tile.openstreetmap.org`) | 지도 배경 | [타일 사용 정책](https://operations.osmfoundation.org/policies/tiles/). 개인·소규모 사용 기준이에요. 사용자가 많아지면 MapTiler 같은 타일 업체로 바꿔야 해요. |
| Nominatim (`nominatim.openstreetmap.org`) | 장소 검색, 좌표 → 장소 이름 | [사용 정책](https://operations.osmfoundation.org/policies/nominatim/). 버튼을 누를 때만 요청해요. |
| Leaflet 1.9.4 (cdnjs) | 지도 라이브러리 | |
| exifr 7.1.3 (jsDelivr) | 사진의 GPS·촬영 시간 읽기 | |
| Supabase (supabase-js 2.49.4) | 함께 기록: 데이터·사진 저장, 실시간 알림 | 함께 기록을 켠 여행만 |

지도 데이터 © OpenStreetMap 기여자, ODbL.

## 파일 구성

```
index.html             앱 전체 (HTML·CSS·JavaScript 한 파일)
config.js              Supabase 주소와 공개 키 (함께 기록용)
supabase/schema.sql    Supabase에 한 번 실행하는 표·접근 규칙·사진 저장소 설정
sw.js                  오프라인에서도 앱 화면이 열리게 하는 서비스 워커
manifest.webmanifest   홈 화면 설치 정보
icon.svg, icon-*.png   앱 아이콘
native/                안드로이드 앱(Capacitor) 프로젝트
download/trip-log.apk  설치용 안드로이드 앱 파일
```

### 안드로이드 앱 다시 빌드하기

필요한 것: Node 24 이상, JDK 21, Android SDK(platform 37, build-tools 37).
서명 키(`native/android/triplog-release.jks`)와 `native/android/keystore.properties`는 저장소에 올리지 않아요. **같은 키로 서명해야 기존 앱 위에 업데이트(데이터 유지)** 되니 따로 잘 보관하세요.

```bash
cd native
npm install
npm run apk     # index.html 복사 → cap sync → 서명된 APK 빌드
cp android/app/build/outputs/apk/release/app-release.apk ../download/trip-log.apk
```

업데이트할 때는 `native/android/app/build.gradle`의 `versionCode`를 1씩 올려 주세요.

빌드 과정은 없어요. `index.html`을 고치고 `main` 브랜치에 올리면 GitHub Pages에 1~2분 뒤 반영돼요.
`sw.js`를 고치면 맨 위 `CACHE` 이름의 숫자를 올려 주세요(예: `trip-log-v2`).

로컬에서 확인하려면:

```bash
python3 -m http.server 8000
# 브라우저에서 http://localhost:8000
```
