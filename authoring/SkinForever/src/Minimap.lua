-- Icons on the minimap for the spots of the zone the character is standing in.
local ADDON, ns = ...

local active, pool = {}, {}
-- The marker as large as the size setting has it, as on the zone maps; the ring round it is six
-- pixels larger at every size.
local function ApplySize(pin)
	pin:SetSize(ns.IconSize(), ns.IconSize())
end
local RING = "Interface\\AddOns\\" .. ADDON .. "\\assets\\tier-ring.tga"

local function CreatePin()
	local pin = CreateFrame("Button", nil, Minimap)
	ApplySize(pin)
	pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")

	pin.ring = pin:CreateTexture(nil, "ARTWORK")
	pin.ring:SetTexture(RING)
	pin.ring:SetPoint("TOPLEFT", -3, 3)
	pin.ring:SetPoint("BOTTOMRIGHT", 3, -3)
	pin.icon = pin:CreateTexture(nil, "OVERLAY")
	-- The same face as on the maps: the game's own icon of Skinning.
	local face, inset = ns.PinFace()
	pin.icon:SetTexture(face)
	pin.icon:SetTexCoord(inset, 1 - inset, inset, 1 - inset)
	pin.icon:SetAllPoints(pin)

	ns.Script(pin, "OnEnter", function(self)
		if self.spot then
			ns.ShowSpotTooltip(self, self.spot, "ANCHOR_LEFT")
		end
	end)
	ns.Script(pin, "OnLeave", function(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end)
	ns.Script(pin, "OnClick", function(self, button)
		if not self.spot then
			return
		end
		if button == "LeftButton" then
			ns.ShowDetails(self.spot)
		elseif button == "RightButton" and IsShiftKeyDown and IsShiftKeyDown() then
			-- As on the map's own icons: the place, ready to be said in chat.
			ns.ShareSpot(self.spot)
		else
			ns.SetWaypoint(self.spot)
		end
	end)
	return pin
end

-- Registers the spots of the player's zone; the map library places them while the player moves.
function ns.RefreshMinimapPins()
	if not ns.Pins then
		return
	end
	for index = #active, 1, -1 do
		local pin = active[index]
		ns.Pins:RemoveMinimapIcon(ADDON, pin)
		pin.spot = nil
		pin:Hide()
		pool[#pool + 1] = pin
		active[index] = nil
	end
	local mapID = ns.playerMapID
	local zone = mapID and ns.zones[mapID]
	-- The icons switched off, nothing is on the minimap either, whatever its own switch says.
	if not (zone and ns.db.enabled and ns.db.mapIcons and ns.db.minimap) then
		return
	end
	for _, spot in ipairs(zone.spots) do
		if spot.shown then
			local pin = pool[#pool]
			if pin then
				pool[#pool] = nil
			else
				pin = CreatePin()
			end
			pin.spot = spot
			ApplySize(pin)
			-- As on the map: the opacity setting, and a place entirely above the skill dimmer.
			pin:SetAlpha(spot.ring == "locked" and ns.db.iconAlpha * 0.55 or ns.db.iconAlpha)
			local colour = ns.TIER_COLORS[spot.ring] or ns.TIER_COLORS.unknown
			pin.ring:SetVertexColor(colour[1], colour[2], colour[3])
			if ns.Pins:AddMinimapIconMap(ADDON, pin, zone.mapID, spot.x, spot.y, false, false) then
				active[#active + 1] = pin
			else
				pin.spot = nil
				pin:Hide()
				pool[#pool + 1] = pin
			end
		end
	end
end

-- Applies the size and the opacity settings to the icons already on the minimap.
function ns.RefreshMinimapAppearance()
	for index = 1, #active do
		local pin = active[index]
		ApplySize(pin)
		pin:SetAlpha(pin.spot.ring == "locked" and ns.db.iconAlpha * 0.55 or ns.db.iconAlpha)
	end
end

ns.OnMessage("PlayerZoneChanged", function()
	ns.RefreshMinimapPins()
end)

ns.OnMessage("SpotsChanged", function()
	ns.RefreshMinimapPins()
end)
