# Galaxy Mirroring System for macOS

USB로 연결한 Galaxy 스마트폰을 Mac에서 빠르게 제어하기 위한 **scrcpy 기반 macOS 자동 미러링 패키지**입니다. Homebrew 없이 설치할 수 있고, 메뉴 막대에서 상황에 맞는 5가지 성능 프로필을 선택할 수 있습니다.

> 이 프로젝트는 Samsung Electronics 또는 Genymobile의 공식 제품이 아닙니다. Galaxy와 Samsung은 각 소유자의 상표입니다.

## 주요 기능

- Apple Silicon과 Intel Mac 동시 지원
- scrcpy 4.1과 ADB 내장 — Homebrew 불필요
- USB 디버깅 승인 후 자동 연결 및 자동 재실행
- `UHID` 키보드를 사용한 영문·한글 입력
- Android 오디오를 Mac으로 RAW 오디오 미러링
- Metal 렌더링과 H.264 하드웨어 인코딩
- 스마트폰 화면 끄기 및 연결 중 절전 방지
- 5가지 미러링 프로필을 메뉴 막대 앱에서 즉시 전환

## 요구 사항

- macOS 13 Ventura 이상
- Apple Silicon 또는 Intel 기반 Mac
- Android 11 이상 권장(오디오 미러링은 Android 버전과 앱 정책의 영향을 받음)
- 데이터 전송이 가능한 USB 케이블
- 스마트폰의 개발자 옵션 및 USB 디버깅 활성화

## 설치

> 설치 인증 경고가 나오면 먼저 **[`INSTALL_HELP.md`](INSTALL_HELP.md) — 설치가 차단될 때 따라 하기**를 확인하세요.

1. [최신 Release](https://github.com/esp6662266/galaxy-mirroring-system/releases/latest)에서 `Galaxy-Mirroring-System-Installer-1.0.0.pkg`를 받습니다.
2. PKG 파일을 실행하고 macOS 관리자 암호를 입력합니다.
3. 스마트폰에서 **설정 → 휴대전화 정보 → 소프트웨어 정보 → 빌드번호**를 7번 눌러 개발자 옵션을 엽니다.
4. **설정 → 개발자 옵션 → USB 디버깅**을 켭니다.
5. USB로 연결한 뒤 스마트폰의 “이 컴퓨터에서 USB 디버깅을 허용하시겠습니까?” 창을 승인합니다.
6. 미러링이 자동 실행됩니다. `미러링 모드` 창 또는 메뉴 막대의 `미러링 ▾`에서 프로필을 고릅니다.

### “확인되지 않은 개발자”로 차단될 때

현재 PKG는 Apple Developer ID 서명과 공증이 없는 개인 배포용입니다. 먼저 PKG를 한 번 실행한 다음 **시스템 설정 → 개인정보 보호 및 보안 → 보안 → 그래도 열기**를 누르고 Mac 로그인 암호 또는 Touch ID로 승인하세요.

최신 macOS에서 위 버튼으로도 열리지 않으면, 터미널에서 다운로드한 **이 PKG 파일 하나만** 명시적으로 설치할 수 있습니다.

```bash
cd "$HOME/Downloads"
xattr -d com.apple.quarantine Galaxy-Mirroring-System-Installer-1.0.0.pkg 2>/dev/null || true
sudo installer -allowUntrusted -pkg Galaxy-Mirroring-System-Installer-1.0.0.pkg -target /
```

관리자 암호를 입력할 때 터미널에는 글자가 표시되지 않지만 정상입니다. 설치 파일 SHA-256은 Release 설명과 [`CHECKSUMS.txt`](CHECKSUMS.txt)에서 먼저 확인하세요.

## 프로필

| 모드 | FPS | 최대 크기 | 비트레이트 | 영상 버퍼 | 용도 |
|---|---:|---:|---:|---:|---|
| 균형 | 60 | 1920 | 12 Mbps | 20 ms | 일상 사용 |
| 최고 화질 | 60 | 2400 | 20 Mbps | 20 ms | 글자·사진 선명도 우선 |
| 초저지연 | 60 | 1600 | 10 Mbps | 0 ms | 입력 반응 우선 |
| 120FPS 성능 | 120 | 1600 | 12 Mbps | 10 ms | 고주사율 기기 |
| 저부하 | 45 | 1280 | 6 Mbps | 30 ms | 발열·CPU·대역폭 절감 |

## 사용 팁

- 미러링 창을 닫아도 백그라운드 서비스가 자동으로 다시 실행합니다.
- 모드를 선택하면 현재 scrcpy가 종료되고 새 설정으로 재시작됩니다.
- 스마트폰 화면은 미러링 중 꺼지지만 기기는 깨어 있습니다. 연결을 종료하면 화면을 다시 깨우도록 구성되어 있습니다.
- 일부 DRM 영상·보안 앱은 검은 화면 또는 무음으로 표시될 수 있습니다.
- 120FPS는 스마트폰, USB 연결, Mac 성능이 모두 지원할 때 효과가 있습니다.

## 문제 해결

### 연결되지 않음

- 충전 전용이 아닌 데이터 케이블인지 확인합니다.
- 스마트폰의 USB 디버깅 승인을 취소했다면 개발자 옵션에서 **USB 디버깅 권한 승인 취소** 후 다시 연결합니다.
- 한 번에 여러 Android 기기를 연결하지 않는 것이 좋습니다.

### 한글 입력이 안 됨

스마트폰에서 물리 키보드 레이아웃이 한국어로 설정되어 있는지 확인하세요. 이 패키지는 scrcpy의 `--keyboard=uhid` 방식을 사용합니다.

### 소리가 안 남

Android 11 이상인지 확인하고, 해당 앱이 오디오 캡처를 허용하는지 확인하세요. 통화·DRM 콘텐츠 등은 운영체제 정책상 캡처되지 않을 수 있습니다.

### 로그 확인

```text
~/Library/Logs/scrcpy-auto.log
~/Library/Logs/scrcpy-auto-launchd.log
~/Library/Logs/scrcpy-mode-menu.log
```

## 설치 위치

```text
/Applications/Scrcpy Mirror Modes.app
/Library/Application Support/Galaxy Mirror/
~/Library/Application Support/scrcpy-auto/
~/Library/LaunchAgents/com.kimbumjoo.scrcpy-auto.plist
~/Library/LaunchAgents/com.kimbumjoo.scrcpy-mode-menu.plist
```

자세한 구현 사양은 [`docs/SPECIFICATIONS.md`](docs/SPECIFICATIONS.md), 인증 차단 해결은 [`docs/UNSIGNED_INSTALL.md`](docs/UNSIGNED_INSTALL.md), 직접 빌드하는 방법은 [`Installer/README.md`](Installer/README.md)를 참고하세요.

## 라이선스

이 저장소의 자체 작성 코드는 [MIT License](LICENSE)로 배포됩니다. 설치 패키지에 포함된 scrcpy는 Genymobile의 Apache License 2.0 프로젝트이며, ADB를 포함한 제3자 구성요소에는 각각의 라이선스가 적용됩니다. 자세한 내용은 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)를 확인하세요.
