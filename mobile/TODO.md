# Fix TimeoutException Plan

## Steps
- [x] 1. Add `INTERNET` permission and `usesCleartextTraffic` to `AndroidManifest.xml`
- [x] 2. Move `google_fonts` from `dev_dependencies` to `dependencies` in `pubspec.yaml`
- [x] 3. Update `api_service.dart`: reduce timeout, catch `TimeoutException`, add `dart:async` import
- [x] 4. Run `flutter pub get`
- [ ] 5. Rebuild and test the app

