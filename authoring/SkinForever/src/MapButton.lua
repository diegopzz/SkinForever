-- The add-on's button among the round buttons on the map's left edge. A left click opens the
-- add-on's page in the game's options; a right click switches the map icons off and on, and
-- switches the add-on on with them where it was off; Control with a left click points the waypoint
-- at the nearest area of the zone. While the icons are off the button is dimmed. The settings live
-- in that page and nowhere else: nothing more is drawn on the map for them.
local ADDON, ns = ...

local L = ns.L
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

-- What the button says of the character and of the zone on the map: the skill, and how many of
-- that zone's areas lie within it.
local function StatusLines()
	local lines = {}
	lines[1] = ns.skill and L.button.yourSkill:format(ns.skill) or L.noSkill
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
			lines[#lines + 1] = L.button.zoneAreas:format(name, within, #zone.spots)
		else
			lines[#lines + 1] = L.button.zoneAreasUnlearned:format(name, #zone.spots)
		end
	end
	return lines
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

-- The game's own icon for Skinning; nothing where the client names none. The icons on the map
-- wear it too.
function ns.SkinningIcon()
	local path = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(SKINNING)
		or GetSpellTexture and GetSpellTexture(SKINNING)
	if type(path) == "string" and path ~= "" then
		return path
	end
	return nil
end

-- The button's icon: the game's own icon for Skinning; a wolf pelt where the client names none.
function ns.ButtonIcon()
	return ns.SkinningIcon() or PELT
end

-- The face of every icon on the maps and on the minimap, with the share of the texture's side to
-- cut off on every side: the game's own icon of Skinning, its border taken off; the add-on's
-- marker, with its own margin, where the client names none.
function ns.PinFace()
	local icon = ns.SkinningIcon()
	if icon then
		return icon, 0.07
	end
	return "Interface\\AddOns\\" .. ADDON .. "\\assets\\skinning-marker.tga", 0.06
end

-- Builds the button once the world map is available.
function ns.CreateMapButton()
	if ns.mapButton or not WorldMapFrame then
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

	-- A left click opens the add-on's page in the game's options; a right one switches the map
	-- icons on or off.
	ns.Script(button, "OnClick", function(_, mouseButton)
		if mouseButton == "RightButton" then
			ns.ToggleMapIcons()
		elseif IsControlKeyDown and IsControlKeyDown() then
			-- As /skinf waypoint: the nearest area of the zone the character is in.
			ns.WaypointToNearest()
		else
			ns.OpenSettings()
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
		GameTooltip:AddLine(L.button.click, 1, 1, 1, true)
		if ns.db.enabled and ns.db.mapIcons then
			GameTooltip:AddLine(L.button.rightClick, 0.82, 0.82, 0.82, true)
		else
			GameTooltip:AddLine(L.button.off, 1, 0.82, 0.4, true)
		end
		GameTooltip:AddLine(L.button.controlClick, 0.82, 0.82, 0.82, true)
		GameTooltip:Show()
	end)
	ns.Script(button, "OnLeave", function(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end)

	ns.mapButton = button
	ns.RefreshMapButton()
end

-- The button is dimmed while the icons are switched off: the map then shows nothing else of the
-- add-on, and a dimmed button says they are off, not missing.
function ns.RefreshMapButton()
	if ns.mapButton then
		ns.mapButton:SetAlpha(ns.db.enabled and ns.db.mapIcons and 1 or 0.5)
	end
end

ns.OnMessage("SpotsChanged", ns.RefreshMapButton)

ns.OnMessage("ViewedMapChanged", function()
	-- A button that stands alone looks each time the map changes for one to stand under.
	if ns.mapButton and ns.mapButton.standsAlone then
		StandAlone(ns.mapButton)
	end
end)
