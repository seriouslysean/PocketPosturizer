local _, ns = ...

-- Blizzard's radial has this emote and its chat menu does not, so the list would lack one the wheel starts with.
local MISSING_FROM_MENU = "ANGRY"
local ALLIANCE_CRY, HORDE_CRY = "FORTHEALLIANCE", "FORTHEHORDE"

local commands

-- The game's slash command for an emote, in the player's language, or nil for a token it does not have.
function ns.EmoteCommand(token)
	if not commands then
		commands = {}
		for i = 1, MAXEMOTEINDEX do
			local name = _G["EMOTE" .. i .. "_TOKEN"]
			-- Two entries are named FLEE, and the chat menu shows the first.
			if name and not commands[name] then
				commands[name] = _G["EMOTE" .. i .. "_CMD1"]
			end
		end
	end
	return commands[token]
end

-- The wheel is the account's, so a faction's cry becomes the character's own, as in the chat menu (ChatFrameMenuButton.lua).
function ns.EmoteForCharacter(token)
	if token == ALLIANCE_CRY or token == HORDE_CRY then
		local faction = UnitFactionGroup("player", true)
		return faction == "Horde" and HORDE_CRY or faction == "Alliance" and ALLIANCE_CRY or token
	end
	return token
end

local function Sorted(list, extra)
	local tokens = {}
	local function Add(token)
		if ns.EmoteCommand(token) then
			tokens[#tokens + 1] = token
		end
	end
	for _, token in ipairs(list) do
		Add(token)
	end
	if extra and not tContains(tokens, extra) then
		Add(extra)
	end
	table.sort(tokens, function(a, b) return ns.EmoteCommand(a) < ns.EmoteCommand(b) end)
	return tokens
end

-- The chat menu's two lists under its own headings.
function ns.EmoteGroups()
	return {
		{ heading = EMOTE_MESSAGE, tokens = Sorted(EmoteList, MISSING_FROM_MENU) },
		{ heading = VOICEMACRO_LABEL, tokens = Sorted(TextEmoteSpeechList) },
	}
end
