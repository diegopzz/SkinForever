-- The client's settings window for add-ons, as far as the add-on uses it: a page is registered
-- with its settings, each declared with how it is read and how it is written, and each with a
-- control of the client's own. WOW_STUB.options holds all of it in the order it was made. A test
-- changes a setting as the window's control does, with WOW_STUB.SetOption, which asks the
-- add-on's setter, as the client does.
local S = { categories = {}, settings = {}, rows = {}, controls = {}, opened = 0, lastOpened = nil }
WOW_STUB.options = S

Settings = { VarType = { Boolean = "boolean", Number = "number", String = "string" } }
-- The client's way of writing the value beside a slider.
MinimalSliderWithSteppersMixin = { Label = { Right = 1 } }

function Settings.RegisterVerticalLayoutCategory(name)
	local category = { ID = #S.categories + 1, name = name, rows = {} }
	function category:GetID() return self.ID end
	S.categories[#S.categories + 1] = category
	-- The rows of the page in order: headings, and controls as they are made.
	local layout = {}
	function layout:AddInitializer(initializer)
		category.rows[#category.rows + 1] = initializer
		S.rows[#S.rows + 1] = initializer
	end
	return category, layout
end

function Settings.RegisterAddOnCategory(category)
	S.addonCategory = category
end

function Settings.RegisterProxySetting(category, variable, kind, label, default, read, write)
	local setting = { variable = variable, kind = kind, label = label }
	function setting:GetValue() return read() end
	S.settings[variable] = { setting = setting, category = category, kind = kind, label = label, default = default, read = read, write = write }
	return setting
end

-- The client's own heading row.
function CreateSettingsListSectionHeaderInitializer(text)
	return { heading = text }
end

-- One control: a row of its page's, after the setting it shows.
local function Control(setting, kind, tooltip)
	local entry = S.settings[setting.variable]
	local control = { kind = kind, variable = setting.variable, label = entry.label, tooltip = tooltip }
	entry.category.rows[#entry.category.rows + 1] = control
	S.rows[#S.rows + 1] = control
	S.controls[#S.controls + 1] = control
	return control
end

function Settings.CreateCheckbox(category, setting, tooltip)
	return Control(setting, "checkbox", tooltip)
end

function Settings.CreateSliderOptions(low, high, step)
	return {
		min = low, max = high, step = step,
		SetLabelFormatter = function(self, place, formatter) self.formatter = formatter end,
	}
end

function Settings.CreateSlider(category, setting, options, tooltip)
	local control = Control(setting, "slider", tooltip)
	control.min, control.max, control.step, control.formatter = options.min, options.max, options.step, options.formatter
	return control
end

function Settings.CreateControlTextContainer()
	return {
		entries = {},
		Add = function(self, value, text, tooltip) self.entries[#self.entries + 1] = { value = value, text = text, tooltip = tooltip } end,
		GetData = function(self) return self.entries end,
	}
end

function Settings.CreateDropdown(category, setting, options, tooltip)
	local control = Control(setting, "dropdown", tooltip)
	control.choices = options
	-- The word the dropdown shows: that of the choice whose value is the setting's.
	function control:Text()
		for _, choice in ipairs(options()) do
			if choice.value == S.settings[setting.variable].read() then
				return choice.text
			end
		end
	end
	return control
end

function Settings.OpenToCategory(id)
	S.opened = S.opened + 1
	S.lastOpened = id
end

-- As the window's control changes a setting: the add-on's setter, asked with the new value.
function WOW_STUB.SetOption(variable, value)
	local entry = S.settings[variable] or error("no setting is registered as " .. tostring(variable))
	entry.write(value)
end
