# 011: Testing

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How we know Apporium works, what runs where, and what is safe to run on a developer's machine.

## Kinds of tests

**Confirmed by the user** (2027-01-01):

- **Unit tests:** rules such as release checks, file selection, permissions compared between versions, and roles.
- **Server tests:** the real server with a temporary database and a fake git provider that replays saved responses. Tests never call GitHub, GitLab, Gitea or Forgejo.
- **API tests:** responses are checked against the OpenAPI file.
- **Client tests:** Flutter widget tests for each main screen.
- **Android install tests:** on an emulator, install a small sample app, update it silently, refuse a wrong checksum, refuse a different signing key, and show new permissions. They run on Android 8, Android 12 and the newest version, because Apporium supports Android 8 and newer (spec 008).
- **Setup test:** the Compose setup starts, the setup page creates an admin, and a backup can be restored.

## When they run

**Confirmed by the user** (2027-01-01):

- Every change: formatting, analysis, unit, server, API and client tests.
- Every night and before each release: Android install tests and the setup test.

## How they run

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks):

- `dart test` runs the server and shared tests. `flutter test` runs the client tests. One script runs everything that runs on every change.
- Each test has a 60-second limit, and Android install tests have 10 minutes, so a stuck test fails.
- Tests use a fixed clock and fixed IDs, so results don't change from run to run.

## Safety on a developer's machine

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks):

- Tests write only to temporary folders, and need no real tokens.
- Android install tests run only on an emulator, and refuse to run on a physical phone.

## Open questions

None remaining.
