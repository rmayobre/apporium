# 007: Client and server protocol

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How clients talk to servers: finding apps, checking for updates and hearing about new releases.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 002 and 004):

- The Android client checks each server on a schedule in the background.
- While a client is open, it keeps a live connection to its servers.
- There is no push service in the first release.
- Browsing and installing public apps needs no account.

## How often the Android client checks

**Confirmed by the user** (2026-12-31): every 6 hours, and the user can change it. The user can also check by hand at any time.

Consequence: Android decides the exact moment, so a check can run late.

## Notifications

**Confirmed by the user** (2026-12-31): the client notifies only when the user is needed. One combined notification lists the apps that need the user, meaning updates to install by hand or updates that ask for new permissions. Updates that installed by themselves are listed in the app without a notification. A warning about an unsafe app always gets its own notification.

## The API

**Confirmed by the user** (2026-12-31): a REST API with JSON. An OpenAPI file describes it, and the Dart models are kept in step with that file.

**Confirmed by the user** (2027-01-01):

- The version is in the address, such as `/api/v1`. A client and server that don't share a version tell the user which one to update.
- The live connection uses server-sent events: the server sends a short "this app changed" message, and the client fetches the details from the API.

## Open questions

None remaining.
