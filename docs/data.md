# Data

The wheel saves on the account, in `PocketPosturizerDB`. So does Keep Wheel Open, unless a character has Character Specific Settings on and uses its own, in `PocketPosturizerCharDB`.

- `PocketPosturizerDB.wheel`: 8 emote tokens, from the right section counterclockwise, with `false` for an empty one. Every character shares it.
- `PocketPosturizerDB.stayOpen`: `false` by default. It is Keep Wheel Open.
- `PocketPosturizerCharDB.characterSettings`: `false` by default. On uses this character's `settings`.
- `PocketPosturizerCharDB.settings`: the same option as the account's. It is missing until Character Specific Settings is first turned on, and stays when it is turned off.

The toolkit keeps these beside them.

- `PocketPosturizerDB.log`, `logLevel`: the log, one text a session, and the kind of build that wrote it.
- `PocketPosturizerDB.characters`: how many characters were numbered for the log.
- `PocketPosturizerCharDB.character`: this character's number in the log.
- `schema`, in both tables: the saved data's version.

A working build's log names the character, and numbers none. A beta's and a release's log write the number in place of the name.
