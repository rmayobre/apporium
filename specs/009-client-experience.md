# 009: Client experience

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

What people see and do in the Android and web clients.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 002, 006, 007 and 008):

- One client can use several servers at once.
- The client offers automatic updates at first launch.
- My apps has a section for apps on the phone that Apporium could manage.
- An app marked as unsafe stays listed, with its install button disabled and a dialog that explains why.
- The client notifies only when the user is needed.

## Browsing several servers

**Confirmed by the user** (2026-12-31): one combined store shows apps from all connected servers. People browse and search everything together. Each app is labeled with its server, and the user can filter by server. An app that two servers list appears once.

**Confirmed by the user** (2027-01-01): for an app that two servers list, the user picks the server on the app's page.

## First launch

**Confirmed by the user** (2026-12-31): the official app starts out connected to the public instance, ready to browse. People can add their own server or remove the public one at any time. First launch also offers automatic updates (spec 008).

**Confirmed by the user** (2027-01-01): a server is added by typing its address or scanning a QR code.

## Main screens

**Confirmed by the user** (2027-01-01):

- **Discover:** browse and search the combined store.
- **App page:** description, screenshots, release notes, permissions, server, and the Install button.
- **My apps:** installed apps, waiting updates, and apps Apporium could manage.
- **Settings:** servers, accounts, automatic updates and notifications.
- **Admin area:** suggestions, reports, held releases, listings, accounts, provider connections and server settings. Curators see only the parts their role allows.

## Admin and curator tools

**Confirmed by the user** (2026-12-31): the admin area is in the web client only. It works in any browser, phones included.

## Apps that don't fit the device

**Confirmed by the user** (2026-12-31): the web client shows Android apps on every device, clearly labeled. On an iPhone or a computer, the app's page has a QR code that opens it on an Android phone. A filter hides apps that don't work on the current device.

On an Android phone without the Apporium app, the web client offers to open the app's page in Apporium or to download Apporium first. It does not hand out Android files itself. **Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks).

## Open questions

None remaining.
