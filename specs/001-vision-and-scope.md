# 001: Vision and scope

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

Apporium is an open source app emporium. It distributes software straight from git repositories, without a proprietary storefront.

## Confirmed by the user

- The server holds a collection of git repository URLs and monitors them for release updates.
- A server can be self-hosted, or people can use a centralized public instance.
- Client apps listen to the server for updates.
- The user can update apps manually, or let the client update them automatically.
- Clients cover mobile, web and desktop. (From the project goal.)
- Both native app installs and progressive web app (PWA) installs are supported. (From the project goal.)

## Priorities

**Confirmed by the user** (2026-12-31). When two goals conflict, the higher one wins:

1. Easy to self-host
2. Safe installs
3. Simple to maintain
4. Number of platforms supported

Consequence: some platforms may arrive after the first release.

## First release

**Confirmed by the user** (2026-12-31):

- The first release has two clients: Android and web.
- The Android client installs native apps.
- The web client covers browsing and PWA installs, including on iPhone and desktop.
- Native installs on Windows, macOS and Linux come later.

**Confirmed by the user** (2026-12-31): the server hosts the web client itself, so a self-hoster runs one thing. Details are in spec 002.

## Out of scope

**Confirmed by the user** (2026-12-31): native app installs on iPhone. iPhone users get web apps only, through the web client.

## Store model

**Confirmed by the user** (2026-12-31): each server is its own store, with a catalog curated by the server's owner. Details are in spec 004.

**Confirmed by the user** (2026-12-31): one client can connect to several servers at once.

## Platform facts that limit the design

Read from the linked pages on 2026-12-30/31. Nothing here has been tested on a device.

- **Android:** Google plans to extend developer verification to all apps on certified devices in 2027. Unverified apps will then need a one-time "advanced flow" set up by the user. Enforcement was scheduled to begin on 30 September 2026 for participating stores in Brazil, Indonesia, Singapore and Thailand. [Timeline](https://developer.android.com/developer-verification), [advanced flow](https://android-developers.googleblog.com/2026/03/android-developer-verification.html)
- **iOS:** In the EU, running an alternative marketplace requires an organization account and one of several criteria, such as a USD 1,000,000 letter of credit or a nonprofit fee waiver. Its apps must be notarized by Apple. [Apple, EU](https://developer.apple.com/support/alternative-app-marketplace-in-the-eu). Japan has a [separate program](https://developer.apple.com/support/alternative-app-marketplace-jp), not yet reviewed.
- **PWAs:** A store page can start another site's PWA install only in Chrome and Edge 158 or later, through the new Web Install API. Firefox and Safari do not support it, and support in Chrome on Android was not confirmed. Elsewhere, the store has to send the user to the app's own site to install it there. [web.dev](https://web.dev/blog/web-platform-11-2026), [status by browser](https://openpwa.net/reference/installation/navigator-install/)
- **GitHub polling:** 60 requests an hour without a token, 5,000 with a user token. An authorized check that finds no change (HTTP 304) does not count against the primary limit. [Rate limits](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api), [conditional requests](https://docs.github.com/en/rest/using-the-rest-api/best-practices-for-using-the-rest-api)
- **Silent updates on Android:** see spec 008.
- **Still to check, before native desktop installs are designed:** what Windows, macOS and Linux each allow.

## Similar projects

- **[Komi Store](https://f-droid.org/en/packages/zed.rainxch.githubstore)** (previously GitHub Store): Android and desktop, Kotlin Multiplatform, Apache 2.0. Installs and updates apps from GitHub, Codeberg, Forgejo and Gitea. Its [README](https://gitee.com/fate83/Github-Store) describes a self-hostable backend that handles discovery and an auth proxy, and does not mention PWAs.
- **[Obtainium](https://github.com/ImranR98/Obtainium)**: Android only, GPL-3.0. The client tracks release pages from many sources.

How Apporium differs, from the user's confirmed decisions: each server is a store curated by its owner, the server does the release monitoring, and PWAs sit beside native apps with a web client.

## Specs

| Spec | Topic |
|---|---|
| 001 | Vision and scope |
| 002 | Architecture and technology |
| 003 | Conventions: naming, API style, errors, versioning |
| 004 | Catalog: adding repositories, app metadata |
| 005 | Release monitoring and git providers |
| 006 | Trust and security: signatures, checksums, moderation |
| 007 | Client and server protocol, update notifications |
| 008 | Installs and updates on each platform |
| 009 | Client experience |
| 010 | Self-hosting and the public instance |
| 011 | Testing |
| 012 | Distribution and documentation |

## Open questions

None remaining.
