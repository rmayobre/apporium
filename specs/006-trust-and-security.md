# 006: Trust and security

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How Apporium keeps people from installing something unsafe. Safe installs are the second priority, after easy self-hosting.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 002 and 004):

- The admin or a curator approves an app before it is listed.
- An installed app is updated only by the server it was installed from, unless the user switches it.
- Private apps are visible only to accounts the admin allows, app by app.

## New releases of an approved app

**Confirmed by the user** (2026-12-31): a new release is published automatically if it passes the server's checks. If the signing key has changed, the release is held for a curator.

**Confirmed by the user** (2026-12-31): these are the checks. Failing any of them holds the release for a curator.

1. **Same signing key:** the Android file is signed with the same key as the approved version. The server compares the public certificate inside each file, so developers never upload a private key.
2. **Same app:** the package name has not changed.
3. **Newer version:** the version code is higher than the last one published.
4. **Valid file:** the file is a complete Android package with a valid signature.

If a file changes after its release was published, the release is held again.

**Default** (chosen by Claude to fill a gap, 2027-01-02; change it if the user asks): the server checks signatures made with APK Signature Scheme v2 or newer. An APK signed only with the older v1 scheme cannot be listed.

A developer who changes keys with Android's key rotation also fails check 1, so a curator reviews the change. Phones on Android 8 don't support key rotation.

What the checks do not do: they do not scan for malware or read the source code. A harmful release signed with the developer's real key would pass.

These checks are for Android apps. Web apps run from the developer's own site, so Apporium cannot check their updates.

## Updates that ask for new permissions

**Confirmed by the user** (2026-12-31): the release is published, not held. The client tells the user which new permissions the update asks for, and the user can accept or deny the update.

**Confirmed by the user** (2026-12-31):

- Automatic updates pause for such an update until the user answers. This applies to sensitive permissions, such as contacts, location or SMS. Other new permissions are listed without pausing.
- Denying skips that version. The app stays on its current version, and the client asks again at the next version that still wants the access.
- The client compares the installed version's permissions with the new file's. The server can prepare the list in advance.

## Apps found to be unsafe

**Confirmed by the user** (2026-12-31), when an app is marked as unsafe:

- Everyone who already has it, installed from that server, gets a warning with a button to uninstall it.
- The app stays listed, but its install button is disabled.
- An alert dialog tells people that the app is unsafe and that the curators marked it so.

My reading: the install button looks disabled, and tapping it opens the dialog.

**Confirmed by the user** (2026-12-31): updates for the app stop while it is marked as unsafe. An admin or curator can remove the mark, for example after the developer fixes the problem.

### Reports

**Confirmed by the user** (2026-12-31):

- Only signed-in people can report an app inside Apporium.
- The curators decide whether to act on a report.
- People without an account report through GitHub issues.

Consequence: opening a GitHub issue needs a GitHub account.

**Out of scope, confirmed by the user** (2026-12-31): how and where those GitHub issues are set up. The user will probably set this up in their own GitHub repository. The server and clients need nothing for it.

### What else can prompt a review

**Confirmed by the user** (2026-12-31): the server never marks an app as unsafe by itself. Besides reports, a review can start when:

- A new release fails a check, for example because its signing key changed.
- The developer or the git provider announces a problem, or the repository disappears.

The admin or curator writes a short reason, which people see in the warning. Automatic malware scanning is not in the first release.

## Checking downloads

**Confirmed by the user** (2026-12-31): the server records a checksum for each file, and the client compares the download with it before installing. The client refuses to install a file that does not match.

Consequence: if a developer replaces a file, installs wait until the server has checked the new one.

## Provider credentials

**Confirmed by the user** (2026-12-31):

- The admin's git provider tokens are stored encrypted. The key is a server setting kept outside the data folder, so a copied backup does not reveal them.
- The admin area never shows a saved token again. It can only be replaced or removed.

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks): the setup guide tells admins to create tokens that can only read.

## Passwords and sessions

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks):

- Passwords are stored as Argon2id hashes, and sign-in attempts are limited.
- Clients sign in with a token sent in a request header, not a cookie, because a web client can talk to several servers.
- People can see and end their signed-in sessions, and can delete their account and its saved data.

## Open questions

None remaining for trust and security.
