# Starter prompt for Claude Code

Unpack the zip into the root of an empty Apporium repository, open Claude Code there, and paste the text below.

---

Build Apporium from the specs in this repository. Work on the branch `build/first-release`, and confirm you are on it before you change anything.

Before you write any code:

1. Read `CLAUDE.md` and every file in `specs/`.
2. Report your understanding in a short summary. List any contradictions, gaps, or claims about platforms that need checking. The specs win over anything already in the repository. Don't delete old code early, and list each conflict.
3. Wait for my go-ahead.

Then build in this order. After each step, run the tests, commit, tell me what works and what you did not test, and stop for my review.

1. **Workspace.** The Dart workspace, the shared package, formatting, analysis and the checks that run on every change (specs 003 and 011).
2. **Android install trial.** A minimal app that installs a sample app and then updates it without a tap, on emulators for Android 8, 12 and the newest version. Spec 008 relies on behavior that has not been tested, so report what you find before going on.
3. **Server base.** Database, first setup, accounts, roles, sessions and backups (specs 004, 006 and 010).
4. **Catalog and releases.** Listings, `apporium.yaml`, the GitHub, GitLab, Gitea and Forgejo adapters, hourly checks and release checks (specs 004, 005 and 006).
5. **API.** The REST API, its OpenAPI file, live messages and private app downloads (specs 004 and 007).
6. **Web client.** Browsing several servers, app pages, web apps, settings and the admin area (spec 009).
7. **Android client.** Browsing, installing, checksums, new permissions, unsafe app warnings and My apps (specs 006, 008 and 009).
8. **Automatic updates.** Background checks, notifications, taking over updates and updating Apporium itself (specs 007 and 008).
9. **Self-hosting.** The container, the Compose setup with Traefik, and the setup and restore test (specs 010 and 011).
10. **Release.** The guides, the license file, and the release workflow for GitHub Releases and the container registry (spec 012). Do not publish anything without my go-ahead.
