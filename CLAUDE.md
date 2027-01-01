# Apporium

An open source app store that anyone can host. A Dart server watches git repositories for releases, and Flutter clients for Android and the web install and update the apps.

## The specs are the contract

- Read `specs/003-conventions.md` first, then `specs/001-vision-and-scope.md`, then the spec you are working on.
- Build what the specs say. Do not invent decisions. If something is missing or two specs disagree, stop and ask.
- Do not change the specs unless the user asks.
- Items marked **Default** can change if the user asks. Items marked **Later** or **Out of scope** are not built now.

## Key rules

- Priorities, in order: easy to self-host, safe installs, simple to maintain, number of platforms.
- Layout: `server/`, `client/`, `packages/shared/`, `deploy/`, `specs/`.
- Clients use only Flutter's own state tools. Do not add a state management package.
- The server keeps no copies of app files, and provider tokens never leave it.
- License: AGPL-3.0.

## How to work

- One step of the build order at a time. Write the tests first.
- Commit after each step, then stop for review.
- Tests never call real git providers and never need real tokens.
- Never install anything on a physical phone. Android install tests run on an emulator only.
- Say plainly what was not tested.
- CI runs on Woodpecker (`.woodpecker/`). Do not add GitHub Actions workflows.
