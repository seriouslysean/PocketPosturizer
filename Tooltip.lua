local _, ns = ...

-- The shipped lines are English, and a tooltip in two languages would read as a mistake.
local TEXT = GetLocale() == "enUS" and ns.EMOTE_TEXT or {}
local NO_NAME = "<" .. TARGET .. ">"

-- The shape of an option's lines under its setting (Blizzard_Settings.lua, CreateOptionsInitTooltip).
local function AddVariant(label, text)
	GameTooltip_AddBlankLineToTooltip(GameTooltip)
	GameTooltip_AddNormalLine(GameTooltip, ("%s: %s"):format(HIGHLIGHT_FONT_COLOR:WrapTextInColorCode(label), text))
end

-- Whether the game prints anything for an emote. A tooltip without it would only repeat the command under the pointer.
function ns.HasTooltip(token)
	return TEXT[token] ~= nil
end

-- Fills the tooltip its caller has placed: the command, then what you read with a target and with none.
function ns.FillTooltip(token)
	local text = TEXT[token]
	GameTooltip_SetTitle(GameTooltip, ns.EmoteCommand(token))
	if text.target then
		local name = UnitName("target")
		if not ns.toolkit.Readable(name) then
			name = NO_NAME
		end
		AddVariant(TARGET, text.target:format(name))
	end
	if text.alone then
		AddVariant(RADIAL_LABEL_NO_TARGET, text.alone)
	end
	GameTooltip:Show()
end
