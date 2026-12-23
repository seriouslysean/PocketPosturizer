local _, ns = ...
local toolkit = ns.toolkit

local ROW_WIDTH, ROW_HEIGHT = 150, 18
local MARGIN, TITLE_HEIGHT, HEADING_HEIGHT = 14, 30, 22

local list

local function AddRow(parent, token, x, y)
	local row = CreateFrame("Button", nil, parent)
	row:SetSize(ROW_WIDTH, ROW_HEIGHT)
	row:SetPoint("TOPLEFT", x, y)
	row:SetNormalFontObject("GameFontHighlightSmall")
	row:SetText(ns.EmoteCommand(token))
	local text = row:GetFontString()
	text:ClearAllPoints()
	text:SetPoint("LEFT", 8, 0)
	-- The two atlases of the game's options list (Blizzard_CategoryList.lua).
	row:SetHighlightAtlas("Options_List_Hover")
	row.mark = row:CreateTexture(nil, "BACKGROUND")
	row.mark:SetAtlas("Options_List_Active")
	row.mark:SetAllPoints()
	row.mark:Hide()
	row:SetScript("OnClick", function() ns.AssignEmote(token) end)
	row:SetScript("OnEnter", function()
		if ns.HasTooltip(token) then
			GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
			ns.FillTooltip(token)
		end
	end)
	row:SetScript("OnLeave", GameTooltip_Hide)
	return row
end

function ns.WheelList()
	if list then
		return list
	end
	local started = debugprofilestop()
	list = CreateFrame("Frame", nil, UIParent, "DefaultPanelTemplate")
	list:Hide()
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:EnableMouse(true)
	list.TitleContainer.TitleText:SetText(ns.L["Emote Wheel"])
	local close = CreateFrame("Button", nil, list, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT")
	close:SetScript("OnClick", ns.CloseWheel)

	list.rows = {}
	local longest = 0
	local groups = ns.EmoteGroups()
	for column, group in ipairs(groups) do
		local x = MARGIN + (column - 1) * ROW_WIDTH
		local heading = list:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		heading:SetPoint("TOPLEFT", x + 8, -TITLE_HEIGHT)
		heading:SetText(group.heading)
		for index, token in ipairs(group.tokens) do
			list.rows[token] = AddRow(list, token, x, -TITLE_HEIGHT - HEADING_HEIGHT - (index - 1) * ROW_HEIGHT)
		end
		longest = math.max(longest, #group.tokens)
	end
	list:SetSize(2 * MARGIN + #groups * ROW_WIDTH, TITLE_HEIGHT + HEADING_HEIGHT + longest * ROW_HEIGHT + MARGIN)
	toolkit:Time(ns.module, "list made", started)
	return list
end

-- Marks the emote the chosen section holds.
function ns.MarkList(token)
	token = token and ns.EmoteForCharacter(token)
	for name, row in pairs(list.rows) do
		row.mark:SetShown(name == token)
	end
end

function ns.HideList()
	list:Hide()
end
