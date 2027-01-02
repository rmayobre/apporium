# 012: Distribution and documentation

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How Apporium itself is licensed, released and documented.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 001, 008 and 010):

- Apporium is open source. (From the project goal.)
- The Android client gets its updates from the official Apporium repository.
- The project ships a ready-made Compose file with Traefik.

## License

**Confirmed by the user** (2026-12-31): AGPL-3.0. Anyone can use, change and host Apporium, but someone who offers a changed version to others must share their changes under the same license.

Effect on the later idea of customized apps: someone who gives a changed app to other people must also give those people its source code.

## Where Apporium is published

**Confirmed by the user** (2026-12-31): people first download the Android app from GitHub Releases in the official repository. Every server's web client links to it.

Consequence: people must allow installs from their browser.

**Confirmed by the user** (2027-01-01): the server is published as a container image in GitHub's container registry.

Before the 2027 global rollout of Android developer verification (spec 001), the official app should be registered to a verified developer. Otherwise people may need Android's advanced flow to install it.

## Documentation

**Confirmed by the user** (2027-01-01), for the first release:

- A README that explains what Apporium is and how to try it.
- A self-hosting guide: setup, settings, upgrades, backups and restoring.
- A guide for admins and curators.
- A guide for app developers, including the `apporium.yaml` file.
- A contributing guide.

## Open questions

None remaining.
