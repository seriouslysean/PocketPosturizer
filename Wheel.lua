local addonName, ns = ...
local toolkit = ns.toolkit

-- Shape and art of Blizzard's gamepad radial (GamepadRadial.lua, GamepadRadial.xml). The sizes are the atlases' widths in
-- UiTextureAtlasMember, build 1.60.1.71619.
local SECTIONS = 8
local SECTION_ANGLE = 360 / SECTIONS
local SECTION_DISTANCE = 150
local ART_ROTATION = 270
local WHEEL_ATLAS = "gamepad-radial-menu-wheelbg"
local SELECTED_ATLAS = "gamepad-radial-menu-selected"
local DISABLED_ATLAS = "gamepad-radial-menu-disabled"
local WHEEL_SIZE, SECTION_ART_SIZE = 540, 169

-- Smaller than the radial, which has the middle of the screen to itself.
local SCALE = 0.7
local LABEL_WIDTH = 78
-- Nearer the center than this points at nothing, so letting go there cancels.
local CENTER_RADIUS = 40
-- A wheel moved in from the screen's edge does not have the pointer at its center, so nothing is picked until it moves.
local MOVE_THRESHOLD = 8

local WHEEL_NAME = addonName .. "Wheel"

local WheelMixin = {}

local function SectionOffset(index)
	local angle = math.rad((index - 1) * SECTION_ANGLE)
	return SECTION_DISTANCE * SCALE * math.cos(angle), SECTION_DISTANCE * SCALE * math.sin(angle)
end

local function AddSectionArt(wheel, atlas, sublevel)
	local texture = wheel:CreateTexture(nil, "ARTWORK", nil, sublevel)
	texture:SetAtlas(atlas)
	texture:SetSize(SECTION_ART_SIZE * SCALE, SECTION_ART_SIZE * SCALE)
	texture:Hide()
	return texture
end

local function PlaceSectionArt(texture, index)
	texture:ClearAllPoints()
	texture:SetPoint("CENTER", SectionOffset(index))
	texture:SetRotation(math.rad((index - 1) * SECTION_ANGLE - ART_ROTATION))
end

function WheelMixin:Init()
	self:SetSize(WHEEL_SIZE * SCALE, WHEEL_SIZE * SCALE)
	self:SetClampedToScreen(true)
	self:RegisterForClicks("LeftButtonUp", "RightButtonUp")

	local background = self:CreateTexture(nil, "BACKGROUND")
	background:SetAtlas(WHEEL_ATLAS)
	background:SetAllPoints()

	self.highlight = AddSectionArt(self, SELECTED_ATLAS, 1)
	self.labels, self.shades = {}, {}
	for index = 1, SECTIONS do
		self.shades[index] = AddSectionArt(self, DISABLED_ATLAS, 0)
		PlaceSectionArt(self.shades[index], index)
		local label = self:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		label:SetSize(LABEL_WIDTH, 0)
		label:SetPoint("CENTER", SectionOffset(index))
		self.labels[index] = label
	end

	self:SetScript("OnUpdate", self.OnUpdate)
	self:SetScript("OnHide", self.OnHide)
	self:SetScript("OnClick", self.OnClick)
end

function WheelMixin:Token(index)
	local token = ns.db.wheel[index]
	token = token and ns.EmoteForCharacter(token)
	-- A saved emote a client update took away counts as empty.
	return token and ns.EmoteCommand(token) and token
end

-- Editing sends nothing, so a chat restriction does not grey it.
function WheelMixin:IsGreyed()
	return self.locked and not self.editing
end

function WheelMixin:Refresh()
	local greyed = self:IsGreyed()
	for index, label in ipairs(self.labels) do
		local token = self:Token(index)
		label:SetText(token and ns.EmoteCommand(token) or self.editing and EMPTY or "")
		local color = NORMAL_FONT_COLOR
		if greyed or not token then
			color = DISABLED_FONT_COLOR
		elseif index == self.pointed then
			color = HIGHLIGHT_FONT_COLOR
		end
		label:SetTextColor(color:GetRGB())
		self.shades[index]:SetShown(greyed)
	end
	-- Editing keeps the art on the section being set, and the pointed one shows by its text.
	local lit = self.editing or self.pointed
	self.highlight:SetShown(lit ~= nil and not greyed)
	if lit then
		PlaceSectionArt(self.highlight, lit)
	end
	self:RefreshTooltip()
end

-- Beside the wheel, so no section is covered: on the left while editing, as the list is on the right, and otherwise on the
-- side with more screen, as for a bag item (ContainerFrame.lua).
function WheelMixin:RefreshTooltip()
	local token = self.pointed and self:Token(self.pointed)
	if not token or not ns.HasTooltip(token) or self:IsGreyed() then
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
		return
	end
	GameTooltip:SetOwner(self, "ANCHOR_NONE")
	if self.editing or self:GetCenter() > UIParent:GetWidth() / 2 then
		GameTooltip:SetPoint("RIGHT", self, "LEFT")
	else
		GameTooltip:SetPoint("LEFT", self, "RIGHT")
	end
	ns.FillTooltip(token)
end

-- The section the pointer is over, or nil at the center, before it moves, and past the rim of a wheel that takes clicks.
function WheelMixin:PointedSection()
	local x, y = InputUtil.GetCursorPosition(UIParent)
	if not self.moved then
		local dx, dy = x - self.startX, y - self.startY
		if dx * dx + dy * dy < MOVE_THRESHOLD * MOVE_THRESHOLD then
			return nil
		end
		self.moved = true
	end
	local centerX, centerY = self:GetCenter()
	local dx, dy = x - centerX, y - centerY
	local distance = math.sqrt(dx * dx + dy * dy)
	if distance < CENTER_RADIUS or (not self.holding and distance > self:GetWidth() / 2) then
		return nil
	end
	return math.floor(math.deg(math.atan2(dy, dx)) / SECTION_ANGLE + 0.5) % SECTIONS + 1
end

function WheelMixin:OnUpdate()
	local pointed = self:PointedSection()
	if pointed ~= self.pointed then
		self.pointed = pointed
		self:Refresh()
		if pointed then
			PlaySound(SOUNDKIT.GAMEPAD_RADIAL_MENU_HIGHLIGHT)
		end
	end
end

function WheelMixin:OnHide()
	-- Hiding the whole interface leaves the wheel shown under it, to come back half closed.
	self:Hide()
	self.holding = false
	self.pointed = nil
	self:RefreshTooltip()
	if self.editing then
		self.editing = nil
		ns.HideList()
	end
	PlaySound(SOUNDKIT.GAMEPAD_RADIAL_MENU_CLOSE)
end

function WheelMixin:Send()
	local index = self.pointed
	local token = index and self:Token(index)
	if not token then
		ns.module.log.beta("emote not sent", "reason", index and "empty" or "center")
		return
	end
	if self.locked then
		ns.module.log.beta("emote not sent", "reason", "chat_locked", "emote", token)
		return
	end
	-- With no target named, the game uses the player's own, or nobody. True back means the game refused it.
	local refused = C_ChatInfo.PerformEmote(token)
	ns.module.log.beta("emote sent", "emote", token, "refused", refused == true, "targeted", UnitExists("target"),
		"combat", (InCombatLockdown()))
end

function WheelMixin:OnClick(button)
	-- A click can land before the frame's next update.
	self:OnUpdate()
	if not self.editing then
		if button == "LeftButton" then
			self:Send()
		end
	elseif self.pointed then
		self:Choose(self.pointed)
		if button == "RightButton" then
			self:Assign(false)
		end
	end
end

function WheelMixin:Choose(index)
	self.editing = index
	self:Refresh()
	ns.MarkList(ns.db.wheel[index])
end

function WheelMixin:Assign(token)
	ns.db.wheel[self.editing] = token
	ns.module.log.beta("section set", "section", self.editing, "emote", token or "none")
	self:Refresh()
	ns.MarkList(token)
end

local wheel

local function Wheel()
	if not wheel then
		local started = debugprofilestop()
		wheel = Mixin(CreateFrame("Button", WHEEL_NAME, UIParent), WheelMixin)
		wheel:Hide()
		wheel:Init()
		-- Escape closes a frame the game finds here by name.
		table.insert(UISpecialFrames, WHEEL_NAME)
		toolkit:Time(ns.module, "wheel made", started)
		for _, atlas in ipairs({ WHEEL_ATLAS, SELECTED_ATLAS, DISABLED_ATLAS }) do
			if not C_Texture.GetAtlasInfo(atlas) then
				ns.module.log.release("art missing", "atlas", atlas)
			end
		end
	end
	return wheel
end

-- Place the wheel before calling this.
local function Show(self, clickable)
	self.locked = C_RestrictedActions.IsAddOnRestrictionActive(Enum.AddOnRestrictionType.Chat)
	self.startX, self.startY = InputUtil.GetCursorPosition(UIParent)
	-- The editor opens away from the pointer, so its first click counts.
	self.moved = self.editing ~= nil
	self:EnableMouse(clickable)
	self:Show()
	self:Raise()
	self:Refresh()
	PlaySound(SOUNDKIT.GAMEPAD_RADIAL_MENU_EMOTES_OPEN)
end

local function OpenAtPointer(holding)
	local self = Wheel()
	self.holding = holding
	self:SetFrameStrata("DIALOG")
	InputUtil.AnchorRegionToCursor(self, "CENTER")
	Show(self, not holding)
	if ns.module.log.BETA then
		-- The two points differ where the screen's edge moved the wheel in.
		local x, y = self:GetCenter()
		ns.module.log.beta("wheel opened", "hold", holding, "locked", self.locked, "combat", (InCombatLockdown()),
			"pointer_x", self.startX, "pointer_y", self.startY, "wheel_x", x, "wheel_y", y)
	end
end

local function Toggle()
	if wheel and wheel:IsShown() then
		wheel:Hide()
	else
		OpenAtPointer(false)
	end
end

-- The list sits to the right, so the pair is centered.
function ns.EditWheel()
	local self = Wheel()
	self:Hide()
	local list = ns.WheelList()
	self:SetFrameStrata("FULLSCREEN_DIALOG")
	self.editing = 1
	self:ClearAllPoints()
	self:SetPoint("CENTER", UIParent, "CENTER", -list:GetWidth() / 2, 0)
	Show(self, true)
	list:ClearAllPoints()
	list:SetPoint("LEFT", self, "RIGHT")
	list:Show()
	self:Choose(1)
	ns.module.log.beta("editor opened", "combat", (InCombatLockdown()))
end

function ns.AssignEmote(token)
	wheel:Assign(token)
end

function ns.CloseWheel()
	wheel:Hide()
end

function ns.SetLocked(locked)
	if wheel and wheel:IsShown() then
		wheel.locked = locked
		wheel:Refresh()
	end
end

-- The key binding and the macro both press this button. A macro's /click sends a release with no press before it, so
-- it cannot hold, and it opens the wheel to stay.
local BUTTON_NAME = addonName .. "Button"
ns.BINDING = "CLICK " .. BUTTON_NAME .. ":LeftButton"
ns.MACRO_TEXT = "/click " .. BUTTON_NAME
_G["BINDING_NAME_" .. ns.BINDING] = ns.L["Open Emote Wheel"]

local button = CreateFrame("Button", BUTTON_NAME, UIParent)
local keyDown = false
button:RegisterForClicks("AnyDown", "AnyUp")
button:SetScript("OnClick", function(_, _, down)
	if down then
		keyDown = true
		if ns.options.stayOpen or (wheel and wheel:IsShown()) then
			Toggle()
		else
			OpenAtPointer(true)
		end
	elseif not keyDown then
		Toggle()
	else
		keyDown = false
		if wheel and wheel.holding then
			wheel:OnUpdate()
			wheel:Send()
			wheel:Hide()
		end
	end
end)
