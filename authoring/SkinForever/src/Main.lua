-- Start-up, and the wiring between the game's events and the rest of the add-on.
local ADDON, ns = ...

local L = ns.L

-- The zone shown in the world map, or nil while the map is closed.
function ns.GetViewedMapID()
	if not WorldMapFrame or not WorldMapFrame:IsVisible() then
		return nil
	end
	if WorldMapFrame.GetMapID then
		return WorldMapFrame:GetMapID()
	end
	return WorldMapFrame.mapID
end

local function CheckViewedMap()
	local mapID = ns.GetViewedMapID()
	if mapID ~= ns.viewedMapID then
		ns.viewedMapID = mapID
		ns.SendMessage("ViewedMapChanged", mapID)
	end
end
ns.CheckViewedMap = CheckViewedMap

local function CheckPlayerZone()
	local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
	if mapID ~= ns.playerMapID then
		ns.playerMapID = mapID
		ns.SendMessage("PlayerZoneChanged", mapID)
	end
end
ns.CheckPlayerZone = CheckPlayerZone

-- Re-judges every spot against the current skill and settings, then redraws everything.
function ns.ApplySettings()
	ns.EvaluateSpots()
	ns.SendMessage("SpotsChanged")
end

local function OnSkillChanged()
	-- Both events can report one gain. Rebuild only for a change in this profession.
	if ns.db and ns.GetSkinningSkill() ~= ns.skill then
		ns.ApplySettings()
	end
end

-- The original Skinning Forever saves its discoveries under this global. When it is installed
-- next to this add-on, its finds are carried over once, keyed the same way, so none are lost.
local function ImportLegacyDiscoveries()
	local legacy = rawget(_G, "PelteriaPorZonaDB")
	local records = type(legacy) == "table" and type(legacy.discoveries) == "table" and legacy.discoveries or {}
	local imported = 0
	for key, record in pairs(records) do
		if type(record) == "table" and not ns.db.discoveries[key] then
			local find = {
				key = key, id = record.id, name = record.name, level = tonumber(record.levels),
				mapID = record.mapID, x = record.x, y = record.y, at = time(),
			}
			if ns.ValidDiscovery(find) then
				ns.db.discoveries[key] = find
				imported = imported + 1
			end
		end
	end
	return imported
end

local function Start()
	ns.unresolvedZones = ns.ResolveZones()
	local imported = ImportLegacyDiscoveries()
	ns.LoadDiscoveries()
	ns.EvaluateSpots()
	CheckPlayerZone()
	if WorldMapFrame and hooksecurefunc and WorldMapFrame.OnMapChanged then
		hooksecurefunc(WorldMapFrame, "OnMapChanged", ns.Guard("OnMapChanged", CheckViewedMap))
	end
	ns.CreateMapButton()
	ns.SetupCreatureTooltips()
	CheckViewedMap()

	local zones, spots = 0, 0
	for _, zone in pairs(ns.zones) do
		zones = zones + 1
		spots = spots + #zone.spots
	end
	ns.Print(L.loaded:format(ns.version, spots, zones))
	if ns.freshInstall then
		ns.Print(L.firstRun)
	end
	-- The map stays empty while the add-on's own switches are off, so that is said where it is seen.
	if not (ns.db.enabled and ns.db.mapIcons) then
		ns.Print(L.switchedOff)
	end
	-- The client learns an item's name only when an add-on asks, and answers in the character's
	-- language: asked once, a search by name finds an item from then on.
	if C_Timer and C_Timer.After and ns.AskItemNames then
		C_Timer.After(5, ns.Guard("item names", ns.AskItemNames))
	end
	if #ns.unresolvedZones > 0 then
		ns.Print(L.zonesUnresolved:format(table.concat(ns.unresolvedZones, ", ")))
	end
	if imported > 0 then
		ns.Print(L.chat.imported:format(imported))
	end
	if not ns.Pins then
		ns.Print(L.noLibrary)
	end
	-- Said once to a character that has used an earlier version, so that what is new is found.
	if ns.db.seenVersion and ns.db.seenVersion ~= ns.version then
		ns.Print(L.updated:format(ns.version))
	end
	ns.db.seenVersion = ns.version
	-- Last: whether a trainer has a rank of Skinning to teach the character now.
	ns.CheckTraining()
end

ns.On("PLAYER_LOGIN", Start)
ns.On("SKILL_LINES_CHANGED", OnSkillChanged)
ns.On("CHAT_MSG_SKILL", OnSkillChanged)
ns.On("ZONE_CHANGED_NEW_AREA", CheckPlayerZone)
ns.On("PLAYER_ENTERING_WORLD", CheckPlayerZone)

-- The map's own "changed" hook is the prompt signal; this catches any change it might miss.
ns.Script(ns.frame, "OnUpdate", function()
	-- Record the close too, so reopening the same zone starts its route watcher again.
	CheckViewedMap()
end)

local HBD = LibStub and LibStub("HereBeDragons-2.0", true)
if HBD then
	-- The dot form registers under ns.frame, the way the pins library registers under itself.
	HBD.RegisterCallback(ns.frame, "PlayerZoneChanged", CheckPlayerZone)
end

-- A zone's name in chat is a link, "skinf:zone:<map>": clicking it opens that zone's map. The
-- client asks first the handlers add-ons have registered for the first word of a link, where it
-- has LinkUtil (on Forever, Questie registers its own links so), and it calls SetItemRef for
-- every link on every client (on Forever, RareScanner and AtlasLoot still hook it). Both are
-- taken. The handler says the link is seen to, so the client shows nothing more for it.
local function FollowLink(link)
	local mapID = type(link) == "string" and link:match("^skinf:zone:(%d+)$")
	if mapID then
		ns.OpenZone(tonumber(mapID))
	end
	return mapID ~= nil
end

function ns.WireLinks()
	if LinkUtil and LinkUtil.RegisterLinkHandler and LinkProcessorResponse then
		-- Kept as it is when the link is followed, not looked up then.
		local response = LinkProcessorResponse
		LinkUtil.RegisterLinkHandler("skinf", function(link)
			if FollowLink(link) then
				return response.Handled
			end
			return response.Unhandled
		end)
	end
	if hooksecurefunc and SetItemRef then
		pcall(hooksecurefunc, "SetItemRef", FollowLink)
	end
end

ns.WireLinks()
