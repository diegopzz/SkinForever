-- The add-on's button among the round buttons on the map's left edge, and the settings that
-- button opens beside that column: switches for everything the add-on draws, and the key to
-- the ring colours.
local ADDON, ns = ...

local L, C = ns.L, ns.C
-- Wider than the panel was up to 2.0.0: the longest label of the key, the Spanish one for what
-- is above the skill, ran up to the panel's edge at 252, as the client showed it.
local WIDTH, HEIGHT, EXTRA = 264, 338, 30
local KEY_TOP, KEY_ROW, KEY_COLUMN = 246, 264, 124 -- the key's heading, its first row, its columns
-- The three buttons on the right of the settings are one width. "El mejor disponible" is the
-- longest of their names, 119 pixels wide in the client's button font; in a 110-pixel button it
-- ran past both ends.
local BUTTON_WIDTH = 128
local WHERE_WIDTH = 62 -- "Where?", beside the leather's name in its row
-- The button on the map is made as the map's other round buttons are: 32 pixels, with the ring
-- the client draws round its tracking buttons, a dark ground and an icon that fills the ring.
-- Measured in the client: the ring is 26 pixels across, its centre 16 and a half pixels in from
-- the button's top left corner. So the ground and the icon, 20 pixels, are centred there, as
-- wide as the ring's opening, with their corners under the ring. The art, by the numbers the
-- client knows it under.
local ROUND = 32
local FACE, FACE_X, FACE_Y = 20, 7, -6 -- the ground and the icon: how wide, and their top left corner
local RING_ART, GROUND_ART, SHINE_ART = 136430, 136467, 136477
local SKINNING = 8613 -- the first rank of Skinning, for the icon the client gives it
local PELT = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01" -- the button's icon where the client names none
local STACK = "Krowi_WorldMapButtons-1.4" -- the library the other round buttons are stacked by
-- Where the settings open: at the top of the map, right of the column of round buttons, which
-- begins three pixels in from the map's top left corner.
local PANEL_X, PANEL_Y = 3 + ROUND + 8, -4
local LEATHER_ORDER = { "auto", "light", "medium", "heavy", "thick", "rugged" }
local ROUTE_ORDER = { "off", "skill", "leather" }
local panel -- the settings

local ROUTE_LABEL = { off = L.panel.routeOff, skill = L.panel.routeSkill, leather = L.panel.routeLeather }
local RING = "Interface\\AddOns\\" .. ADDON .. "\\assets\\tier-ring.tga"
-- The key lists the leathers first, then the two rings that are not a leather.
local KEY = { "light", "medium", "heavy", "thick", "rugged", "locked", "unknown" }

local function LeatherLabel(key)
	return key == "auto" and L.panel.leatherAuto or L.leather[key]
end

local function Next(order, current)
	for index = 1, #order do
		if order[index] == current then
			return order[index % #order + 1]
		end
	end
	return order[1]
end

-- Settings are saved in steps of 0.05; show them the same way instead of as 85.00000000000001%.
local function Percent(value)
	return math.floor(value * 100 + 0.5) .. "%"
end

local function Label(parent, x, y)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint("TOPLEFT", x, y)
	return label
end

-- A label at the right end of a row, for a value. Anchored once: seen in the client, a font
-- string anchored at both top corners is stretched across the panel, and its text lands in
-- the title row instead of at the slider it belongs to.
local function Value(parent, y)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint("TOPRIGHT", -11, y)
	return label
end

local function Checkbox(parent, x, y, onClick)
	local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	box:SetPoint("TOPLEFT", x, y)
	box.text = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	box.text:SetPoint("LEFT", box, "RIGHT", 3, 0)
	-- Its label is part of a switch: the mouse over the label is over the box, for its
	-- explanation and for a click. Measured again when the settings are shown, once the font is.
	local function Cover()
		local width = box.text.GetStringWidth and box.text:GetStringWidth() or 0
		if box.SetHitRectInsets and width > 0 then
			box:SetHitRectInsets(0, -(width + 3), 0, 0)
		end
	end
	Cover()
	box.CoverLabel = Cover
	ns.Script(box, "OnClick", function(self)
		onClick(self:GetChecked())
	end)
	return box
end

local function Button(parent, width, height, onClick)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetSize(width, height)
	ns.Script(button, "OnClick", onClick)
	return button
end

local function Slider(parent, y, low, high, onValueChanged)
	local slider = CreateFrame("Slider", nil, parent, "OptionsSliderTemplate")
	slider:SetPoint("TOPLEFT", 12, y)
	slider:SetWidth(216)
	slider:SetHeight(16)
	slider:SetMinMaxValues(low, high)
	slider:SetValueStep(0.05)
	if slider.SetObeyStepOnDrag then
		slider:SetObeyStepOnDrag(true)
	end
	ns.Script(slider, "OnValueChanged", onValueChanged)
	return slider
end

-- What a control does, said while the mouse is over it. Hooked, not set: whatever the client's
-- template did on enter and leave still happens.
local function Hint(control, text)
	control.hint = text
	ns.Hook(control, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(text, 0.92, 0.92, 0.92, 1, true)
		GameTooltip:Show()
	end)
	ns.Hook(control, "OnLeave", function(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end)
end

-- The settings, shown or hidden, as the button on the map is pressed.
local function Toggle()
	if panel:IsShown() then
		panel:Hide()
	else
		panel:Show()
	end
end

-- Without the library there is no stack to join. The button then stands where that stack puts
-- its first button, just under the map's own pin button; and under GatherLite's button when that
-- one is there, which stands just there for the same reason.
local function StandAlone(self)
	local map = WorldMapFrame
	self:ClearAllPoints()
	local gather = rawget(_G, "GatherLiteWorldmapButton")
	if gather and gather.GetParent and gather:GetParent() == map and gather:IsShown() then
		self:SetPoint("TOPLEFT", gather, "BOTTOMLEFT", 0, 0)
	else
		self:SetPoint("TOPLEFT", map.ScrollContainer or map, "TOPLEFT", 3, -32)
	end
end

-- The game's own icon for Skinning; a wolf pelt where the client names none.
function ns.ButtonIcon()
	local path = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(SKINNING)
		or GetSpellTexture and GetSpellTexture(SKINNING)
	if type(path) == "string" and path ~= "" then
		return path
	end
	return PELT
end

-- Reflects the saved settings in the panel's controls.
function ns.UpdatePanel()
	if not panel then
		return
	end
	panel.icons:SetChecked(ns.db.mapIcons and ns.db.enabled)
	panel.onlySkinnable:SetChecked(ns.db.filter == "skinnable")
	panel.minimap:SetChecked(ns.db.minimap)
	panel.zoomedOut:SetChecked(ns.db.zoomedOut)
	panel.routeButton:SetText(ROUTE_LABEL[ns.db.routeMode])
	panel.leatherButton:SetText(LeatherLabel(ns.db.routeLeather))
	panel.sizeValue:SetText(Percent(ns.db.iconScale))
	panel.opacityValue:SetText(Percent(ns.db.iconAlpha))

	-- In a capital the route belongs to the zone outside, so offer to open that zone's map.
	local exit = ns.viewedMapID and ns.CapitalExits[ns.viewedMapID]
	local offer = exit ~= nil and ns.db.routeMode ~= "off" and ns.db.enabled
	panel.openRoute:SetShown(offer)
	if offer then
		panel.openRoute:SetText(L.panel.openRoute:format(ns.ZoneDisplayName(exit[1])))
	end
	panel:SetHeight(offer and HEIGHT + EXTRA or HEIGHT)
end

-- What the button on the map says of the character and of the zone on the map: the skill, and
-- how many of that zone's areas lie within it.
local function StatusLines()
	local lines = {}
	lines[1] = ns.skill and L.panel.yourSkill:format(ns.skill) or L.noSkill
	local mapID = ns.viewedMapID
	local info = mapID and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
	local zone = info and info.mapType == Enum.UIMapType.Zone and ns.zones[mapID]
	if zone then
		local within = 0
		for _, spot in ipairs(zone.spots) do
			if spot.skinnable > 0 then
				within = within + 1
			end
		end
		local name = ns.ZoneDisplayName(mapID)
		if ns.skill then
			lines[#lines + 1] = L.panel.zoneAreas:format(name, within, #zone.spots)
		else
			lines[#lines + 1] = L.panel.zoneAreasUnlearned:format(name, #zone.spots)
		end
	end
	return lines
end

-- Opens the settings from a command, with the map they belong to.
function ns.OpenSettings()
	if not panel or not WorldMapFrame then
		return false
	end
	if not WorldMapFrame:IsVisible() then
		WorldMapFrame:Show()
	end
	panel:Show()
	return true
end

-- Builds the button and the settings once the world map is available.
function ns.CreateMapPanel()
	if panel or not WorldMapFrame then
		return
	end
	local map = WorldMapFrame
	local viewport = map.ScrollContainer or map

	-- The round buttons of other add-ons stand in a stack under the map's own pin button. Those
	-- of them that have the library put theirs there through it, and this one joins the stack
	-- when the library is loaded; without it there is none to join, and the button stands where
	-- the stack begins.
	local stack = LibStub and LibStub(STACK, true)
	local button
	if stack and stack.Add then
		button = stack:Add(nil, "Button")
		-- The library has every button in the stack look itself over when the map changes.
		button.Refresh = function() end
	else
		button = CreateFrame("Button", "SkinForeverMapButton", map)
		button.standsAlone = true
		StandAlone(button)
		ns.Script(button, "OnShow", StandAlone)
	end
	button:SetSize(ROUND, ROUND)
	-- Above every pin on the map, as GatherLite keeps its own: the game adds 500 to the level of
	-- a frame it opens a menu from.
	button:SetFrameLevel(math.min(viewport:GetFrameLevel() + 9000, 9200))
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	-- Lit under the mouse as Questie's and RareScanner's are: the shine is added to what is drawn.
	button:SetHighlightTexture(SHINE_ART, "ADD")
	local rim = button:CreateTexture(nil, "OVERLAY")
	rim:SetSize(54, 54)
	rim:SetTexture(RING_ART)
	rim:SetPoint("TOPLEFT", 0, 0)
	local ground = button:CreateTexture(nil, "BACKGROUND")
	ground:SetSize(FACE, FACE)
	ground:SetTexture(GROUND_ART)
	ground:SetPoint("TOPLEFT", FACE_X, FACE_Y)
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetSize(FACE, FACE)
	icon:SetTexture(ns.ButtonIcon())
	icon:SetPoint("TOPLEFT", FACE_X, FACE_Y)
	button.rim, button.ground, button.icon = rim, ground, icon

	-- A left click opens or closes the settings; a right one switches the map icons on or off.
	ns.Script(button, "OnClick", function(_, mouseButton)
		if mouseButton == "RightButton" then
			ns.ToggleMapIcons()
		else
			Toggle()
		end
	end)
	-- Said under the button, as Questie says what its own is for, and named after the add-on.
	ns.Script(button, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_NONE")
		GameTooltip:SetPoint("TOPRIGHT", self, "BOTTOMRIGHT", 0, 0)
		GameTooltip:SetText(L.title, 1, 0.82, 0.4)
		for _, line in ipairs(StatusLines()) do
			GameTooltip:AddLine(line, 0.82, 0.82, 0.82)
		end
		GameTooltip:AddLine(L.panel.toggle, 1, 1, 1, true)
		GameTooltip:AddLine(L.panel.rightClick, 0.82, 0.82, 0.82, true)
		GameTooltip:Show()
	end)
	ns.Script(button, "OnLeave", function(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end)

	local frame = CreateFrame("Frame", "SkinForeverSettings", map, "BackdropTemplate")
	frame:SetSize(WIDTH, HEIGHT)
	-- At the top of the map, right of the column, from where the column begins: the frame the
	-- stack anchors its buttons to, or what shows the map without the stack. Not level with
	-- this add-on's own button, which stands low in the column: less map is below it than the
	-- settings are tall, so the key at their foot lay across the boxes along the map's bottom.
	frame:SetPoint("TOPLEFT", button.relativeFrame or viewport, "TOPLEFT", PANEL_X, PANEL_Y)
	frame:SetFrameStrata("TOOLTIP")
	frame:SetFrameLevel(100)
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	-- Escape closes the settings before it closes the map, as it closes any of the client's windows.
	-- The list takes the frame's name: the client looks a name up, whichever way it keeps the list.
	if UISpecialFrames then
		UISpecialFrames[#UISpecialFrames + 1] = frame:GetName() or frame
	end
	frame:SetBackdrop({
		bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 10,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	frame:SetBackdropColor(0.04, 0.025, 0.01, 0.9)

	local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	title:SetPoint("TOPLEFT", 10, -8)
	title:SetText(C.gold .. L.panel.title)
	-- The template's close button hides its parent; saying so keeps that true on any client.
	frame.close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	frame.close:SetPoint("TOPRIGHT", -2, -2)
	ns.Script(frame.close, "OnClick", function()
		frame:Hide()
	end)

	frame.icons = Checkbox(frame, 7, -26, function(checked)
		ns.db.mapIcons = checked
		ns.db.enabled = checked
		ns.ApplySettings()
	end)
	frame.icons.text:SetText(L.panel.icons)
	frame.onlySkinnable = Checkbox(frame, 7, -48, function(checked)
		ns.db.filter = checked and "skinnable" or "all"
		ns.ApplySettings()
	end)
	frame.onlySkinnable.text:SetText(L.panel.onlySkinnable)

	local routeLabel = Label(frame, 11, -73)
	routeLabel:SetText(C.gold .. L.panel.route)
	frame.routeButton = Button(frame, BUTTON_WIDTH, 20, function()
		ns.SetRouteMode(Next(ROUTE_ORDER, ns.db.routeMode))
	end)
	frame.routeButton:SetPoint("TOPRIGHT", -10, -70)

	frame.leatherLabel = Label(frame, 11, -97)
	frame.leatherLabel:SetText(L.panel.leather)
	frame.leatherButton = Button(frame, BUTTON_WIDTH, 20, function()
		ns.db.routeLeather = Next(LEATHER_ORDER, ns.db.routeLeather)
		ns.UpdateRoute()
		ns.UpdatePanel()
	end)
	frame.leatherButton:SetPoint("TOPRIGHT", -10, -94)
	-- "Where?" looks the chosen leather up: the zones that give it, and the best one's map. With
	-- "Best available" it says where to raise the skill now.
	frame.whereButton = Button(frame, WHERE_WIDTH, 20, function()
		ns.FindLeather(ns.db.routeLeather)
	end)
	frame.whereButton:SetText(L.panel.where)
	frame.whereButton:SetPoint("TOPRIGHT", frame.leatherButton, "TOPLEFT", -4, 0)

	Label(frame, 11, -121):SetText(L.panel.iconSize)
	frame.sizeValue = Value(frame, -121)
	frame.sizeSlider = Slider(frame, -135, ns.ICON_SCALE_MIN, ns.ICON_SCALE_MAX, function(_, value)
		ns.db.iconScale = math.floor(value * 20 + 0.5) / 20
		frame.sizeValue:SetText(Percent(ns.db.iconScale))
		ns.RefreshPinAppearance()
	end)

	Label(frame, 11, -163):SetText(L.panel.opacity)
	frame.opacityValue = Value(frame, -163)
	frame.opacitySlider = Slider(frame, -177, 0.3, 1, function(_, value)
		ns.db.iconAlpha = math.floor(value * 20 + 0.5) / 20
		frame.opacityValue:SetText(Percent(ns.db.iconAlpha))
		ns.RefreshPinAppearance()
	end)

	frame.minimap = Checkbox(frame, 7, -198, function(checked)
		ns.db.minimap = checked
		ns.ApplySettings()
	end)
	frame.minimap.text:SetText(L.panel.minimap)

	frame.zoomedOut = Checkbox(frame, 7, -220, function(checked)
		ns.db.zoomedOut = checked
		ns.ApplySettings()
	end)
	frame.zoomedOut.text:SetText(L.panel.zoomedOut)

	-- What every control does, to the mouse over it.
	Hint(frame.icons, L.panel.hints.icons)
	Hint(frame.onlySkinnable, L.panel.hints.onlySkinnable)
	Hint(frame.routeButton, L.panel.hints.route)
	Hint(frame.leatherButton, L.panel.hints.leather)
	Hint(frame.whereButton, L.panel.hints.where)
	Hint(frame.sizeSlider, L.panel.hints.iconSize)
	Hint(frame.opacitySlider, L.panel.hints.opacity)
	Hint(frame.minimap, L.panel.hints.minimap)
	Hint(frame.zoomedOut, L.panel.hints.zoomedOut)

	-- The key to the ring colours, under the switches: a ring in each colour the icons wear,
	-- with what it stands for, in two columns.
	frame.keyTitle = Label(frame, 11, -KEY_TOP)
	frame.keyTitle:SetText(C.gold .. L.panel.key)
	frame.key = {}
	for index, tier in ipairs(KEY) do
		local column, row = (index - 1) % 2, math.floor((index - 1) / 2)
		local entry = CreateFrame("Frame", nil, frame)
		entry:SetSize(KEY_COLUMN - 2, 16)
		entry:SetPoint("TOPLEFT", 10 + column * KEY_COLUMN, -KEY_ROW - row * 16)
		local swatch = entry:CreateTexture(nil, "ARTWORK")
		swatch:SetTexture(RING)
		swatch:SetSize(12, 12)
		swatch:SetPoint("LEFT", 0, 0)
		local colour = ns.TIER_COLORS[tier]
		swatch:SetVertexColor(colour[1], colour[2], colour[3])
		local text = entry:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		text:SetPoint("LEFT", swatch, "RIGHT", 5, 0)
		text:SetText(L.ringLegend[tier])
		entry.swatch, entry.text = swatch, text
		frame.key[tier] = entry
	end

	frame.openRoute = Button(frame, 232, 22, function()
		local exit = ns.CapitalExits[ns.viewedMapID]
		if exit and WorldMapFrame.SetMapID then
			WorldMapFrame:SetMapID(exit[1])
		end
	end)
	frame.openRoute:SetPoint("BOTTOM", 0, 8)
	frame.openRoute:Hide()

	frame.toggle = button
	panel = frame
	-- The button stays lit while the settings are open, whichever way they close: by it, by
	-- their own cross, or with the map.
	ns.Script(frame, "OnShow", function()
		button:LockHighlight()
		-- The switches' labels are measured now, with the font the client has loaded.
		for _, box in ipairs({ panel.icons, panel.onlySkinnable, panel.minimap, panel.zoomedOut }) do
			box.CoverLabel()
		end
	end)
	ns.Script(frame, "OnHide", function()
		button:UnlockHighlight()
	end)
	-- Nothing is on the map but the button until it is pressed.
	frame:Hide()
	-- Closing the map closes the settings with it, so that the map never comes back with more
	-- on it than the button.
	ns.Hook(WorldMapFrame, "OnHide", function()
		panel:Hide()
	end)
	-- Setting a slider's value runs its own handler, which applies the saved setting to the label.
	frame.sizeSlider:SetValue(ns.db.iconScale)
	frame.opacitySlider:SetValue(ns.db.iconAlpha)
	ns.UpdatePanel()
end

ns.OnMessage("ViewedMapChanged", function()
	ns.UpdatePanel()
	-- A button that stands alone looks each time the map changes for one to stand under.
	if panel and panel.toggle.standsAlone then
		StandAlone(panel.toggle)
	end
end)

ns.OnMessage("SpotsChanged", function()
	ns.UpdatePanel()
end)
