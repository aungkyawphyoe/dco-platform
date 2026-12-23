# AutoX owner app (Flutter)

Offline-first digital garage. Agent contract: [AGENTS.md](AGENTS.md).

## Clean-break release

The first launch of the version 36 storage build clears earlier personal and organization databases, pending writes, cached files, credentials, licenses and scheduled notifications before session restore. Unsynced data is permanently lost. The reset marker survives logout. Later launches retain new records. See the [cutover guide](../docs/database-baseline.md).

## Run

```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
flutter test
```

Auth talks to `API_BASE_URL` (default `http://localhost:8080/v1`). Until the API exists, debug builds use **mock auth** (`DCO_MOCK_AUTH` defaults to true, forced off in release).

### Quick start (local dev — mock auth)

```bash
flutter run
```

### Pointing at prod

Config files live in `config/`. Pass them with one flag — no need to repeat defines every build:

```bash
flutter run --dart-define-from-file=config/prod.json
flutter build apk --dart-define-from-file=config/prod.json
```

The file sets both `API_BASE_URL` and `DCO_MOCK_AUTH=false` so release builds always hit prod.

Any valid email + 8-character password signs in when mock auth is on.

### Android edge-to-edge release check

Android 15 and later enforce edge-to-edge. The activity enables it on Android
8 through 14 with `WindowCompat.enableEdgeToEdge`. Android 7 retains its system
navigation background for contrast. The shared `DcoSystemUi` paints the
system-bar background and consumes bottom/side
safe insets once; app bars and full-screen layouts retain responsibility for
the top inset. Overlay styles request icon brightness only. Android 15+ splash
themes use the `always` display-cutout mode.

Before uploading the next bundle, check Android 14, 15 and 16 with gesture and
three-button navigation, light/dark themes, portrait/landscape, and an open
keyboard. Exercise login, the floating tab bar, a long form's save button,
bottom sheets, and browser sign-in. Check Burmese and English.

Use a version code higher than the latest Play upload. The previous local
release bundle used version code 8:

```sh
flutter build appbundle --release --dart-define-from-file=config/prod.json --dart-define=DCO_TRIP_GPS=true --build-name=1.0.1 --build-number=9
```

### iOS

```sh
FIREBASE_ANALYTICS_WITHOUT_ADID=true flutter build ipa --release \
  --dart-define-from-file=config/prod.json \
  --dart-define=DCO_MOCK_AUTH=false \
  --dart-define=DCO_TRIP_GPS=true \
  --build-name=1.0.0 \
  --build-number=12

open build/ios/archive/Runner.xcarchive
```

If Play reports deprecated window APIs after processing the bundle, compare
its method list with `build/app/outputs/mapping/release/mapping.txt` for that
build. Flutter and AndroidX retain compatibility calls for older Android
versions. See [Flutter's migration guide](https://docs.flutter.dev/release/breaking-changes/default-systemuimode-edge-to-edge).
