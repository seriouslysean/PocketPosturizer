local _, ns = ...

-- The shipped lines are English, and a tooltip in two languages would read as a mistake.
local TEXT = GetLocale() == "enUS" and ns.EMOTE_TEXT or {}
local NO_NAME = "<" .. TARGET .. ">"

local function AddVariant(heading, text)
	GameTooltip_AddNormalLine(GameTooltip, heading)
	GameTooltip_AddHighlightLine(GameTooltip, text)
end

-- Fills the tooltip its caller has placed: the command, then what you read with a target and with none.
function ns.FillTooltip(token)
	local text = TEXT[token]
	GameTooltip_SetTitle(GameTooltip, ns.EmoteCommand(token))
	if text and text.target then
		local name = UnitName("target")
		if not ns.toolkit.Readable(name) then
			name = NO_NAME
		end
		AddVariant(TARGET, text.target:format(name))
	end
	if text and text.alone then
		AddVariant(RADIAL_LABEL_NO_TARGET, text.alone)
	end
	GameTooltip:Show()
end
