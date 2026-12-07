# Release Signing & Publishing Setup (Rubric Item 18 - 4 pts)

## 1. Generate a Release Keystore
Run in PowerShell (inside `mobile/android`):
```powershell
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias contacts_release_key
```

## 2. Create `mobile/android/key.properties`
Copy `key.properties.example` to `key.properties` and set your passwords:
```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=contacts_release_key
storeFile=upload-keystore.jks
```
(Do NOT commit real passwords or `upload-keystore.jks` to public git repositories.)

## 3. Build Signed Release APK and AAB
In `mobile`:
```powershell
flutter build apk --release
flutter build appbundle --release
```
Outputs are generated in:
- `mobile/build/app/outputs/flutter-apk/app-release.apk`
- `mobile/build/app/outputs/bundle/release/app-release.aab`
