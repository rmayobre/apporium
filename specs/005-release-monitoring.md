# 005: Release monitoring and git providers

Status: Complete, waiting for the user's final review

Each item is marked **Confirmed by the user**, **Default** (a detail Claude filled in, which the user can change) or **My suggestion, not yet confirmed**.

## Purpose

How the server finds new releases, and which git providers it understands.

## Already decided

**Confirmed by the user** (2026-12-31, see specs 001, 002 and 004):

- The server monitors the repositories in its catalog for releases.
- The admin can connect git provider accounts to reach private repositories.

## Providers

**Confirmed by the user** (2026-12-31): the first release supports GitHub, GitLab, Gitea and Forgejo.

**Later, not in the first release** (the user's idea, 2026-12-31): adding git repositories from unknown providers.

**Confirmed by the user** (2026-12-31): privately run GitLab, Gitea and Forgejo servers work in the first release. The admin adds one by entering its address.

Consequence: different versions of each need testing. Codeberg runs on Forgejo.

**Confirmed by the user** (2027-01-01): each provider is a separate adapter behind one shared interface. This leaves room for unknown providers later.

## Checking for releases

**Confirmed by the user** (2026-12-31): the server checks each repository every hour, and the admin can change the interval.

**Later, not in the first release** (the user's idea, 2026-12-31): webhooks, so a repository can report a release at once. Setting one up needs admin rights on the repository.

## Pre-releases

**Confirmed by the user** (2026-12-31): people get stable releases by default, and can opt in to pre-releases for each app.

Consequence: going back from a pre-release to a stable release may mean reinstalling the app and losing its data. The client should warn about this when someone opts in.

## Choosing the right file

**Confirmed by the user** (2026-12-31): the right file is picked automatically, so the user just taps Install. For apps with unusual files, a curator sets a rule once.

**Confirmed by the user** (2026-12-31): the server reads each Android file to learn which devices it fits, and the client picks the match. A curator's rule is a file name pattern.

**Default** (chosen by Claude to fill a gap, 2027-01-01; change it if the user asks):

- To check a new file, the server downloads it once to a temporary folder, reads it, records its checksum and deletes it. This does not conflict with keeping no copies (spec 002).
- One repository can have several listings, one for each app ID it releases.
- The first approval of an app records its app ID and signing key. Later releases are compared with these.

## Web apps (PWAs)

**Confirmed by the user** (2026-12-31): in the first release, web apps are hosted on the developer's own site, and the catalog links to them there.

Consequences: a web app updates itself from its own site, so Apporium has nothing to install when a new version comes out. A web app that isn't hosted anywhere can't be listed.

**Later, not in the first release** (confirmed by the user, 2026-12-31): the Apporium server can host web apps itself, from an address the admin sets. In the user's words: "I would like the option for the admins to add their own custom server URL for this." Each hosted app would probably need its own subdomain, so that apps can't reach each other's stored data.

**Confirmed by the user** (2026-12-31): a web app's listing holds its repository and its live address, and shows its release notes.

## Limits

GitHub allows 60 requests an hour without a token and 5,000 with a user token. Sources are in spec 001. Without a token, hourly checks use up the GitHub limit at about 60 repositories, if each check takes one request. An admin with a larger catalog should add a token.

## Open questions

None remaining.
