# 004: Catalog

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How apps get into a server's catalog, and what the catalog stores about them.

## Who decides what is in the catalog

**Confirmed by the user** (2026-12-31):

- Each server is its own store with a hand-picked catalog.
- Users can suggest repositories.
- The admin or a curator approves a suggestion before it appears in the catalog.

Consequence: the admin and curators take on the approval work.

## Roles

**Confirmed by the user** (2026-12-31):

- **Admin:** runs the server, including its settings, accounts and provider connections. The admin can also approve suggestions and chooses the curators.
- **Curator:** approves suggestions and manages apps, but cannot touch server settings, accounts or provider access.

Everyone else with an account is a **member**, who can suggest apps, report unsafe apps and save settings.

## Accounts

**Confirmed by the user** (2026-12-31): anyone who can reach a server can browse and install without an account. Suggesting a repository requires signing in.

**Confirmed by the user** (2026-12-31):

- Accounts are built into the server.
- Accounts are optional. Signing in also lets a person save their settings on the server.

**Confirmed by the user** (2026-12-31): the admin chooses whether sign-ups are open or invite-only. A new server starts as invite-only.

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks): on an invite-only server, the admin creates a one-time invite code that lasts 7 days. The person signs up with it and picks their own password.

**Confirmed by the user** (2026-12-31): an account saves the person's preferences and the list of apps they installed, so a new device can offer to reinstall them. The person can turn the app list off.

Consequence: the admin could see what a signed-in person installed.

**Confirmed by the user** (2026-12-31): people sign in with a username and password. The owner can reset a password, so no email service is needed.

**Later, not in the first release** (the user's ideas, 2026-12-31): an email service for account creation, and signing in through OIDC.

**Confirmed by the user** (2027-01-01), to leave room for that: the way a person signs in is stored separately from their account, so one account can gain an email address or an OIDC sign-in later.

"Owner" and "admin" mean the same person in these specs.

## Private repositories

**Confirmed by the user** (2026-12-31): the admin can connect git provider accounts to the server, so that it can reach private repositories.

**Confirmed by the user** (2026-12-31):

- Apps from private repositories are visible only to accounts the admin allows. They stay hidden from everyone else.
- The server passes their files through to the client, because the client has no access to the private repository.

Consequence: private app downloads use the server's bandwidth.

**Confirmed by the user** (2026-12-31): access is granted app by app, so an account sees only the private apps it was given.

**Confirmed by the user** (2026-12-31): the server keeps no copies of these files, and the admin's provider credentials never leave the server.

To check: some providers may give out a short-lived download link, which would avoid passing the file through the server.

## App details

**Confirmed by the user** (2026-12-31): the server fills in an app's name, description, icon and screenshots from its repository, and the admin can edit any of them. A developer can add an optional Apporium file to the repository to supply better details.

**Confirmed by the user** (2026-12-31): the optional file is called `apporium.yaml` and sits at the top of the repository. Every field is optional:

- name, short summary, description and category
- paths to the icon and screenshots
- the file name pattern to use when a release has several Android files
- the live address, for a web app

**Confirmed by the user** (2026-12-31): details edited by the admin or a curator stay as edited when the repository changes.

## Listing rules

**Confirmed by the user** (2026-12-31): the admins of each instance, including a public one, decide which apps it accepts and whether it offers apps from public repositories, private repositories or both.

Consequence: Apporium has no built-in rule about licenses or open source.

## Open questions

None remaining.
