-- The add-on's page among the game's own options (Options, then Add-ons), built as other
-- add-ons' pages are, with the client's settings window: to every setting a checkbox, a slider or
-- a dropdown of the client's own, which says what it does while the mouse is over it. That page
-- is where /skinf and the button on the map open. Nothing is drawn on the map for it.
local ADDON, ns = ...

local L = ns.L

local ROUTES = { "off", "skill", "leather" }
local LEATHERS = { "auto", "light", "medium", "heavy", "thick", "rugged" }
local ALPHA_MIN = 0.3
-- How the client knows each setting: a name of the add-on's own, as no other add-on's can be
-- the same, for the client keeps every setting of every add-on in one list.
local OPTION = {
	mapIcons = "SkinForever.mapIcons",
	filter = "SkinForever.filter",
	iconScale = "SkinForever.iconScale",
	iconAlpha = "SkinForever.iconAlpha",
	minimap = "SkinForever.minimap",
	zoomedOut = "SkinForever.zoomedOut",
	routeMode = "SkinForever.routeMode",
	routeLeather = "SkinForever.routeLeather",
	announce = "SkinForever.announce",
}
ns.OPTION = OPTION

-- What the page needs of the client's window. A client with any of them missing gets no page;
-- /skinf then says so, and lists the commands.
local NEEDED = {
	"RegisterVerticalLayoutCategory", "RegisterProxySetting", "RegisterAddOnCategory", "CreateCheckbox",
	"CreateSlider", "CreateSliderOptions", "CreateDropdown", "CreateControlTextContainer", "OpenToCategory",
}
local page -- the number the client knows the page by

local function Available()
	if type(Settings) ~= "table" then
		return false
	end
	for _, name in ipairs(NEEDED) do
		if type(Settings[name]) ~= "function" then
			return false
		end
	end
	return true
end

-- The two sliders save in steps of 0.05, so that what is saved is 0.85 and not 0.8500000000000001,
-- and show it as a percentage.
local function Stepped(value)
	return math.floor(value * 20 + 0.5) / 20
end

local function Percent(value)
	return math.floor(value * 100 + 0.5) .. "%"
end

-- One setting, declared to the client: how it is read, how it is written, and what its default
-- is, which the client's own "reset to default" puts back.
local function Declare(category, key, kind, label, default, read, write)
	return Settings.RegisterProxySetting(category, OPTION[key], kind, label, default, read, write)
end

-- A heading in the list, as the client's own pages have between their parts.
local function Heading(layout, text)
	if CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
	end
end

-- The choices of a dropdown, as the client asks for them each time its list opens: what is
-- saved and the word shown for it. The row itself says what they mean.
local function Choices(order, words)
	local container = Settings.CreateControlTextContainer()
	for _, key in ipairs(order) do
		container:Add(key, words[key])
	end
	return container:GetData()
end

-- The page with all its settings. Nothing of it is written before the saved settings are in:
-- the client asks each setting for its value whenever the page is shown.
local function Build()
	local O = L.options
	local category, layout = Settings.RegisterVerticalLayoutCategory(L.title)
	local VarType = Settings.VarType

	local function Checkbox(key, label, tooltip, default, read, write)
		Settings.CreateCheckbox(category, Declare(category, key, VarType.Boolean, label, default, read, write), tooltip)
	end
	local function Slider(key, label, tooltip, low, high, read, write)
		local options = Settings.CreateSliderOptions(low, high, 0.05)
		-- The value beside the slider, as the client's own sliders show theirs. The formatter is
		-- the client's own way of writing a value there; where it is not there, the number stands.
		if MinimalSliderWithSteppersMixin then
			options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, Percent)
		end
		Settings.CreateSlider(category, Declare(category, key, VarType.Number, label, ns.defaults[key], read, write), options, tooltip)
	end
	local function Dropdown(key, label, tooltip, order, words, read, write)
		Settings.CreateDropdown(category, Declare(category, key, VarType.String, label, ns.defaults[key], read, write), function()
			return Choices(order, words)
		end, tooltip)
	end

	Heading(layout, O.map)
	Checkbox("mapIcons", O.icons, O.hints.icons, ns.defaults.mapIcons, function()
		return ns.db.mapIcons and ns.db.enabled
	end, function(value)
		-- Both switches together: nothing is drawn on the map or on the minimap. The commands
		-- keep them apart, /skinf hide for all of it and /skinf map for the map alone.
		ns.db.mapIcons, ns.db.enabled = value, value
		ns.ApplySettings()
	end)
	Checkbox("filter", O.onlySkinnable, O.hints.onlySkinnable, ns.defaults.filter == "skinnable", function()
		return ns.db.filter == "skinnable"
	end, function(value)
		ns.db.filter = value and "skinnable" or "all"
		ns.ApplySettings()
	end)
	Slider("iconScale", O.iconSize, O.hints.iconSize, ns.ICON_SCALE_MIN, ns.ICON_SCALE_MAX, function()
		return ns.db.iconScale
	end, function(value)
		ns.db.iconScale = Stepped(value)
		ns.RefreshPinAppearance()
	end)
	Slider("iconAlpha", O.opacity, O.hints.opacity, ALPHA_MIN, 1, function()
		return ns.db.iconAlpha
	end, function(value)
		ns.db.iconAlpha = Stepped(value)
		ns.RefreshPinAppearance()
	end)
	Checkbox("minimap", O.minimap, O.hints.minimap, ns.defaults.minimap, function()
		return ns.db.minimap
	end, function(value)
		ns.db.minimap = value
		ns.ApplySettings()
	end)
	Checkbox("zoomedOut", O.zoomedOut, O.hints.zoomedOut, ns.defaults.zoomedOut, function()
		return ns.db.zoomedOut
	end, function(value)
		ns.db.zoomedOut = value
		ns.ApplySettings()
	end)

	Heading(layout, O.route)
	-- The two dropdowns change a setting as the commands do, and the chat says the same.
	Dropdown("routeMode", O.route, O.hints.route, ROUTES, { off = O.routeOff, skill = O.routeSkill, leather = O.routeLeather },
		function()
			return ns.db.routeMode
		end, ns.SetRouteMode)
	-- The leathers as the character reads their names: the client's, or the strings'.
	local leathers = { auto = O.leatherAuto }
	for tier in pairs(L.leather) do
		leathers[tier] = ns.LeatherName(tier)
	end
	Dropdown("routeLeather", O.leather, O.hints.leather, LEATHERS, leathers, function()
		return ns.db.routeLeather
	end, ns.SetLeather)

	Heading(layout, O.messages)
	Checkbox("announce", O.announce, O.hints.announce, ns.defaults.announce, function()
		return ns.db.announce
	end, function(value)
		ns.db.announce = value
	end)

	Settings.RegisterAddOnCategory(category)
	page = category:GetID()
end

-- Opens the game's options on the add-on's page. True once they are open; "combat" in combat,
-- where the client keeps an add-on from opening its windows; false, after saying why, on a
-- client whose window cannot be built.
function ns.OpenSettings()
	if not page and Available() then
		-- Not built at login, the client's window not being there yet: it may be now.
		Build()
	end
	if not page then
		ns.Print(L.noOptions)
		return false
	end
	if not ns.OutOfCombat() then
		return "combat"
	end
	-- Asked for twice, as other add-ons do: the first time in a session the client is still
	-- building its window, and the page asked for then is not the one it comes to.
	Settings.OpenToCategory(page)
	Settings.OpenToCategory(page)
	return true
end

-- The page is built as the character logs in, that it stand with the other add-ons' pages from
-- the first time the options are opened.
ns.On("PLAYER_LOGIN", function()
	if not page and Available() then
		Build()
	end
end)
