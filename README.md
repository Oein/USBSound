# macos-usb-sound

USB 연결/해제 시 알림음을 재생하는 macOS용 Swift 프로그램.

## 빌드 및 실행

```sh
swift build -c release
.build/release/USBSound
```

## 동작
- USB 장치 연결 시: `Glass.aiff` 재생
- USB 장치 해제 시: `Bottle.aiff` 재생
- 시작 시 이미 연결된 장치는 무시 (초기 enumeration 무음 처리)

## 백그라운드 실행 (launchd)
`~/Library/LaunchAgents/com.local.usbsound.plist` 작성 후 `launchctl load` 하면 로그인 시 자동 실행됩니다.
