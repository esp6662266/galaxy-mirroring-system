# 설치 프로그램 직접 빌드

Xcode Command Line Tools가 설치된 macOS에서 실행합니다.

```bash
chmod +x Installer/build-installer.sh
./Installer/build-installer.sh
```

스크립트는 다음 작업을 자동으로 수행합니다.

1. Genymobile GitHub Release에서 scrcpy 4.1 공식 macOS arm64/x86_64 정적 빌드를 다운로드합니다.
2. 고정된 SHA-256 체크섬으로 두 아카이브를 검증합니다.
3. AppKit 메뉴 앱을 arm64와 x86_64로 각각 컴파일한 뒤 Universal Binary로 결합합니다.
4. 런타임, LaunchAgent 템플릿, 자동 실행 스크립트를 PKG payload로 구성합니다.
5. ad-hoc 앱 서명 후 `pkgbuild`로 설치 패키지를 생성합니다.

결과물은 다음 경로에 생성됩니다.

```text
build/Galaxy-Mirroring-System-Installer-1.0.0.pkg
```

Developer ID Installer 인증서가 있다면 배포 전 `productsign`으로 PKG에 서명하고 Apple 공증을 진행하는 것을 권장합니다.
