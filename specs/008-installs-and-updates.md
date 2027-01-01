# 008: Installs and updates on each platform

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How apps are installed and updated on a device. The first release covers native apps on Android, and web apps through the web client.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 001, 002 and 006):

- The user can update apps by hand, or let the client update them automatically.
- The Android client checks each server on a schedule, and at once while it is open.
- The client shows new permissions before an update, and the user can deny it.
- A file that does not match its checksum is not installed.

## Supported Android versions

**Confirmed by the user** (2026-12-31): Android 8 (API level 26) and newer.

Consequence: before Android 12, every update needs a tap from the user, even with automatic updates on. On those phones, automatic updates download in advance and the client asks the user to finish installing.

Limits on older phones, looked up on 2026-12-31 and to be checked again before building:

- Chrome stops at version 138 on Android 8 and 9, so the Web Install API does not work there. The client sends people to the web app's own site instead.
- Changing an app's signing key through Android's key rotation works from Android 9. Android 8 checks the older signature in the file.
- Flutter 3.50 supports Android API levels 24 to 37, which covers Android 8.

**Confirmed by the user** (2027-01-01): an app that needs a newer Android version than the phone has is labeled "Needs Android N or newer", and its install button is disabled. The filter for apps that work on this device hides it.

## What Android allows

The first install of an app always needs the user's approval in an Android dialog. Later updates can install without a dialog when all of these are true, according to the [Android 12 source](https://android.googlesource.com/platform/frameworks/base/+/c17bbf82ce4b%5E%21/):

- Apporium installed the app, or is updating itself.
- The app targets a high enough Android version. The minimum rises with the phone's Android version: API level 29 on Android 12, and 34 on Android 17.
- Apporium declares the permission for updating without user action and asks for a silent update.

Tested on 2027-01-01 on Android 8, 12 and 17 emulators, not on a physical phone. The results are in [the install trial](../tool/install_trial/README.md). Android's [documentation](https://developer.android.com/reference/android/content/pm/PackageInstaller.SessionParams#setRequireUserAction(int)) gives the minimum for the versions in between: 30 on Android 13, 31 on Android 14 and 33 on Android 15.

Consequence: other updates, for example to an app first installed from somewhere else, need a tap from the user.

## Automatic updates

**Confirmed by the user** (2026-12-31): automatic updates are off until the user turns them on, and the client offers this at first launch. The user can still set any app differently.

**Confirmed by the user** (2026-12-31): automatic updates download only on Wi-Fi, and the user can change this in settings. Updates started by hand work at any time.

## Apps installed from somewhere else

**Confirmed by the user** (2026-12-31): when an app in the catalog is already on the phone, the client offers to take over its updates. The user agrees for each app.

Two things must match before the client offers this:

1. **App ID:** the client finds the installed app by its package name. An app with a different ID is a separate app, and installs beside the existing one.
2. **Signing key:** the installed app is signed with the same key as the catalog's version.

Android asks the user to approve the first update. If the ID matches but the key differs, Android does not allow the update, so the client explains that the app must be uninstalled first.

**Confirmed by the user** (2026-12-31), where the offer appears:

- **On the app's page:** a "Manage updates with Apporium" button takes the place of Install.
- **In the My apps list:** a section shows apps already on the phone that a connected server also lists, so the user can take over several in one visit.

The client never interrupts with a pop-up or a notification about this.

## Updating Apporium itself

**Confirmed by the user** (2026-12-31): the Android client gets its own updates from the official Apporium repository, whichever servers it is connected to.

**Later, not in the first release** (the user's idea, 2026-12-31): people can customize the app and run their own private version of it.

**Confirmed by the user** (2027-01-01), to leave room for that: the app's name, icon, app ID, starting server and update address are build settings, not fixed in the code. A private version would have its own app ID and signing key, so it installs beside the official app, and its owner would publish its updates.

## When an app or server goes away

**Confirmed by the user** (2027-01-01): when a listing is removed without being marked unsafe, or the user removes a server, installed apps stay on the phone and keep working. They stop getting updates, My apps labels them "No longer updated", and the client offers another connected server that lists the same app.

## Open questions

None remaining.
