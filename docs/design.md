# Design

The device is a pocket watch that keeps eight poses and jolts its owner into the one its hand points at.

## The wheel

- One wheel of 8 emotes, saved for the account.
- Hold the key, point and let go to send. Letting go at the center sends nothing.
- With "Keep Wheel Open" on, press to open, click emotes and press again to close.
- It opens at the pointer, as the game's ping wheel does. Near a screen edge it moves in, and nothing is picked until the pointer moves. The editor opens mid-screen and picks at once.
- It uses the art and geometry of Blizzard's gamepad radial (`Blizzard_Gamepad/UI/Radials/GamepadRadial.xml`) at 0.7 of its size. The ping wheel's art has 4 sections only on this client.
- Blizzard's own radial is left alone. Its emotes are a file local, and writing into its tables taints the gamepad.
- Mouse and keyboard only for now. A controller wheel would open full screen.

## Emotes

- A section shows the game's slash command (`EMOTEn_CMD1`). The game has no icon for each emote, and Blizzard's radial shows one icon for all 8.
- The list holds the chat menu's two groups under its headings (`ChatEmoteConstants.lua`, `ChatFrameMenuButton.lua`), and Angry, which Blizzard's radial has and the menu lacks.
- Pointing at an emote, on the wheel or in the list, shows what you read with a target and with none.
  - The tooltip has the shape of the game's own options, a white title, then a white label and gold text for each line.
  - No game function gives these lines, so they ship from the game's `EmotesText` and `EmotesTextData` tables. The tooltip names the current target.
  - This is the one data file with words in place of IDs, because the client has no lookup for them.
  - They are English, so another language shows no tooltip.
  - `/stand`, `/sit`, `/lean`, `/train` and the faction cries have no line in those tables, so they show no tooltip, and some calls have one only without a target.
- `C_ChatInfo.PerformEmote` is called with no target, as Blizzard's radial does.
- The sections grey out while `C_RestrictedActions` says chat is restricted, because the game then refuses emotes from an addon.

## Departs from Blizzard

- The emote list is a window of the module's own beside the wheel.
  - Blizzard's way is a menu or a dropdown, which the toolkit bans ([options.md](https://github.com/seriouslysean/JigBoltgripToolkit/blob/main/docs/options.md), "Banned controls"), and a `choice` has 5 stops at most.
  - Approved 2026-12-23.
  - A dropdown that works under the Gamepad UI would let it return.

## Not seen in game

- An emote sent in combat outside an instance.
- The tooltip beside the wheel at each screen edge.
