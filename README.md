# 단식노트

한국어 공복 기록 앱입니다.

## 문서

- 개인정보처리방침: [privacy-policy.md](privacy-policy.md)
- 공개 저장소: https://github.com/khsunnn-git/dansiknote

## 배포 준비

### Android

1. `android/gradle.properties`에서 `APP_ID`, `APP_NAMESPACE`를 실제 Play Console 패키지명으로 바꿉니다.
2. `android/key.properties.example`을 복사해 `android/key.properties`를 만들고 업로드 키 정보를 채웁니다.
3. 업로드 키 파일(`.jks` 또는 `.keystore`)을 `android/` 아래에 둡니다.
4. `flutter build appbundle --release`로 업로드용 `AAB`를 생성합니다.

### iPhone

1. `ios/Flutter/AppConfig.xcconfig`에서 `APP_BUNDLE_IDENTIFIER`, `APPLE_DEVELOPMENT_TEAM`을 확인합니다.
2. Xcode에서 `Runner` 타깃의 Signing 상태가 자동 서명으로 연결되는지 확인합니다.
3. 검증용 빌드는 `flutter build ios --release --no-codesign`으로 확인합니다.
4. 실제 App Store 업로드용 아카이브는 Xcode `Product > Archive` 또는 서명이 연결된 상태에서 `flutter build ipa --release`로 진행합니다.

## 현재 기본값

- Android Application ID: `com.pland.dansiknote`
- iOS Bundle ID: `com.pland.dansiknote`
- 앱 이름: `단식노트`
