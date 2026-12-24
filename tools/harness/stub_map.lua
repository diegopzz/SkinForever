-- The map half of the fake client: a world map frame that treats data providers the way the
-- client's map canvas does (so the real map library can be exercised), the minimap, the tooltip,
-- and the controls the tests use.
local W = WOW_STUB.world
UIParent = CreateFrame("Frame", "UIParent")

-- The world itself, which owns the tooltip of whatever the mouse is over in it.
WorldFrame = CreateFrame("Frame", "WorldFrame", UIParent)
local map = CreateFrame("Frame", "WorldMapFrame", UIParent)
map.providers, map.pinPools, map.pins = {}, {}, {}
map.cursorX, map.cursorY = 0.5, 0.5
map.ScrollContainer = CreateFrame("Frame", nil, map)
map.ScrollContainer:SetSize(1000, 750)
local canvas = CreateFrame("Frame", nil, map.ScrollContainer)
map.ScrollContainer.Child = canvas
canvas:SetSize(1002, 668)

function map:GetCanvas() return canvas end
function map:GetCanvasScale() return W.mapScale or 1 end
function map:GetMapID() return self.mapID end
function map:GetNormalizedCursorPosition() return self.cursorX, self.cursorY end
function map:AddDataProvider(provider) tinsert(self.providers, provider) end
-- The map's canvas container, a frame of its own as in the client: the round buttons of
-- add-ons are stacked from its top left corner.
map.CanvasContainer = CreateFrame("Frame", nil, map)
function map.CanvasContainer:GetCurrentLayerIndex() return 0 end
function map:GetCanvasContainer() return self.CanvasContainer end
function map:AddMaskableTexture() end
function map:RefreshProviders()
	for _, provider in ipairs(self.providers) do
		provider:RefreshAllData()
	end
end
-- The client keeps a frame pool for each pin template, and what is on the map is enumerated from
-- the pool's frames that are out, as a set: one released while they are enumerated is no longer
-- come to, and all the others still are. `pins` keeps them in the order they were put on the map.
map.active = {}
function map:EnumeratePinsByTemplate(template)
	return pairs(self.active[template] or {})
end
function map:AcquirePin(template, icon, x, y, frameLevelType)
	local pin = self.pinPools[template]:Acquire()
	pin.template, pin.owningMap = template, self
	if not pin.loaded then
		pin:OnLoad()
		pin.loaded = true
	end
	pin:OnAcquired(icon, x, y, frameLevelType)
	tinsert(self.pins, pin)
	self.active[template] = self.active[template] or {}
	self.active[template][pin] = true
	return pin
end
function map:RemovePin(pin)
	for index = 1, #self.pins do
		if self.pins[index] == pin then
			tremove(self.pins, index)
			break
		end
	end
	if self.active[pin.template] then
		self.active[pin.template][pin] = nil
	end
	pin.pool:Release(pin)
end
function map:RemoveAllPinsByTemplate(template)
	for index = #self.pins, 1, -1 do
		if self.pins[index].template == template then
			self:RemovePin(self.pins[index])
		end
	end
end
function map:OnMapChanged() end
function map:SetMapID(mapID)
	self.mapID = mapID
	self:RefreshProviders()
	self:OnMapChanged()
end
-- Opening the map makes the canvas ask its providers for their pins, as the client does, on
-- top of what showing any frame does: its own show script, and those of the frames under it.
function map:Show()
	getmetatable(self).Show(self)
	self:RefreshProviders()
end
map:Hide()

-- A frame pool like the client's: a released frame is hidden and handed out again, shown.
function CreateFramePool()
	local pool = { free = {} }
	function pool:Acquire()
		local frame = tremove(self.free) or self.createFunc()
		frame.pool = self
		frame:Show()
		return frame
	end
	function pool:Release(frame)
		self.resetFunc(self, frame)
		frame:Hide()
		tinsert(self.free, frame)
	end
	return pool
end
MapCanvasDataProviderMixin = { GetMap = function() return map end }
MapCanvasPinMixin = {
	UseFrameLevelType = function() end,
	SetScalingLimits = function() end,
	SetPosition = function(self, x, y) self.nx, self.ny = x, y end,
}

Minimap = CreateFrame("Frame", "Minimap", UIParent)
Minimap:SetSize(140, 140)
function Minimap:GetZoom() return self.zoom or 0 end
function Minimap:SetZoom(zoom) self.zoom = zoom end
-- The modern client states the minimap's reach itself; the pin library then skips its zoom trick.
C_Minimap = { GetViewRadius = function() return 233.333 end }

local tooltip = CreateFrame("Frame", "GameTooltip", UIParent)
tooltip.lines = {}
function tooltip:AddLine(text, _, _, _, _, wrap) self.lines[#self.lines + 1] = { text, wrap = wrap } end
function tooltip:AddDoubleLine(left, right) self.lines[#self.lines + 1] = { left, right } end
function tooltip:SetText(text, _, _, _, _, wrap) self.lines = { { text, wrap = wrap } } end
function tooltip:SetOwner(owner, anchor) self.owner, self.anchor, self.lines = owner, anchor, {} end
function tooltip:IsOwned(owner) return self.owner == owner end
function tooltip:GetUnit() return nil, self.unit end
-- The first line of the game's tooltip: what the client writes there names the node under the mouse.
GameTooltipTextLeft1 = tooltip:CreateFontString("GameTooltipTextLeft1")
function tooltip:ClearLines() self.lines = {} end

TooltipDataProcessor = { AddTooltipPostCall = function(kind, handler)
	WOW_STUB.tooltipPostCalls = WOW_STUB.tooltipPostCalls or {}
	tinsert(WOW_STUB.tooltipPostCalls, handler)
end }

-- Controls for the tests.
function WOW_STUB.Fire(event, ...)
	local frames, count = WOW_STUB.events[event], 0
	for frame in pairs(frames or {}) do
		local handler = frame:GetScript("OnEvent")
		if handler then
			handler(frame, event, ...)
			count = count + 1
		end
	end
	return count
end

function WOW_STUB.Tick(seconds, steps)
	steps = steps or 1
	local delta = seconds / steps
	for _ = 1, steps do
		WOW_STUB.clock = WOW_STUB.clock + delta
		WOW_STUB.RunTimers()
		for _, frame in ipairs(WOW_STUB.frames) do
			local handler = frame:GetScript("OnUpdate")
			if handler and frame:IsVisible() then
				handler(frame, delta)
			end
		end
	end
end

-- Timers, as the client's C_Timer.After queues them.
WOW_STUB.timers = {}
C_Timer = { After = function(delay, func)
	tinsert(WOW_STUB.timers, { at = WOW_STUB.clock + delay, func = func })
end }
function WOW_STUB.RunTimers()
	local queued, now = WOW_STUB.timers, WOW_STUB.clock
	WOW_STUB.timers = {}
	for _, timer in ipairs(queued) do
		if timer.at <= now then
			timer.func()
		else
			tinsert(WOW_STUB.timers, timer)
		end
	end
end

-- The Escape key, as far as the client's list of windows goes: the last listed that is shown is
-- hidden, looked up by name where the list has a name.
function WOW_STUB.Escape()
	for index = #UISpecialFrames, 1, -1 do
		local entry = UISpecialFrames[index]
		local frame = type(entry) == "string" and _G[entry] or entry
		if frame and frame:IsShown() then
			frame:Hide()
			return frame
		end
	end
end

function WOW_STUB.Run(frame, script, ...)
	local handler = frame:GetScript(script)
	if not handler then
		error("no " .. tostring(script) .. " script on " .. tostring(frame.name or frame.kind))
	end
	return handler(frame, ...)
end

function WOW_STUB.Slash(message)
	SlashCmdList[WOW_STUB.addon:upper()](message)
end

function WOW_STUB.Zone(mapID, x, y)
	W.player.mapID, W.player.x, W.player.y = mapID, x, y
	WOW_STUB.Fire("ZONE_CHANGED_NEW_AREA")
end

-- The add-on's icon frames currently placed on the map canvas, in map order.
function WOW_STUB.MapIcons()
	local icons = {}
	for _, pin in ipairs(map.pins) do
		if pin.template == "HereBeDragonsPinsTemplate" and pin.icon then
			icons[#icons + 1] = pin.icon
		end
	end
	return icons
end

-- Where the map library has the frame of an add-on's, in the coordinates of the map on screen;
-- nothing when it is not on the map.
function WOW_STUB.Placed(icon)
	for _, pin in ipairs(map.pins) do
		if pin.template == "HereBeDragonsPinsTemplate" and pin.icon == icon then
			return pin.nx, pin.ny
		end
	end
end
