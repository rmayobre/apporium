# 003: Conventions

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

Rules that every part of the code and every other spec follows.

## Repository layout

**Confirmed by the user** (2026-12-31): one repository holds everything, and the server and clients share Dart code.

**Confirmed by the user** (2027-01-01): it is a Dart workspace with these folders.

- `server/`: the Dart server.
- `client/`: the Flutter app for Android and web, with its Kotlin code for installs.
- `packages/shared/`: models and API code that the server and client both use.
- `deploy/`: the container file and the Compose setup with Traefik.
- `specs/`: these specs.

## Words we use

- **Server** or **instance:** one running Apporium server, with its own catalog.
- **Client:** the Android app or the web client.
- **Admin, curator, member:** the roles in spec 004.
- **Listing:** an app's entry in a catalog.
- **Release:** a version published in the app's repository.

## Code and API rules

**Confirmed by the user** (2027-01-01): the server and the client are released together under one version number.

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks):

- Code follows the official Dart and Kotlin style guides, and formatting is checked automatically.
- API paths use lowercase words with hyphens. JSON fields use camelCase.
- Times are in UTC, in ISO 8601 format.
- Every API error has a fixed code for programs and a plain message for people.
- Apporium's own versions follow semantic versioning.

## Open questions

None remaining.
