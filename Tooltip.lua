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

local owner, shown

-- Place the tooltip before calling this.
function ns.FillTooltip(token)
	owner, shown = GameTooltip:GetOwner(), token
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

-- The open tooltip names the target, which can change under it.
function ns.RefreshTooltip()
	if owner and GameTooltip:IsShown() and GameTooltip:IsOwned(owner) then
		ns.FillTooltip(shown)
	end
end
