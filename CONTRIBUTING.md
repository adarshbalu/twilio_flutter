# Contributing to Twilio Flutter

Thank you for your interest in contributing to **twilio_flutter**!

## Branch & Pull Request Policy

- **All contributor Pull Requests must target `master`.**
  - Create your feature or bug-fix branch from the latest `master` branch and open your PR against `master`.
  - Direct PRs to `prod` from contributors are not accepted.
- **Deployments to `prod` are admin-only.**
  - Only repository **admins** may open and merge Pull Requests from `master` (or release branches) into `prod` for releases and deployments.

## Local Setup

1. Ensure Dart SDK `>=3.5.0 <4.0.0` is installed.
2. Fetch dependencies:
   ```bash
   dart pub get --no-example
   ```

## Architecture & Code Conventions

- **Layered structure**:
  - `lib/src/core/` — Public client facades (e.g. `TwilioVideo`, `TwilioMonitor`, `TwilioClient`).
  - `lib/src/<feature>/repositories/` — Abstract repository + `*RepositoryImpl` extending `NetworkRepository` and calling `sendRequest(...)`.
  - `lib/src/shared/utils/request_utils.dart` — Central URL builders and auth header helpers.
  - `lib/src/shared/services/service_locator.dart` — `GetIt` singleton registrations.
- **Error handling**: Wrap repository calls in `guardHttpCall(...)` in core clients so `HttpCallException` surfaces as `TwilioFlutterException`.
- **Logging**: Use `LogHelper(className: '...')` and never log raw credentials, auth headers, or PII.
- **Zero-warning Dartdoc**: Add concise `///` doc comments to all public classes and methods and verify `dart doc` emits no warnings.

## Testing Guidelines

- Add unit tests in `test/` using `package:http/testing.dart` (`MockClient`).
- Reset `GetIt` state in `tearDown(() async => await locator.reset());` or use `TwilioClient(..., httpClient: mockClient).withHttpClient(...)`.
- Avoid duplicating test helpers across files; keep each test file self-contained.

## Pre-PR Verification Checklist

Run all checks locally before pushing:

```bash
dart format lib test
dart analyze --no-plugins lib test
dart test
dart doc --output /tmp/dartdoc
dart pub publish --dry-run
```

## Contribution Workflow

1. Fork the repository and create a branch from `master`:
   ```bash
   git checkout master
   git pull origin master
   git checkout -b feat/your-feature-name
   ```
2. Implement your changes, update `doc/` / `README.md` if adding public APIs, and add tests in `test/`.
3. Run the verification checklist above.
4. Push your branch and open a Pull Request targeting **`master`**.
