# 볼트업 앱 (LG VoltUp WebView)

LG 볼트업 서비스의 웹 프론트엔드를 **모바일 WebView**로 감싸서 제공하는 Flutter 앱입니다.  
Android / iOS 에서 동일한 UX를 제공하며, 로그인 상태(쿠키/세션)를 유지합니다.

## 주요 기능

- **전체 화면 WebView**
  - `https://voltup-user.vercel.app` 를 전체 화면 WebView 로 렌더링
  - JavaScript 활성화
- **뒤로가기 처리**
  - Android 물리 뒤로가기 버튼 시 WebView 내 뒤로가기 우선
  - 더 이상 뒤로 갈 페이지가 없으면 앱 종료
- **로딩 상태 표시**
  - 페이지 로딩 중 `CircularProgressIndicator` 로 네이티브 스피너 표시
- **네트워크 / 로딩 에러 처리**
  - 인터넷 끊김 또는 로딩 실패 시 커스텀 에러 화면 노출
  - 에러 화면에서 **재시도** 버튼 제공
- **로그인 상태 유지**
  - 플랫폼 기본 WebView 설정을 사용해 쿠키·세션 유지
  - 사용자가 한 번 로그인하면, 이후 앱 재실행 시에도 세션 유지(백엔드 정책에 따름)
- **앱 아이콘 & 스플래시 스크린**
  - `flutter_launcher_icons` 로 아이콘 자동 생성
  - `flutter_native_splash` 로 네이티브 스플래시 화면 적용

## 빌드

간단한 APK 빌드 방법만 정리합니다. (자세한 내용은 `BUILD_APK.md` 참고)

```bash
flutter build apk
```

- 결과물: `build/app/outputs/flutter-apk/app-release.apk`
- Windows 한글 경로 환경에서는 빌드 도중 Flutter/Gradle 이 경로 인코딩 문제를 일으킬 수 있습니다.  
  이 경우 프로젝트를 영문 경로(예: `D:\projects\voltup_app`)에 복사한 뒤 그 위치에서 빌드하는 것을 권장합니다.
