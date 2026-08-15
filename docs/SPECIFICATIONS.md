# 상세 사양

## 구성

```text
LaunchAgent (자동 실행 감시)
  └─ scrcpy-auto.sh
      ├─ ADB로 USB Android 기기 검색
      ├─ 선택된 프로필 로드
      └─ scrcpy 실행 및 연결 종료 후 복구

Scrcpy Mirror Modes.app
  ├─ 5개 프로필 선택
  ├─ 현재 모드를 파일에 저장
  └─ LaunchAgent 재시작
```

## 런타임

- scrcpy: 4.1
- ADB: 37.0.0
- 영상: H.264, Qualcomm `c2.qti.avc.encoder`
- 렌더러: Metal
- 오디오: RAW
- 키보드: Android UHID
- 대상 아키텍처: `arm64`, `x86_64`
- 메뉴 앱: Swift/AppKit Universal Binary
- 서비스 감시 주기: 2초

현재 v1.0.0은 Qualcomm H.264 인코더를 명시합니다. 해당 인코더가 없는 Android 기기에서는 `Sources/scrcpy-auto.sh`의 `--video-encoder=c2.qti.avc.encoder` 옵션을 제거해 scrcpy가 기본 인코더를 자동 선택하게 할 수 있습니다.

## 모드 저장

선택한 모드는 다음 파일에 한 줄의 ID로 저장됩니다.

```text
~/Library/Application Support/scrcpy-auto/mode
```

허용 값은 `balanced`, `quality`, `latency`, `performance`, `economy`입니다. 값이 없거나 알 수 없는 경우 균형 모드가 적용됩니다.

## 기기 선택

1. 이전에 정상 연결된 기기 일련번호를 확인합니다.
2. 사용할 수 없으면 `adb devices -l`에서 USB 상태가 `device`인 첫 기기를 선택합니다.
3. USB 표식이 없으면 승인된 첫 Android 기기를 선택합니다.
4. 선택된 일련번호는 로컬 지원 폴더에만 저장되며 저장소나 로그에 포함하지 않습니다.

## 보안 및 개인정보

- 네트워크 서버를 열지 않으며 기본 구성은 USB 연결만 사용합니다.
- 스마트폰의 USB 디버깅 승인 없이는 제어할 수 없습니다.
- 영상과 오디오는 로컬 Mac으로 직접 전송되며 이 프로젝트가 외부 서버로 업로드하지 않습니다.
- 설치 프로그램은 현재 Developer ID 서명 및 Apple 공증이 없습니다.

## 설치 프로그램

- 패키지 식별자: `com.kimbumjoo.galaxy-mirror-system`
- 버전: `1.0.0`
- 설치 권한: 관리자(root)
- 앱 최소 macOS: 13.0
- 앱 코드 서명: ad-hoc
- PKG 서명/공증: 없음
