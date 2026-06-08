# Killapps 🚀

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14.6%2B-blue?logo=apple" alt="macOS 14.6+">
  <img src="https://img.shields.io/badge/Swift-5.0-orange?logo=swift" alt="Swift 5.0">
  <img src="https://img.shields.io/badge/Architecture-Universal-blue" alt="Universal Binary">
</p>

**Killapps**는 macOS 환경에서 실행 중인 애플리케이션의 실시간 메모리 점유율을 모니터링하고, 한 번에 여러 앱을 선택하여 간편하게 종료할 수 있는 가벼운 **메뉴 막대(Menu Bar) 유틸리티 앱**입니다.

## ✨ 주요 기능 (Key Features)

* **실시간 메모리 추적**: `ps` 시스템 커맨드를 활용하여 실행 중인 앱들의 실제 메모리(RAM) 사용량을 실시간(5초 단위)으로 갱신하여 보여줍니다.
* **스마트 정렬**: 메모리를 가장 많이 소모하는 앱부터 내림차순으로 자동 정렬되어, 시스템 리소스를 낭비하는 앱을 빠르게 찾을 수 있습니다.
* **아이폰 스타일 다중 드래그 선택**: 마우스 클릭 후 위아래로 슥 드래그하기만 하면, 지나가는 영역의 앱들이 한 번에 선택되거나 해제됩니다. (iOS의 직관적인 다중 선택 제스처를 그대로 구현했습니다.)
* **유니버설 바이너리**: 인텔 맥(Intel)과 애플 실리콘(M1, M2 등) 양쪽에서 모두 네이티브 성능으로 완벽하게 동작합니다.
* **접근성 높은 UI**: 일반 창이 아닌 메뉴 막대 상단에 상주하며, 클릭 한 번으로 빠르게 팝오버를 열어 관리할 수 있습니다.

## 🛠 기술 스택 (Tech Stack)

* **Platform**: macOS 14.6 (Sonoma) 이상
* **Language**: Swift
* **UI Framework**: SwiftUI (일부 AppKit 활용: `NSVisualEffectView`, `NSStatusItem`)
* **Architecture**: MVVM 패턴 (Model-View-ViewModel)

## 📥 설치 및 실행 방법 (Installation)

### 1. 직접 빌드 (Xcode)
1. 이 저장소를 클론(Clone)하거나 다운로드합니다.
2. `Killapps.xcodeproj` 파일을 Xcode로 엽니다.
3. 스킴(Scheme)을 `Killapps`로 선택하고, 단축키 `Cmd + R`을 눌러 빌드 및 실행합니다.

### 2. DMG 패키지 설치
1. 릴리즈 또는 배포된 `Killapps.dmg` 파일을 다운로드하여 실행합니다.
2. `Killapps` 앱 아이콘을 우측의 `Applications` 폴더로 드래그 앤 드롭합니다.
3. 응용 프로그램 폴더에서 `Killapps`를 실행합니다.
4. https://github.com/nowkiscode/Killapps/releases <-여기서 다운로드

## 💻 사용법 (Usage)

1. 화면 우측 상단의 **메뉴 막대(Menu Bar)**에 있는 `Killapps` 아이콘(X 모양 상자)을 클릭합니다.
2. 현재 실행 중인 앱 목록과 함께 각 앱의 메모리 사용량이 나타납니다.
3. 종료하고 싶은 앱의 체크박스를 하나씩 클릭하거나, **마우스로 드래그**하여 여러 개를 동시에 선택합니다.
4. 하단의 **선택한 앱 종료** 버튼을 클릭하여 백그라운드 앱들을 깔끔하게 정리합니다!
5. 앱 자체를 완전히 끄고 싶다면 상단의 전원 아이콘(종료 버튼)을 클릭하거나, 메뉴 막대 아이콘을 우클릭하여 `Quit app`을 선택하세요.

## ⚠️ 주의 사항
본 애플리케이션은 시스템 내부의 프로세스 메모리 조회를 위해 유닉스 커맨드인 `/bin/ps`를 백그라운드에서 실행합니다. 정상적인 조회를 위해 App Sandbox가 비활성화되어 설계되었습니다.
