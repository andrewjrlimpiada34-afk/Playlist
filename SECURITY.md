# Security Policy

## Local-First Privacy & Security Posture

**Playlist** is designed as an offline-first, zero-backend application:

- **No accounts or telemetry:** The application does not collect analytics, user profiles, listening history, or device identifiers over the network.
- **App-private media storage:** Imported audio files, cover artwork, custom backgrounds, collections, preferences, and listening history are stored locally within the application's private documents directory using relative paths.
- **Least-privilege file access:** Files are imported explicitly through the system document picker (`file_picker`) without requesting broad external-storage permissions.
- **No bundled secrets:** No API keys, OAuth client secrets, or server signing keys exist in this repository.

---

## Repository Security Hygiene

To keep public source pushes safe, the following artifacts are strictly excluded in [`.gitignore`](.gitignore) and must **never** be committed:

- Environment files (`.env`, `.env.*`)
- Android signing material (`*.jks`, `*.keystore`, `key.properties`)
- Machine-local SDK configuration (`android/local.properties`)
- Certificates and private keys (`*.pem`, `*.key`, `*.p12`, `*.mobileprovision`)
- Firebase/service configs (`google-services.json`, `GoogleService-Info.plist`)
- Compiled distribution binaries (`*.apk`, `*.aab`, `*.ipa`)

### Release Signing Notice

`android/app/build.gradle.kts` currently references the default debug signing configuration for development convenience. Before distributing production builds to external users or publishing to an app store:

1. Generate an independent upload keystore stored securely outside this repository.
2. Provide signing credentials via an untracked local `android/key.properties` file or CI secret injection.
3. Replace the default `applicationId` (`com.playlistapp.playlist_app`) with your own unique reverse-domain package identifier.

### Future Music-Provider Integrations

If Spotify or Apple Music support is implemented in the future:

- **Never** embed Spotify client secrets or Apple Music private signing keys inside the Flutter client.
- Use Authorization Code with PKCE for public mobile OAuth flows, and issue scoped, short-lived developer tokens from a dedicated backend service where required.
- See [`docs/PROVIDERS.md`](docs/PROVIDERS.md) for full integration boundaries.

---

## Reporting a Vulnerability

If you discover a security issue in this repository (such as accidental credential exposure, unsafe file-path handling, or privilege/intent vulnerabilities on Android or iOS):

1. **Do not** disclose sensitive exploit details or leaked credentials in public issues.
2. Open a private security advisory on GitHub (**Security → Advisories → Report a vulnerability**) or contact the repository maintainer directly.
3. Include affected file paths, reproduction steps, and expected impact so the issue can be remediated promptly.
