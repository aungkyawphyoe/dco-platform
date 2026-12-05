# Mobile app

## Run and verify

- From `mobile/`, run `flutter pub get` and `flutter run`. Debug builds use mock auth by default. For real auth, pass `--dart-define=DCO_MOCK_AUTH=false` and set `API_BASE_URL` to an API URL the device can reach.
- Run `flutter analyze` and `flutter test`. Pass a path to `flutter test` to run a focused suite. For an Android development build, run `flutter build apk --debug`. Follow the [mobile README](README.md) for release checks.
- Run `dart run build_runner build --delete-conflicting-outputs` after editing Drift schemas or codegen annotations. Edit the English and Burmese files in `lib/l10n/` and run `flutter gen-l10n` when changing strings.

## Navigate and preserve boundaries

- Find feature UI and repositories in `lib/features/`. Keep Dio and Drift access in the data layer. Put shared routing, providers, database, and sync code in `lib/core/`.
- Follow [production scope](../product/production-scope.md), the relevant [feature requirements](../product/frd/), and [OpenAPI](../architecture/openapi.yaml). Use the [app shell guide](../docs/app-shell.md) for routes.
- Share core screens and forms between Personal and Driver mode. Read core records from account-scoped Drift, with organization scope for Driver data. Write synced changes to the matching outbox and keep Notes local. Follow the [sync contract](../product/frd/sync.md) and [Driver realignment](../product/frd/mobile-personal-driver-realignment-plan.md) when changing this flow.
- Keep organization management in the Fleet Portal. Report Issue and Inspections are supplemental Driver workflows.
- Use the shared `DcoCard` and [design tokens](../docs/design-system.md). Generate tokens from the [theme sources](../docs/theme/README.md). Check both themes, both languages, and narrow layouts for UI changes.
- Use the shared Material 3 field theme for outlined inputs. Use `DcoTextField` for controller-based entry and Flutter form widgets for validation and selections. Set the label on the field and inherit the outline, padding, and state colors from `buildDcoTheme`.
- Use the shared Material 3 button, chip, dialog, and picker themes in `buildDcoTheme`. Use `DcoButton` for loading actions and `DcoFilterChip` for list filters. Keep the shared app shell’s custom floating navigation bar as specified in the [app shell guide](../docs/app-shell.md).

- The Trip Log keeps active trips in scoped Drift. Use one full-screen Add trip form for a new or completed trip. End Trip and Save completed trip enqueue a single completed record through the existing outbox. Display pending and review outcomes before reporting a trip as synced.

- Use the organization outbox for offline route events. Store GPS separately from the trip outbox and start location only with explicit consent. A GPS-enabled build uses `--dart-define=DCO_TRIP_GPS=true`.
