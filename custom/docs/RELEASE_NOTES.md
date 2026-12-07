# Daeyoung Ground Control (KEVA GCS) 릴리즈 노트

## 1.0.1 — 2026-11-30

| 항목 | 내용 |
|---|---|
| 제품 | Daeyoung Ground Control (MIL), Daeyoung Ground Control CE (COM) |
| 기반 | QGroundControl Stable_V5.0 (v5.0.8 계열), Qt 6.8.3 MSVC2022 64-bit |
| 저장소 / 브랜치 | `Raphael0309/daeyoung_control` / `custom/main` |
| 기준 커밋 | `c9bef17` |
| 설치 파일 | `DaeyoungGCS-1.0.1-setup.exe` (MIL), `DaeyoungGCS_CE-1.0.1-setup.exe` (COM) |
| 확인 환경 | Windows 빌드(MIL/COM), PX4 v1.16 SITL(Gazebo, 표준 VTOL) |

> 제품 버전은 1.0.1 그대로입니다. 이전에 1.0.1로 만든 시험용 설치 파일과 구분하려면
> `custom/cmake/CustomOverrides.cmake`의 `KEVA_PRODUCT_VERSION`을 올린 뒤 설치 파일을 다시 만드십시오.

---

### 새 기능 — 화면 (MIL / COM 공통)

**공통 외형**
- KEVA 색상 팔레트(Deep Sky Blue, Neon Green, Yellow, Orange, Red, Brown, 검정 바탕) 적용, 전체 글꼴 Arial
- UI 언어를 PC 언어와 관계없이 영어로 고정(언어 설정 항목 숨김)
- Google 지도 지명도 영어로 요청(`hl=en`)

**상단 툴바**
- 좌측: 회사 로고(메뉴), 기체 상태 박스(Not Ready 빨강 / 주의 노랑 / Ready To Fly 파랑, 미연결 회색)
- 비행 모드(흰색, PX4 "Return"은 "Safe Recovery"로 표시), 클릭 시 모드 선택
- MR/FW 표시(MR 녹색, FW 파랑), 클릭 시 VTOL 전환 메뉴
- GPS: 위성 수와 HDOP를 작은 두 줄로, 고정 수준(3D, RTK 등)을 크게 볼드로 표시. 위성 수·고정 수준·HDOP 중 가장 나쁜 항목의 색을 따름
- 배터리: 전압과 전류를 작은 두 줄로, 잔량 %를 크게 볼드로 표시. 31% 이상 녹색, 16–30% 노랑, 15% 이하 빨강
- MR/FW·GPS·배터리는 모서리가 둥근 블록으로 묶음(상태 박스와 같은 높이)
- 우측 끝: 기체 연결 시 "KEVA" 브랜드 표시

**Fly 화면**
- 좌측 툴스트립: Takeoff, Return, Pause(비행 중에만), Resume Mission(지상에서는 Start Mission)
- 기본 지도 Google Hybrid, 기체 아이콘은 네온 그린 헤딩 화살표
- 지도 클릭 메뉴에 MGRS 좌표 추가
- 하단 고정 띠(화면 높이의 30%): 영상창 | HUD | Status Data 패널. 지도와 영상은 띠 위쪽에서 끝나 패널에 가려지지 않음
- 영상창: 항상 표시, 클릭 시 지도와 전환, 더블 클릭 시 별도 창, 접기·크기 조절 가능.
  영상이 없거나 끊기면 검은 바탕에 빨간 "Video Transmission Disconnected"(끊긴 뒤 약 5초).
  영상은 잘림 없이 맞춤(No Crop)이 기본
- HUD: 하늘 Deep Sky Blue / 지면 Brown, 헤딩 테이프, 대기속도 테이프, 상대고도(REL) 테이프와 상승률 리본,
  피치 눈금 5°/10°, 뱅크 눈금 10/20/30/45/60°, 하단에 GS·비행시간(이륙 기준)·롤/피치·MSL 고도·상승률
- Status Data 패널: Alt.(Rel), Air Spd., Gnd Spd., Comm.(5초 평균 통신 품질), Thr%(FW, M1–M4),
  Position(위경도 7자리, MGRS), Wind, Dist.(Home, GCS, Flight, Next WP), Direct(Home, GCS, Next WP 방위)
- 목표 고도·대기속도 다이얼: Alt.(Rel)·Air Spd. 칸 클릭 → 다이얼(15°당 한 단계, 휠, 직접 입력) → 밀어서 확정.
  고도 10–5000 m(10 m 단위, 미션/이륙 중이면 Hold 후 새 고도 유지), 대기속도 FW_AIRSPD_MIN–MAX(최대 100 m/s, 고정익 비행 중에만)

**창 / 메인 메뉴**
- 제목 표시줄 없이 전체화면으로 실행(마지막으로 사용한 모니터)
- 좌상단 로고 메뉴에 Minimize, Exit Application 추가. 종료 시 저장 안 한 미션·미전송 파라미터·연결 기체 확인을 그대로 거치며,
  기체가 Arm 상태면 링크 손실 failsafe 경고를 표시(종료는 가능). Alt+F4도 같은 확인을 거침

**Plan 화면**
- 각 구간 가운데에 구간 거리를 작은 흰 글씨로 표시
- 지도 우측 하단(미션 목록 왼쪽) 커서 정보 패널: 마우스 위치의 위경도, MGRS, 지형 고도(AMSL)

### 새 기능 — 보안 (MIL 전용)
- 실행 시 로그인(관리자 2, 사용자 1 계정), 비밀번호 정책(9–64자, 연속/반복 문자·사전 단어 금지, 90일 만료, 1년 내 재사용 금지)
- 3회 연속 또는 하루 6회 실패 시 잠금, 존재하지 않는 ID도 같은 방식으로 처리
- 비밀번호는 PBKDF2-HMAC-SHA256(600,000회, 16바이트 솔트), 계정 파일은 Windows DPAPI로 암호화
- 감사 로그: 해시 체인으로 연결된 암호화 기록 + Windows 이벤트 로그 동시 기록.
  로그인, 명령 차단, 목표 고도/속도 명령(ALTITUDE_COMMAND / AIRSPEED_COMMAND) 등 기록
- 역할 분리: 관리자는 모니터링 전용(비행 명령·조이스틱·Plan 차단), 사용자는 기체 설정 화면 제외
- 10분 무입력 시 화면 잠금(기체 Arm 중에는 잠그지 않음)

### 설치 파일
- 에디션별 설치 파일(제품명, 설치 폴더, 시작 메뉴, 프로그램 목록 정보)
- MIL: 보안 폴더 권한 설정(일반 사용자는 삭제·권한 변경 불가), 이벤트 로그 소스 등록, 제거 시 보안 폴더 보존

### 수정된 문제
- Debug 빌드의 libevents 컴파일 오류: QGC 5.0 MAVLink와 호환되는 커밋(`077677a`)으로 고정
- 툴바 로드 실패("KevaMainStatusIndicator is not a type")
- MIL 빌드 moc 오류("Not a signal declaration")
- 확인 슬라이더의 X·화살표, 켜진 스위치 손잡이, 강조 버튼 아이콘, 나침반 "L" 표시가 배경색에 묻혀 보이지 않던 문제
- SITL에서 Thr%가 "--" 또는 0%로 나오던 문제(출력 범위를 기체 Actuator 파라미터에서 읽도록 변경)
- 툴바 블록 높이가 글자보다 작아 두 줄 글씨가 넘치던 문제

### 업데이트 시 참고
- 이전에 저장된 지도 타일은 한글 지명이 남아 있습니다. 설정 › Maps의 오프라인 지도에서 기본 타일 세트(캐시)를 지우면 영어로 다시 받습니다.
- 영상 맞춤(No Crop)과 RTSP 시간 제한(4초) 기본값은 해당 설정을 직접 바꾼 적이 없을 때만 적용됩니다.

### 알려진 제한
- Thr%: KEVA_7은 MC 모터가 AUX(FMU), 푸셔가 MAIN(IO)에 있음. PX4 기본 텔레메트리 설정은 MAIN 출력만 보내므로,
  PX4 펌웨어가 SERVO_OUTPUT_RAW_1(AUX)도 보내도록 바꾸기 전까지 텔레메트리 연결에서 M1–M4는 "--"로 표시(USB 연결은 표시)
- GCS 거리·방위는 지상국에 외부 NMEA GPS가 설정된 경우에만 표시
- 지형 고도(Plan 커서 정보)는 인터넷 연결 또는 저장된 지형 타일이 필요. 폐쇄망 운용은 DEM 연동 필요
- Comm. 품질은 MAVLink 패킷 손실 기준이며 무전기 RSSI가 아님
- 실기체 비행 시험, DShot/UAVCAN 출력, 외부 GPS 연결 상태의 GCS 거리·방위는 아직 확인하지 않음
