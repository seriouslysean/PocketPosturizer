local addonName, ns = ...
local toolkit = ns.toolkit
ns.L = LibStub("AceLocale-3.0"):GetLocale(addonName)

-- The module's record, from file load on: every file names the module to the kit with ns.module. The class
-- is the one whose color the name takes in chat.
ns.module = toolkit:NewModule(addonName, "ROGUE", "pocketposturizer")

function ns.module.state()
	local tokens = {}
	for index, token in ipairs(ns.db.wheel) do
		tokens[index] = token or "none"
	end
	return "stay_open", ns.options.stayOpen, "key", GetBindingKey(ns.BINDING), "wheel", table.concat(tokens, ",")
end

-- The emotes of Blizzard's gamepad radial, in its order from the right, counterclockwise (GamepadRadial.lua).
local DEFAULT_WHEEL = { "DANCE", "POINT", "WAVE", "KNEEL", "TRAIN", "CHICKEN", "ANGRY", "CHEER" }

EventUtil.ContinueOnAddOnLoaded(addonName, function()
	-- wheel: an emote token for each section, or false for an empty one.
	ns.db = toolkit:LoadSaved(ns.module, addonName .. "DB", { schema = 1, migrations = {},
		defaults = { wheel = DEFAULT_WHEEL }, character = addonName .. "CharDB" })
	ns.options = toolkit:CharacterSettings(ns.module, ns.db)
end)

toolkit:EventFrame(ns.module, {
	-- The key binding row needs Bindings.xml read, which is after this addon's own load.
	PLAYER_LOGIN = function()
		ns.InitSettings()
		-- After the page is finished, or the kit takes a player's build for a working one and shows its code in the corner.
		toolkit:StartLog(ns.module, ns.db, {})
	end,
	PLAYER_TARGET_CHANGED = function()
		ns.RefreshTooltip()
	end,
	ADDON_RESTRICTION_STATE_CHANGED = function(kind, state)
		if kind == Enum.AddOnRestrictionType.Chat then
			ns.SetLocked(state ~= Enum.AddOnRestrictionState.Inactive)
		end
	end,
})
