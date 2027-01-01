# 010: Self-hosting and public instances

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How someone sets up, runs, updates and backs up a server. Easy self-hosting is the project's first priority.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 002 and 004):

- One container holds the server, the web client and a SQLite database, with one data folder to back up.
- Each server runs on one machine.
- The admins of each instance decide what it lists.
- A new server starts with invite-only sign-ups.

## Secure connections (HTTPS)

A public server needs HTTPS, so that sign-ins and downloads can't be read or changed on the way.

**Confirmed by the user** (2026-12-31): the project ships a ready-made setup with Traefik.

What that means: a Compose file starts Apporium with Traefik in front of it, and Traefik gets and renews the certificates. The Apporium container does not handle certificates itself. People who already run a reverse proxy can use their own.

**Confirmed by the user** (2027-01-01): Traefik reads its routes from a small file in the setup, not from Docker. That way it does not need access to the Docker socket, which would give it control over every container on the machine.

## First setup

**Confirmed by the user** (2026-12-31): on first start, the owner opens the server in a browser and gets a setup page. The page asks for a one-time code from the server's log, then creates the admin account.

Consequence: the page must stop working once an admin exists.

## Settings

**Confirmed by the user** (2027-01-01): environment variables hold only what the server needs to start, such as its web address and data folder. Everything else is changed in the admin area.

## Backups and server updates

**Confirmed by the user** (2026-12-31): the server backs up its database every day and keeps the last 7 days. It also makes a backup before each upgrade.

Consequence: the backups are on the same machine, so owners still need to copy them elsewhere in case it fails.

**Confirmed by the user** (2027-01-01):

- Backups are saved in the data folder.
- An owner upgrades by pulling the new container. The server updates its database by itself on start.
- To restore, the owner puts a backup in place and starts the server.

## Open questions

None remaining.
