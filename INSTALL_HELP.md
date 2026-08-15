# 설치가 차단될 때 따라 하기

Galaxy Mirroring System v1.0.0은 Apple Developer ID 인증서가 없는 개인 배포용 PKG입니다. 경고가 나와도 아래 방법으로 설치할 수 있습니다.

## 방법 1: 시스템 설정에서 허용

1. `Galaxy-Mirroring-System-Installer-1.0.0.pkg`를 한 번 실행합니다.
2. 차단 경고가 나오면 **확인**을 누릅니다.
3. Mac에서 **시스템 설정 → 개인정보 보호 및 보안**을 엽니다.
4. 아래쪽 보안 영역에서 `Galaxy-Mirroring-System-Installer-1.0.0.pkg` 옆의 **그래도 열기**를 누릅니다.
5. Touch ID 또는 Mac 로그인 암호로 승인합니다.
6. 다시 PKG를 실행해 설치합니다.

## 방법 2: 터미널에 그대로 붙여넣기

PKG가 `다운로드` 폴더에 있는 상태에서 터미널을 열고 아래 전체를 붙여넣습니다.

```bash
cd "$HOME/Downloads"
shasum -a 256 Galaxy-Mirroring-System-Installer-1.0.0.pkg
xattr -d com.apple.quarantine Galaxy-Mirroring-System-Installer-1.0.0.pkg 2>/dev/null || true
sudo installer -allowUntrusted -pkg Galaxy-Mirroring-System-Installer-1.0.0.pkg -target /
```

체크섬 첫 줄이 다음 값과 같아야 합니다.

```text
fb92cc26e10973250ccb9adb64b4b3848587128f60151c0d5ac01a1765daff14
```

관리자 암호 입력 중에는 터미널에 글자나 점이 표시되지 않습니다. 암호를 입력하고 Return을 누르면 됩니다.

다음 메시지가 나오면 설치 성공입니다.

```text
installer: The install was successful.
```

## 파일을 찾을 수 없다고 나올 때

브라우저가 파일 이름 뒤에 `(1)` 같은 번호를 붙였을 수 있습니다. Finder의 다운로드 폴더에서 파일 이름을 아래와 정확히 맞춘 뒤 다시 실행하세요.

```text
Galaxy-Mirroring-System-Installer-1.0.0.pkg
```

이 절차는 Mac의 Gatekeeper 전체를 끄지 않으며, 다운로드한 해당 PKG만 대상으로 합니다.
