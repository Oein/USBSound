# USB Sound

USB 장치가 연결/해제될 때 알림음을 재생하는 macOS 메뉴바 유틸리티.

Windows에서 USB를 꽂고 뺄 때 들리는 그 소리가 그리워서 만든 작은 앱.

## 기능

- USB 연결/해제 이벤트 감지 (IOKit)
- 연결/해제 각각에 다른 사운드 지정
  - macOS 기본 시스템 사운드 (`/System/Library/Sounds`)
  - 사용자 커스텀 오디오 파일 (`.wav`, `.aiff`, `.mp3` 등)
- 사운드 미리 듣기 (Preview)
- 로그인 시 자동 실행 (`SMAppService`)
- 메뉴바 전용 — Dock에 표시 안 됨 (`LSUIElement`)

## 요구사항

- macOS 13 (Ventura) 이상
- Swift 5.7+ (빌드 시)

## 설치

### DMG로 설치

1. [Releases](#)에서 `USBSound.dmg` 다운로드 (또는 직접 빌드)
2. DMG 마운트 → `USBSound.app`을 `Applications` 폴더로 드래그
3. 첫 실행 시 Gatekeeper 경고가 뜨면 우클릭 → "열기"
   - 또는 터미널에서: `xattr -dr com.apple.quarantine /Applications/USBSound.app`

### 직접 빌드

```sh
git clone <repo-url>
cd macos-usb-sound
./make_dmg.sh        # .app + .dmg 생성
# 또는
./make_app.sh        # .app만 생성
open USBSound.app
```

## 사용

1. 실행하면 메뉴바에 케이블 아이콘이 생깁니다
2. 아이콘 클릭 → **Settings…** 로 설정 창 열기
3. Connect / Disconnect 각각에 사운드 선택
   - **System sound**: macOS 기본 사운드 중 선택
   - **Choose File…**: 본인의 오디오 파일 지정
   - **Preview**: 선택한 사운드 미리 듣기
4. **Launch at login** 토글로 로그인 시 자동 실행 설정

## Windows USB 사운드를 쓰고 싶다면

저작권상 Windows 시스템 사운드는 본 앱에 포함하지 않습니다. 본인 Windows PC에서
`C:\Windows\Media\Windows Hardware Insert.wav` / `Windows Hardware Remove.wav`를
직접 복사해 와서 **Choose File…** 로 지정하세요.

## 프로젝트 구조

```
Sources/USBSound/
├── App.swift            # SwiftUI App entry, MenuBarExtra + Settings Window
├── USBMonitor.swift     # IOKit USB 이벤트 감지
├── Settings.swift       # 사용자 설정 영구화 (UserDefaults + security-scoped bookmark)
├── SoundPlayer.swift    # NSSound 재생
├── LaunchAtLogin.swift  # SMAppService 래퍼
├── MenuContent.swift    # 메뉴바 팝오버 UI
└── SettingsView.swift   # 설정 창 UI
make_app.sh              # .app 번들 빌드
make_dmg.sh              # .dmg 빌드
```

## 라이선스

MIT
