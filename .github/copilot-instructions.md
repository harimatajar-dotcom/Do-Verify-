## Quick orientation for AI coding agents

This file explains the architecture, key workflows, and local conventions so an AI agent can be productive immediately.

- **Project type**: Flutter mobile app. Entry points: [lib/main.dart](lib/main.dart#L1-L200) and app wiring in [lib/app.dart](lib/app.dart#L1-L300).
- **High-level architecture**: follows a clean-ish layered structure:
  - `lib/core/` — shared utilities (themes, network client). See `core/network/api_client.dart` referenced from [lib/app.dart](lib/app.dart#L1-L300).
  - `lib/data/` — data sources and repository implementations (e.g., `TemplateLocalDataSource`, `TemplateRemoteDataSource`, `TemplateRepositoryImpl`).
  - `lib/domain/` — entities and use-cases (e.g., `GetTemplatesPaginatedUseCase`).
  - `lib/presentation/` — UI, `ChangeNotifier` providers, and screens. Providers are named `*Provider` and live under `presentation/providers`.

- **Dependency & DI pattern**: no external DI framework. Instances are composed inline inside `MultiProvider` in [lib/app.dart](lib/app.dart#L1-L300). When adding providers, follow the existing pattern: create data sources → repository → use-cases → provider.

- **State management**: `provider` package with `ChangeNotifier`. Use `Selector` where appropriate to avoid unnecessary rebuilds (see `_AuthWrapper` in [lib/app.dart](lib/app.dart#L1-L300)).

- **Routing**: App uses `onGenerateRoute` in `CheckFlowApp` with named routes like `/`, `/login`, `/templates`, and parameterized routes (e.g., `/checklist` expects a `ChecklistEntity`). Keep route names and argument types consistent with `_generateRoute` in [lib/app.dart](lib/app.dart#L1-L300).

- **Network & storage**: `ApiClient` centralizes HTTP usage; auth state and tokens use `flutter_secure_storage` and `shared_preferences` (see `pubspec.yaml`). When touching auth flows, check `presentation/providers/auth_provider.dart` for `init()` usage — `AuthProvider.init()` is called on creation in `MultiProvider`.

- **Build & test commands** (execute in repo root):
  - Install deps: `flutter pub get`
  - Run app: `flutter run -d <device>`
  - Run iOS: open `ios/Runner.xcworkspace` in Xcode for signing and simulator runs.
  - Run tests: `flutter test` (there is a `test/widget_test.dart`).

- **Project-specific patterns & examples**:
  - Providers are often initialized with sample-data loaders: e.g., `notificationProvider.loadSampleData()` and `sharedProvider.loadSampleData()` — preserve these calls when refactoring providers in [lib/app.dart](lib/app.dart#L1-L300).
  - Template provider composition (local + remote data source, `useRemote` flag) is a canonical example; reuse this approach for other repositories.
  - Orientation & app-level error handling: `main()` uses `runZonedGuarded` and forces portrait orientation — avoid changing these unless intentional (see [lib/main.dart](lib/main.dart#L1-L200)).

- **Files to reference when making changes**:
  - App wiring and routes: [lib/app.dart](lib/app.dart#L1-L300)
  - App entry: [lib/main.dart](lib/main.dart#L1-L200)
  - Pubspec/deps & launcher icons config: [pubspec.yaml](pubspec.yaml#L1-L200)
  - Core utilities: `lib/core/` (themes, network client)
  - Data layer examples: `lib/data/datasources/` and `lib/data/repositories/`

- **When editing providers or repositories**:
  - Keep creation order: data source(s) → repository → use cases → provider.
  - If a provider previously called `init()` or `loadSampleData()` at creation, keep that behavior or move initialization to the provider itself (do not silently drop initialization).

- **Style & quick tips**:
  - Use `ChangeNotifier` and `ChangeNotifierProvider` consistently; provider classes end with `Provider` and use `notifyListeners()`.
  - Prefer `Selector` in widgets that only care about a small piece of provider state (see `_AuthWrapper`).
  - Keep route argument types explicit; cast `settings.arguments` to the expected entity type in `_generateRoute`.

If anything here is unclear or you'd like more detail (examples of `ApiClient`, a list of provider files, or an abbreviated onboarding checklist), tell me which area to expand and I'll iterate.
