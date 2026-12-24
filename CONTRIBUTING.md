# Contributing to Twilio Flutter

Thank you for your interest in contributing to **twilio_flutter**!

## Branch & Pull Request Policy

- **All contributor Pull Requests must target `master`.**
  - Create your feature or bug-fix branch from the latest `master` branch and open your PR against `master`.
  - Direct PRs to `prod` from contributors are not accepted.
- **Deployments to `prod` are admin-only.**
  - Only repository **admins** may open and merge Pull Requests from `master` into `prod` for releases and deployments.

## Contribution Workflow

1. Fork the repository and create a branch from `master`:
   ```bash
   git checkout master
   git pull origin master
   git checkout -b feat/your-feature-name
   ```
2. Make your changes and add or update unit tests in `test/` using `MockClient` where applicable.
3. Verify formatting, static analysis, and tests before opening a PR:
   ```bash
   dart format lib test
   dart analyze lib test
   dart test
   ```
4. Update `README.md` / Dartdoc comments if you add or change public APIs.
5. Push your branch and open a Pull Request targeting **`master`**.
