# Design

"Emote Radial" and every label are placeholders until chosen.

## The wheel

- One wheel of 8 emotes, saved for the account.
- Hold the key, point and let go to send. Letting go at the center sends nothing.
- With "Keep Wheel Open" on, press to open, click emotes and press again to close.
- It opens at the pointer, as the game's ping wheel does. Near a screen edge it moves in, and nothing is picked until the pointer moves.
- It uses the art and geometry of Blizzard's gamepad radial (`Blizzard_Gamepad/UI/Radials/GamepadRadial.xml`) at 0.7 of its size. The ping wheel's art has 4 sections only on this client.
- Blizzard's own radial is left alone. Its emotes are a file local, and writing into its tables taints the gamepad.
- Mouse and keyboard only for now. A controller wheel would open full screen.

## Emotes

- A section shows the game's slash command (`EMOTEn_CMD1`). The game has no icon for each emote, and Blizzard's radial shows one icon for all 8.
- The list holds the chat menu's two groups under its headings (`ChatEmoteConstants.lua`, `ChatFrameMenuButton.lua`), and Angry, which Blizzard's radial has and the menu lacks.
- `C_ChatInfo.PerformEmote` is called with no target, as Blizzard's radial does.
- The sections grey out while `C_RestrictedActions` says chat is restricted, because the game then refuses emotes from an addon.

## Departs from Blizzard

- The emote list is a window of the module's own beside the wheel.
  - Blizzard's way is a menu or a dropdown, which the toolkit bans ([options.md](https://github.com/seriouslysean/JigBoltgripToolkit/blob/main/docs/options.md), "Banned controls"), and a `choice` has 5 stops at most.
  - Approved 2026-12-23.
  - A dropdown that works under the Gamepad UI would let it return.

## Not seen in game

- The art drawing, and the longest commands fitting a section.
- An emote sent in combat outside an instance.
- The key's release arriving while the wheel is up.
- The wheel and the list showing above the Options window.
