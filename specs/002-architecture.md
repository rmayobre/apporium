# 002: Architecture and technology

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

The parts of Apporium, how they connect, and what they are built with.

## Parts

**Confirmed by the user** (2026-12-31):

- A server, self-hosted or the public instance. It holds the catalog and monitors repositories for releases.
- An Android client and a web client in the first release.
- One client can connect to several servers at once.

Consequences to design for:

- The same app can appear on two servers, so the client remembers which server each app was installed from.
- A web client loaded from one server must be allowed to call the others (cross-origin access).

## Technology

**Confirmed by the user** (2026-12-31): Flutter for both clients, and a Dart server.

Why:

- The user mainly writes Dart and Kotlin.
- One language covers the server and both clients.
- Dart compiles to a self-contained executable, so the server needs no separate runtime. This suits the first priority, easy self-hosting.
- Flutter's web support suits [app-like sites and PWAs](https://docs.flutter.dev/platform-integration/web/faq). It is a poor fit for pages that must rank in search engines.
- Android installs and background updates still need some Kotlin.

Considered and not chosen: Kotlin throughout. It has direct access to Android's install features, but Compose Multiplatform for web is [still Beta](https://kotlinlang.org/docs/multiplatform/supported-platforms.html), and the server would normally run on a JVM.

## Main packages

**Confirmed by the user** (2027-01-01): the clients manage state with what Flutter itself provides, and no state management package.

What that means: `ChangeNotifier` and `ValueNotifier` hold state, `ListenableBuilder` and `ValueListenableBuilder` rebuild widgets, and `InheritedNotifier` shares state down the tree. Loading and caching data from several servers is our own code, kept in one place outside the widgets.

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks). All were published on pub.dev in the last three months when checked on 2027-01-01:

- Server: `shelf` with `shelf_router` for the API, and `drift` with `sqlite3` for the database.
- Clients: `go_router` for navigation, and `workmanager` for background checks on Android.
- Installs: our own Kotlin code around Android's PackageInstaller, not a package.

## Server packaging

**Confirmed by the user** (2026-12-31): one container holds the server, the web client and a SQLite database. A self-hoster runs one thing and backs up one data folder. The trade-off is that a server runs on a single machine, including the public instance.

## How clients hear about updates

**Confirmed by the user** (2026-12-31):

- The Android client checks each server on a schedule in the background.
- While a client is open, it keeps a live connection, so new releases appear right away.
- There is no push service in the first release. Google's push service would tie every self-hosted server to a Google project.

Consequence: with the app closed, a release is noticed at the next scheduled check. How often clients check is decided in spec 007.

## The same app on two servers

**Confirmed by the user** (2026-12-31): an installed app keeps getting updates from the server it was installed from. The user can switch it to another server by hand.

## Where app files are downloaded from

**Confirmed by the user** (2026-12-31): clients download app files straight from the git provider. The server does not keep copies.

Consequence: a download fails if the provider is down or the release is deleted.

Exception, **confirmed by the user** (2026-12-31): the server passes files from private repositories through to allowed accounts, because clients cannot reach them on their own. Details are in spec 004.

**Confirmed by the user** (2026-12-31): the client checks each download against a checksum recorded by the server, and refuses a file that does not match. Details are in spec 006.

## Open questions

None remaining.
