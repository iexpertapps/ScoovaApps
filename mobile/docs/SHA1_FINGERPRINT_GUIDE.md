# SHA-1 Signing Certificate Fingerprint Guide

This guide explains how to obtain the SHA-1 fingerprint for your Android signing certificate, which is required for:
- Firebase Console (Google Sign-In, FCM)
- Google Cloud Console (OAuth 2.0 credentials)
- Google Play Console

---

## Method 1: Debug Keystore (Development)

For development and testing, use the default debug keystore.

### Get SHA-1 from Debug Keystore

**On macOS/Linux:**
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

**On Windows:**
```bash
keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```

**Using Gradle (Alternative):**
```bash
cd mobile/android
./gradlew signingReport
```

Look for the SHA-1 fingerprint in the output under `Variant: debug`.

---

## Method 2: Release Keystore (Production)

For production builds, use your release keystore.

### Get SHA-1 from Release Keystore

```bash
keytool -list -v -keystore /path/to/your/keystore.jks -alias your-key-alias
```

**Example (based on deployment guide):**
```bash
keytool -list -v -keystore keystore/scoova-release.jks -alias scoova
```

You'll be prompted for the keystore password. After entering it, look for the SHA-1 fingerprint in the output.

---

## Method 3: From an APK/AAB File

If you have an already signed APK or AAB:

```bash
keytool -printcert -jarfile /path/to/your/app.apk
```

Or for AAB files:
```bash
# Extract the certificate from the AAB
unzip -p your-app.aab META-INF/*.RSA | keytool -printcert
```

---

## Output Format

The command will output something like:

```
Certificate fingerprints:
     SHA1: AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD
     SHA256: 11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00
```

Copy the **SHA-1** value (the one starting with `SHA1:`).

---

## Where to Add SHA-1 Fingerprint

### 1. Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Go to **Project Settings** (gear icon)
4. Scroll to **Your apps** section
5. Select your Android app
6. Click **Add fingerprint**
7. Paste the SHA-1 fingerprint
8. Click **Save**

**Note:** You may need to add both:
- Debug SHA-1 (for development)
- Release SHA-1 (for production)

### 2. Google Cloud Console (OAuth 2.0)

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your project
3. Navigate to **APIs & Services** > **Credentials**
4. Click on your OAuth 2.0 Client ID (Android)
5. Click **Edit**
6. Add the SHA-1 fingerprint in the **SHA-1 certificate fingerprint** field
7. Click **Save**

### 3. Google Play Console

The SHA-1 fingerprint is automatically registered when you upload your first AAB/APK to Google Play Console. You can view it in:
- **Release** > **Setup** > **App signing**

---

## Quick Reference Commands

### Debug Keystore SHA-1
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1
```

### Release Keystore SHA-1
```bash
keytool -list -v -keystore keystore/scoova-release.jks -alias scoova | grep SHA1
```

### Using Gradle (Flutter)
```bash
cd mobile/android
./gradlew signingReport | grep SHA1
```

---

## Troubleshooting

### "Keystore file does not exist"
- **Debug keystore**: It's created automatically on first build. If missing, run `flutter build apk --debug` first.
- **Release keystore**: Create it using the command in `DEPLOYMENT_GUIDE.md`:
  ```bash
  keytool -genkey -v -keystore keystore/scoova-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias scoova
  ```

### "Alias does not exist"
- Verify the alias name matches what's in your `key.properties` file
- List all aliases: `keytool -list -keystore /path/to/keystore.jks`

### "Incorrect password"
- Debug keystore default password: `android`
- Release keystore: Use the password you set when creating it

---

## Important Notes

1. **Multiple Fingerprints**: You can add multiple SHA-1 fingerprints to Firebase (e.g., one for debug, one for release)
2. **SHA-256**: Some services also require SHA-256. Use the same command and look for the SHA-256 line
3. **Security**: Never share your keystore file or passwords. Only share the SHA-1 fingerprint when needed
4. **Updates**: If you regenerate your keystore, you'll need to update the SHA-1 fingerprint in all services

---

**End of SHA-1 Fingerprint Guide**

