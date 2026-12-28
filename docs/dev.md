# Development

## Setup

- Turn on the pre-push hook once per clone with `git config core.hooksPath .githooks`, unless the machine's own pre-push hook already runs `scripts/check`.
- Copy a build into the game with `scripts/deploy-mac` or `scripts/deploy-deck`, never a link. Each runs the checks first and stamps the copied TOC with the commit and time.
- A new addon folder shows in the game after a restart. After that, `/reload` loads each copy.

## Checks

- `scripts/check` runs the toolkit's shared module check. The pre-push hook and CI run the same.

## Emote text

`tools/emotetext.py` writes `Data/EmoteText.lua` from the game's tables. Its header has the commands. Run it for each client build. It refuses to remove or change a line without `--accept`.

## Log

- A beta keeps `wheel opened`, `emote sent`, `emote not sent` with its reason, `editor opened` and `section set`.
- The `state` line gives Keep Wheel Open, the key and the 8 emotes, once when the world loads and again after a fault if they changed.
- `wheel opened` gives the pointer and the wheel's center, so a wheel in the wrong place shows in the log.
- A release keeps `art missing` and the `state` line.

## Development commands

- `/pocketposturizer help` lists them.
- `/boltgrip log` shows each addon's lines this session, and `log all` the saved sessions too. `log clear` removes the saved sessions and keeps this session's first line. A working build then writes its `builds` line again. The log is saved at `/reload` or logout.

## Release

- Follow "Release" and "Project page" (toolkit `docs/rules.md`).
