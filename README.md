# 여행 기록장

친구와 함께한 여행을 **누구랑 갔는지 · 어디를 들렀는지 · 어디서 사진을 찍었는지** 기록하는 웹앱이에요.
이동 경로와 사진 위치가 [OpenStreetMap](https://www.openstreetmap.org) 지도 위에 그려져요.

**바로 쓰기 (GitHub Pages를 켠 뒤):** https://co2maker-cyber.github.io/GPS-Travel-/

## 할 수 있는 것

- **여행 만들기:** 여행 이름, 날짜, 함께 간 친구를 적어요. 왼쪽 "함께한 친구"를 누르면 그 친구와 간 여행만 모아 봐요.
- **장소 추가:** 장소 이름을 쓰고 **검색**하면 OpenStreetMap에서 좌표를 찾아 줘요. **지도에서 찍기**나 **지금 내 위치**로도 위치를 정할 수 있어요.
- **이동 경로:** 장소를 순서대로 이은 경로가 지도에 그려지고, 대략적인 직선 거리를 보여 줘요. 각 장소에는 "다음 장소까지 길"(OSM 길찾기) 링크가 있어요.
- **사진:** 사진을 올리면 사진 안의 GPS와 촬영 시간을 읽어 가까운 장소에 자동으로 붙여요. 지도에는 사진 썸네일 핀이 표시돼요.
- **공유:**
  - 여행 파일 보내기: 사진까지 담긴 `.json` 파일을 친구에게 보내요. 친구는 앱에서 **파일 가져오기**로 열어요.
  - 요약 글 복사: 카카오톡에 붙여 넣기 좋은 글이에요.
  - 경로 파일(GeoJSON): [uMap](https://umap.openstreetmap.fr/ko/)에 넣으면 링크로 공유할 수 있는 OSM 지도가 만들어져요.
- **휴대폰 앱처럼 설치:** 휴대폰 브라우저 메뉴에서 "홈 화면에 추가"를 누르면 앱처럼 열려요.

## 데이터는 어디에 저장되나요?

- 모든 기록과 사진은 **지금 쓰는 기기의 브라우저(IndexedDB)에만** 저장돼요. 서버로 보내지지 않아요.
- 그래서 기기를 바꾸거나 브라우저 데이터를 지우면 기록이 사라져요. 왼쪽 아래 **전체 백업 내려받기**로 가끔 백업하고, 새 기기에서는 **파일 가져오기**로 복원하세요.
- 사진은 긴 변 1600px JPEG로 줄여서 저장해요. 줄일 때 사진 속 위치 정보는 지워지고, 앱이 읽어 둔 좌표만 기록에 남아요.

## 사용하는 외부 서비스

| 서비스 | 용도 | 비고 |
|---|---|---|
| OpenStreetMap 타일 (`tile.openstreetmap.org`) | 지도 배경 | [타일 사용 정책](https://operations.osmfoundation.org/policies/tiles/). 개인·소규모 사용 기준이에요. 사용자가 많아지면 MapTiler 같은 타일 업체로 바꿔야 해요. |
| Nominatim (`nominatim.openstreetmap.org`) | 장소 검색, 좌표 → 장소 이름 | [사용 정책](https://operations.osmfoundation.org/policies/nominatim/). 버튼을 누를 때만 요청해요. |
| Leaflet 1.9.4 (cdnjs) | 지도 라이브러리 | |
| exifr 7.1.3 (jsDelivr) | 사진의 GPS·촬영 시간 읽기 | |

지도 데이터 © OpenStreetMap 기여자, ODbL.

## 파일 구성

```
index.html             앱 전체 (HTML·CSS·JavaScript 한 파일)
sw.js                  오프라인에서도 앱 화면이 열리게 하는 서비스 워커
manifest.webmanifest   홈 화면 설치 정보
icon.svg, icon-*.png   앱 아이콘
```

빌드 과정은 없어요. `index.html`을 고치고 `main` 브랜치에 올리면 GitHub Pages에 1~2분 뒤 반영돼요.
`sw.js`를 고치면 맨 위 `CACHE` 이름의 숫자를 올려 주세요(예: `trip-log-v2`).

로컬에서 확인하려면:

```bash
python3 -m http.server 8000
# 브라우저에서 http://localhost:8000
```
