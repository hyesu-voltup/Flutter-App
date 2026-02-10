# VoltUp WebView 앱 작업 요약

## 1. 메인 WebView 화면 구현

- **질문(정제)**  
  - “LG 볼트업 웹뷰 앱에서 `https://voltup-user.vercel.app` 를 전체 화면 WebView 로 띄우고,  
    Android 뒤로가기, 로딩 인디케이터, 네트워크/로딩 에러 처리, 세션 유지까지 포함해 `main.dart` 를 구현해 달라.”
- **의도**  
  - 주어진 웹 프론트엔드를 그대로 감싸는 모바일 WebView 쉘 앱을 만들고,  
    실제 서비스 수준에 가까운 기본 UX(뒤로가기, 로딩, 에러, 세션 유지)를 갖추려는 것.
- **결론(적용 내용)**  
  - `lib/main.dart` 에 `VoltUpWebViewPage` 를 구현하여 `https://voltup-user.vercel.app` 를 전체 화면 WebView 로 렌더링.  
  - `PopScope` 를 사용해 Android 물리 뒤로가기 시, WebView 에 히스토리가 있으면 `goBack()`, 없으면 `SystemNavigator.pop()` 으로 앱 종료.  
  - `onPageStarted` / `onPageFinished` 로 로딩 상태를 관리하고, 로딩 중에는 중앙에 `CircularProgressIndicator` 를 오버레이로 표시.  
  - `connectivity_plus` 와 `onWebResourceError` 를 사용해 네트워크 끊김 및 로딩 실패 시 커스텀 에러 화면 + “재시도” 버튼을 노출.  
  - `webview_flutter` 의 기본 WebView 동작을 그대로 사용하여 쿠키·세션이 유지되도록 설계하고, 코드에 주석으로 이를 명시.

## 2. 앱 아이콘 및 스플래시 스크린 설정

- **질문(정제)**  
  - “`flutter_launcher_icons` 와 `flutter_native_splash` 를 이용해서  
    `assets/icon.png` 기준으로 앱 아이콘을 만들고, 스플래시 스크린도 간단히 설정하고 싶다. 어떻게 설정해야 하는가?”
- **의도**  
  - 디자인된 아이콘과 스플래시를 한 번 설정해 두고, 플랫폼별 리소스를 자동 생성해 실제 서비스 앱처럼 보이게 만들고자 함.
- **결론(적용 내용)**  
  - `pubspec.yaml` 에 `flutter_launcher_icons` 와 `flutter_native_splash` 를 `dev_dependencies` 로 추가.  
  - `flutter_launcher_icons` 블록에서 `image_path: "assets/icon.png"`, `android: true`, `ios: true` 로 설정하고 `min_sdk_android: 21` 지정.  
  - `flutter_native_splash` 블록에서 배경색 `color: "#FFFFFF"` 를 기본으로 설정하고,  
    필요 시 `image: "assets/splash.png"` 를 주석 해제해 중앙 로고 이미지를 사용할 수 있도록 구성.  
  - `assets/README.md` 를 추가해 `assets/icon.png`(1024x1024 권장)·`assets/splash.png` 준비 방법과  
    `dart run flutter_launcher_icons`, `dart run flutter_native_splash:create` 실행 절차를 문서화.

## 3. Chrome(Web) 실행 오류 및 웹 환경 처리

- **질문(정제)**  
  - “Chrome 으로 실행하니 디버거 타임아웃/에러가 발생하는데, 이를 어떻게 처리해야 하는가?  
    그리고 WebView 앱 요구사항(뒤로가기, 로딩, 에러, 아이콘, 스플래시 등)이 모두 잘 구현되었는지 확인해 달라.”
- **의도**  
  - 이 앱이 실질적으로 Android/iOS WebView 전용임을 명확히 하고,  
    웹(Chrome)에서 실행될 때는 오류 대신 친절한 안내만 띄우도록 하려는 것.  
  - 동시에 과제 요구사항(필수/가산 항목)이 빠짐없이 구현되었는지 검증하고자 함.
- **결론(적용 내용)**  
  - `kIsWeb` 체크를 도입해, 웹(Chrome 등)에서는 WebView 를 생성하지 않고 `_WebUnsupportedPage` 만 표시.  
  - `_WebUnsupportedPage` 에서 “이 앱은 Android 또는 iOS 에서 실행해 달라”는 안내를 제공해,  
    Chrome 디버거 타임아웃 및 WebView 미지원 문제를 회피.  
  - Android `AndroidManifest.xml` 의 `android:label` 을 “볼트업” 으로,  
    iOS `Info.plist` 의 `CFBundleDisplayName` 을 “볼트업” 으로 수정해 서비스명에 맞게 앱 이름을 정리.  
  - 요구사항 체크 결과:  
    - 필수: WebView 렌더링, iOS/Android 동작, 뒤로가기 처리, 로그인 상태 유지 **모두 충족**.  
    - 가산: 앱 아이콘·이름 변경, 네트워크 에러 처리(커스텀 에러+재시도), 로딩 인디케이터, 스플래시 스크린 **모두 구현**.

## 4. APK 빌드 및 한글 경로 이슈

- **질문(정제)**  
  - “Flutter 프로젝트를 APK 로 빌드하고 싶은데, 현재 경로에 한글이 포함되어 있어 빌드 에러가 난다.  
    한글 루트에서도 빌드가 가능하게 할 수 있는지, 그리고 전반적인 APK/AAB 빌드 방법을 알려 달라.”
- **의도**  
  - 개발 환경을 크게 바꾸지 않고(한글 경로 유지), 가능한 한 설정으로 문제를 우회해  
    APK 빌드를 완료하고, 배포까지의 전체 플로우를 이해하려는 것.
- **결론(적용 내용)**  
  - `android/gradle.properties` 에 `android.overridePathCheck=true` 를 추가해  
    Gradle 의 “비-ASCII 경로 경고/차단”을 우회.  
  - Gradle 락 파일(`android/.gradle/noVersion/buildLogic.lock`) 관련 에러 발생 시,  
    기존 빌드 프로세스를 모두 종료하고 락 파일 삭제 → `flutter clean` → `flutter pub get` → `flutter build apk` 순으로 문제 해결 절차를 정리.  
  - Flutter/Dart AOT 컴파일러와 shader compiler(impellerc)가 **여전히 한글 경로에서 불안정**하다는 점을 확인했고,  
    최종적으로 현재 프로젝트를 영어 디렉토리로 변경해 flutter build apk 수행.

