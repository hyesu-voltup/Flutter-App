# 앱 아이콘 & 스플래시 소스 이미지

이 폴더에는 **앱 아이콘**과 **스플래시 스크린** 생성용 소스 이미지를 둡니다.

## ① 앱 아이콘 (필수)

- **파일명:** `icon.png`
- **권장 크기:** 1024 x 1024 px
- **설정 위치:** `pubspec.yaml` → `flutter_launcher_icons` → `image_path: "assets/icon.png"`

이미지를 준비한 뒤 프로젝트 루트에서 다음 명령을 실행하면  
Android/iOS 모든 해상도 아이콘이 자동 생성됩니다.

```bash
dart run flutter_launcher_icons
```

## ② 스플래시 스크린 이미지 (선택)

- **파일명:** `splash.png` (원하는 이름 사용 가능)
- **용도:** 앱 실행 시 잠깐 보이는 스플래시 화면 중앙 로고/이미지
- **설정:** `pubspec.yaml` → `flutter_native_splash` → `image: "assets/splash.png"` 주석 해제

배경만 쓰려면 이미지 없이 `color`만 두면 됩니다.  
이미지를 추가·변경한 뒤에는 아래 명령을 다시 실행하세요.

```bash
dart run flutter_native_splash:create
```
