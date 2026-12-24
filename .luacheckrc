-- Lint for the client's Lua 5.1; embedded libraries are linted by their own authors.
-- `globals` lists the only globals the addon sets; add each game global it reads to `read_globals`.
std = "lua51"
exclude_files = { "Libs/JigBoltgripToolkit", "Libs/AceLocale-3.0", "Libs/LibStub" }
globals = { "PocketPosturizerDB", "PocketPosturizerCharDB", "UISpecialFrames" }
max_line_length = false
ignore = { "21./self", "212" }
read_globals = {
	"C_ChatInfo", "C_RestrictedActions", "C_Texture", "Constants", "CreateFrame", "CreateMacro", "debugprofilestop",
	"DISABLED_FONT_COLOR", "EDIT", "EMOTE_MESSAGE", "EmoteList", "EMPTY", "Enum", "ERR_NOT_IN_COMBAT", "EventUtil",
	"GameTooltip", "GameTooltip_AddBlankLineToTooltip", "GameTooltip_AddNormalLine", "GameTooltip_Hide", "GameTooltip_SetTitle",
	"GetLocale", "RADIAL_LABEL_NO_TARGET", "TARGET", "UnitName",
	"GetBindingKey", "GetMacroInfo", "GetNumMacros", "HIGHLIGHT_FONT_COLOR", "InCombatLockdown", "InputUtil", "LibStub",
	"MAXEMOTEINDEX", "Mixin", "NORMAL_FONT_COLOR", "PlaySound", "SOUNDKIT", "strtrim", "tContains", "TextEmoteSpeechList",
	"UIParent", "UnitExists", "UnitFactionGroup", "VOICEMACRO_LABEL",
}
files["tests"] = { std = "+busted" }
