local addonName, ns = ...
local L = ns.L

local MACRO_NAME = "ER"
local MACRO_ICON = 3750314 -- the icon of every emote on Blizzard's gamepad radial (GamepadRadial.lua)
local PER_CHARACTER = false

local function HasMacro()
	for index = 1, (GetNumMacros()) do
		local _, _, body = GetMacroInfo(index)
		if body and body:find(ns.MACRO_TEXT, 1, true) then
			return true
		end
	end
	return false
end

local function MakeMacro()
	if InCombatLockdown() then
		ns.toolkit:Print(ERR_NOT_IN_COMBAT)
	elseif HasMacro() then
		ns.toolkit:Print(L["%s is already in your macros."]:format(MACRO_NAME))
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
		run = function() ns.EditWheel() end },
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
