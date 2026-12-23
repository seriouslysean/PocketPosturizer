local addonName, ns = ...
local L = ns.L

local MACRO_NAME = "PP"
local MACRO_ICON = 3750314 -- the icon of every emote on Blizzard's gamepad radial (GamepadRadial.lua)
local PER_CHARACTER = false

-- The name of the player's macro for the wheel, which they may have changed.
local function MacroName()
	for index = 1, (GetNumMacros()) do
		local name, _, body = GetMacroInfo(index)
		if body and strtrim(body) == ns.MACRO_TEXT then
			return name
		end
	end
end

local function MakeMacro()
	local existing = MacroName()
	if InCombatLockdown() then
		ns.toolkit:Print(ERR_NOT_IN_COMBAT)
	elseif existing then
		ns.toolkit:Print(L["%s is already in your macros."]:format(existing))
	elseif GetNumMacros() >= Constants.MacroConsts.MAX_ACCOUNT_MACROS then
		ns.toolkit:Print(L["Your general macros are full."])
	else
		CreateMacro(MACRO_NAME, MACRO_ICON, ns.MACRO_TEXT, PER_CHARACTER)
		ns.toolkit:Print(L["%s macro created in General Macros. Drag it to an action bar."]:format(MACRO_NAME))
	end
end

-- One table drives the chat help and the Commands rows; the kit adds the "open the options" entry and help.
ns.commands = {
	{ action = "edit", label = L["Emote Wheel"], button = EDIT, description = L["Choose the emotes on your wheel"],
		run = ns.EditWheel },
	{ action = "macro", label = L["Emote Wheel Macro"], button = L["Create"],
		description = L["Create the emote wheel macro in General Macros"], run = MakeMacro },
}

function ns.InitSettings()
	local toolkit = ns.toolkit
	local module = toolkit:RegisterModule(addonName)
	toolkit:BuildOptions(module, ns.options, {
		{ place = "lead", rows = {
			{ kind = "keybinding", binding = ns.BINDING },
			{ kind = "checkbox", key = "stayOpen", label = L["Keep Wheel Open"], default = false,
				tooltip = L["Keep the wheel open after you release its key, until you press it again."] },
		} },
	})
	toolkit:RegisterCommands(module, ns.commands)
	toolkit:FinishModule(module)
end
