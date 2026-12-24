-- A stand-in for the client's frame API: just enough behaviour for the add-on and the map
-- library to load and run, and for tests to fire scripts and inspect what was created.
WOW_STUB = { frames = {}, events = {}, chat = {}, clock = 0, log = {}, addon = ADDON }

local Region = {}
Region.__index = Region

local function new(kind, name, parent)
	local object = setmetatable({
		kind = kind, name = name, parent = parent, shown = true, scripts = {},
		regions = {}, points = {}, alpha = 1, scale = 1, width = 0, height = 0,
		strata = "MEDIUM", level = 0, enabled = true, vertexColor = { 1, 1, 1, 1 },
	}, Region)
	WOW_STUB.frames[#WOW_STUB.frames + 1] = object
	if name then
		_G[name] = object
	end
	return object
end
WOW_STUB.NewRegion = new

function CreateFrame(kind, name, parent, template)
	local frame = new(kind, name, parent)
	frame.template = template
	return frame
end

function Region:SetSize(width, height) self.width, self.height = width, height end
function Region:GetSize() return self.width, self.height end
function Region:SetWidth(width) self.width = width end
function Region:SetHeight(height) self.height = height end
function Region:GetWidth()
	return self.width ~= 0 and self.width or self.allPoints and self.allPoints:GetWidth() or 0
end
function Region:GetHeight()
	return self.height ~= 0 and self.height or self.allPoints and self.allPoints:GetHeight() or 0
end
-- Where a point of a region is anchored, from what it was told, as the client takes it: a point
-- on its own, the same point of the frame's parent with no offset; a point and two offsets; a
-- point, the region it is anchored to and two offsets, from that region's point of the same
-- name; or a point, the region, a point of that region, and the two offsets. Anything else the
-- client refuses.
local function anchor(point, relativeTo, relativePoint, x, y)
	if type(point) ~= "string" then
		error("SetPoint: the first argument is a point, such as TOPLEFT", 3)
	end
	if relativeTo == nil then
		return { point, nil, point, 0, 0 }
	end
	if type(relativeTo) == "number" and type(relativePoint) == "number" then
		return { point, nil, point, relativeTo, relativePoint }
	end
	if type(relativeTo) ~= "table" then
		error("SetPoint: a point and two offsets; or a point, a region and two offsets; or a point, a region, its point and two offsets", 3)
	end
	if type(relativePoint) == "number" then
		x, y, relativePoint = relativePoint, x, point
	elseif type(relativePoint) ~= "string" then
		error("SetPoint: after the region comes its point, or two offsets", 3)
	end
	if x == nil and y == nil then
		x, y = 0, 0
	end
	if type(x) ~= "number" or type(y) ~= "number" then
		error("SetPoint: the offsets are numbers", 3)
	end
	return { point, relativeTo, relativePoint, x, y }
end

function Region:SetPoint(point, relativeTo, relativePoint, x, y)
	-- Anchored to no region, a point belongs to the frame's parent, and that is what
	-- GetPoint reports, as in the client.
	local at = anchor(point, relativeTo, relativePoint, x, y)
	at[2] = at[2] or self.parent
	self.points[#self.points + 1] = at
end
function Region:ClearAllPoints() self.points = {} end
function Region:GetPoint(index)
	local point = self.points[index]
	if point then
		return point[1], point[2], point[3], point[4], point[5]
	end
end
function Region:GetNumPoints() return #self.points end
function Region:SetAllPoints(region) self.allPoints = region end
function Region:SetParent(parent) self.parent = parent end
function Region:GetParent() return self.parent end
-- Frames with a show or a hide script. The client runs those scripts when a frame becomes
-- visible and when it stops being visible, which showing or hiding a parent frame also does.
local watched = {}

local function Watch(self, script)
	if script == "OnShow" or script == "OnHide" then
		watched[self] = true
	end
end

function Region:SetScript(script, handler)
	self.scripts[script] = handler
	Watch(self, script)
end
function Region:GetScript(script) return self.scripts[script] end
function Region:GetName() return self.name end
-- The width of a font string's text. The real client measures it with the font; six pixels a
-- letter is enough to tell whether one thing clears another.
function Region:GetStringWidth() return #(self.text or "") * 6 end
-- How far in from a frame's four edges the mouse counts as over it. A negative one reaches out.
function Region:SetHitRectInsets(left, right, top, bottom) self.hitInsets = { left, right, top, bottom } end
function Region:HookScript(script, hook)
	local original = self.scripts[script]
	self.scripts[script] = function(...)
		if original then
			original(...)
		end
		hook(...)
	end
	Watch(self, script)
end

-- Is `other` a frame underneath `frame`?
local function underneath(frame, other)
	local node = other.parent
	while node do
		if node == frame then
			return true
		end
		node = node.parent
	end
	return false
end

-- Is `other` shown, counting only the frames between it and `frame`? The parent above is the
-- one changing, so it is left out: the answer says whether `other` was visible before that change.
local function shownThrough(other, frame)
	local node = other
	while node ~= frame do
		if not node.shown then
			return false
		end
		node = node.parent
	end
	return true
end

-- Runs `script` on every frame underneath `frame` that has it and that the change has reached.
local function runUnderneath(frame, script)
	-- Collected first: a handler may give a script to another frame, and a table cannot take a
	-- new key while it is being traversed.
	local found = {}
	for other in pairs(watched) do
		if other ~= frame and underneath(frame, other) then
			found[#found + 1] = other
		end
	end
	for _, other in ipairs(found) do
		local handler = other.scripts[script]
		if handler and shownThrough(other, frame) then
			handler(other)
		end
	end
end

-- The scripts run only when the frame really changes. OnShow waits until the frame is visible
-- through its parents: one that is shown already, or that is under a hidden parent, is shown by
-- Show and says nothing yet. OnHide does not wait: a frame that is shown is hidden by Hide
-- whatever its parents are, and is told so; only what was visible through them is told when a
-- frame above it is hidden.
function Region:Show()
	if self.shown then
		return
	end
	self.shown = true
	if self:IsVisible() then
		local handler = self.scripts.OnShow
		if handler then
			handler(self)
		end
		runUnderneath(self, "OnShow")
	end
end
function Region:Hide()
	if not self.shown then
		return
	end
	self.shown = false
	local handler = self.scripts.OnHide
	if handler then
		handler(self)
	end
	runUnderneath(self, "OnHide")
end
function Region:SetShown(shown)
	if shown then
		self:Show()
	else
		self:Hide()
	end
end

function Region:IsShown() return self.shown end
function Region:IsVisible()
	local node = self
	while node do
		if not node.shown then
			return false
		end
		node = node.parent
	end
	return true
end
function Region:SetAlpha(alpha) self.alpha = alpha end
function Region:GetAlpha() return self.alpha end
function Region:SetScale(scale) self.scale = scale end
function Region:GetScale() return self.scale end
function Region:GetEffectiveScale()
	local scale, node = self.scale, self.parent
	while node do
		scale = scale * node.scale
		node = node.parent
	end
	return scale
end
function Region:RegisterEvent(event)
	WOW_STUB.events[event] = WOW_STUB.events[event] or {}
	WOW_STUB.events[event][self] = true
end
function Region:UnregisterEvent(event)
	if WOW_STUB.events[event] then
		WOW_STUB.events[event][self] = nil
	end
end
function Region:UnregisterAllEvents()
	for _, frames in pairs(WOW_STUB.events) do
		frames[self] = nil
	end
end
function Region:IsEventRegistered(event)
	return WOW_STUB.events[event] ~= nil and WOW_STUB.events[event][self] == true
end

-- Textures, font strings and lines record what they are told, so tests can read it back.
function Region:SetText(text) self.text = text end
function Region:GetText() return self.text end
function Region:SetTextColor(r, g, b, a) self.textColor = { r, g, b, a } end
function Region:SetJustifyH(justify) self.justifyH = justify end
function Region:SetJustifyV(justify) self.justifyV = justify end
function Region:SetWordWrap(wrap) self.wordWrap = wrap end
function Region:SetTexture(texture) self.texture = texture end
function Region:SetHighlightTexture(texture, mode) self.highlightTexture, self.highlightMode = texture, mode end
function Region:GetHighlightTexture() return self.highlightTexture end
-- A locked highlight shows without the mouse over the button, as on a pressed one.
function Region:LockHighlight() self.locked = true end
function Region:UnlockHighlight() self.locked = false end
function Region:GetTexture() return self.texture end
function Region:SetVertexColor(r, g, b, a) self.vertexColor = { r, g, b, a or 1 } end
function Region:GetVertexColor() local c = self.vertexColor; return c[1], c[2], c[3], c[4] end
function Region:SetTexCoord(...) self.texCoord = { ... } end
function Region:SetColorTexture(r, g, b, a) self.texture = "color"; self.vertexColor = { r, g, b, a or 1 } end
function Region:SetDrawLayer(layer) self.drawLayer = layer end
function Region:SetSnapToPixelGrid() end
function Region:SetTexelSnappingBias() end
-- The two ends of a line, as the client takes them (SimpleLine in its API documentation): the
-- point of the frame the end is tied to and two offsets; or with no frame, two offsets from the
-- line's own frame. A line has no point of its own, as a region has with SetPoint: a fifth
-- argument here is an error in the game, and so it is in the stand-in.
local function lineEnd(self, point, relativeTo, offsetX, offsetY)
	if type(point) ~= "string" then
		error("the end of a line: the first argument is a point, such as CENTER", 3)
	end
	if type(relativeTo) == "number" and type(offsetX) == "number" then
		return { point, self.parent, relativeTo, offsetX }
	end
	if type(relativeTo) == "table" and type(offsetX) == "number" and type(offsetY) == "number" then
		return { point, relativeTo, offsetX, offsetY }
	end
	error("the end of a line: a point and two offsets; or a point, a frame and two offsets", 3)
end
function Region:SetStartPoint(...) self.startPoint = lineEnd(self, ...) end
function Region:SetEndPoint(...) self.endPoint = lineEnd(self, ...) end
function Region:SetThickness(thickness) self.thickness = thickness end
-- A frame that cuts off what is under it past its own edges.
function Region:SetClipsChildren(clips) self.clipsChildren = clips end

function Region:CreateTexture(name)
	local texture = new("Texture", name, self)
	texture.shown = true
	self.regions[#self.regions + 1] = texture
	return texture
end
function Region:CreateFontString(name)
	local text = new("FontString", name, self)
	self.regions[#self.regions + 1] = text
	return text
end
function Region:CreateLine(name)
	local line = new("Line", name, self)
	self.regions[#self.regions + 1] = line
	return line
end
function Region:SetFrameStrata(strata) self.strata = strata end
function Region:GetFrameStrata() return self.strata end
function Region:SetFrameLevel(level) self.level = level end
function Region:GetFrameLevel() return self.level end
function Region:SetToplevel() end
function Region:SetClampedToScreen() end
function Region:EnableMouse(enabled) self.mouseEnabled = enabled end
function Region:SetMouseClickEnabled() end
function Region:SetMouseMotionEnabled() end
function Region:RegisterForClicks(...) self.clicks = { ... } end
function Region:SetMovable() end
function Region:RegisterForDrag() end
function Region:StartMoving() self.moving = true end
function Region:StopMovingOrSizing() self.moving = false end
function Region:SetBackdrop(backdrop) self.backdrop = backdrop end
function Region:SetBackdropColor(...) self.backdropColor = { ... } end
function Region:SetBackdropBorderColor(...) self.backdropBorderColor = { ... } end
function Region:SetChecked(checked) self.checked = checked end
-- An edit box: what it is told about its text, and whether it has the keyboard.
function Region:SetTextInsets(...) self.textInsets = { ... } end
function Region:SetMaxLetters(count) self.maxLetters = count end
function Region:SetAutoFocus(auto) self.autoFocus = auto end
function Region:SetFontObject(font) self.fontObject = font end
function Region:ClearFocus() self.focused = false end
function Region:SetFocus() self.focused = true end
function Region:HasFocus() return self.focused == true end
function Region:GetChecked() return self.checked end
function Region:SetEnabled(enabled) self.enabled = enabled end
function Region:IsEnabled() return self.enabled end
function Region:SetMinMaxValues(low, high) self.min, self.max = low, high end
function Region:SetValueStep(step) self.valueStep = step end
function Region:SetObeyStepOnDrag() end
function Region:SetValue(value)
	self.value = value
	local handler = self:GetScript("OnValueChanged")
	if handler then
		handler(self, value)
	end
end
function Region:GetValue() return self.value end
function Region:SetDisplayInfo(display) self.displayInfo = display end
function Region:SetScrollChild(child) self.scrollChild = child end
function Region:SetVerticalScroll(scroll) self.verticalScroll = scroll end
function Region:GetVerticalScroll() return self.verticalScroll or 0 end
function Region:GetHorizontalScroll() return self.horizontalScroll or 0 end
function Region:GetCenter() return 0, 0 end
function Region:GetLeft() return 0 end
-- The stand-in lays nothing out: a frame's right edge is what a scenario says it is
-- (its `right`) and unknown otherwise, as for a frame that was never shown; and the screen
-- is 1920 wide unless a scenario says otherwise.
function Region:GetRight() return self.right end
function GetScreenWidth() return WOW_STUB.screenWidth or 1920 end
function Region:GetBottom() return 0 end
function Region:GetTop() return 0 end
function Region:GetRect() return 0, 0, 0, 0 end
function Region:GetChildren() return ipairs(self.childFrames or {}) end
function Region:IsObjectOwnedByUs() return true end
