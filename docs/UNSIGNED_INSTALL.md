# 인증되지 않은 PKG 설치

## 왜 차단되나요?

v1.0.0 PKG는 Apple Developer ID Installer 인증서로 서명하거나 Apple에 공증하지 않았습니다. 파일이 변조됐다는 의미가 아니라, macOS가 개발자의 신원을 Apple 인증서로 확인할 수 없다는 의미입니다.

## 권장: 시스템 설정에서 승인

1. PKG를 한 번 실행해 차단 메시지가 나오게 합니다.
2. **시스템 설정 → 개인정보 보호 및 보안**을 엽니다.
3. 보안 영역에서 해당 PKG 옆의 **그래도 열기**를 누릅니다.
4. Mac 로그인 암호 또는 Touch ID로 승인합니다.
5. 설치 프로그램을 다시 실행합니다.

## 대안: 터미널에서 이 패키지만 설치

다운로드 전에 GitHub Release의 체크섬과 파일을 비교합니다.

```bash
cd "$HOME/Downloads"
shasum -a 256 Galaxy-Mirroring-System-Installer-1.0.0.pkg
```

정상 체크섬:

```text
fb92cc26e10973250ccb9adb64b4b3848587128f60151c0d5ac01a1765daff14
```

일치하면 다음 명령으로 설치합니다.

```bash
xattr -d com.apple.quarantine Galaxy-Mirroring-System-Installer-1.0.0.pkg 2>/dev/null || true
sudo installer -allowUntrusted -pkg Galaxy-Mirroring-System-Installer-1.0.0.pkg -target /
```

이 방법은 Gatekeeper 전체를 끄지 않습니다. 다운로드한 해당 PKG만 대상으로 하므로 `sudo spctl --master-disable` 같은 시스템 전체 보안 해제 명령은 필요하지 않습니다.

## 정식 공개 배포에 필요한 것

경고 없이 더블클릭 설치하려면 Apple Developer Program 가입 후 다음 과정이 필요합니다.

1. `Developer ID Application` 인증서로 앱 서명
2. `Developer ID Installer` 인증서로 PKG 서명
3. Apple notary service 제출
4. 공증 티켓 stapling

이 저장소는 현재 필요한 Developer ID 인증서가 없어 해당 서명·공증을 포함하지 않습니다.
