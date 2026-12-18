-- What this add-on gathers. The engine in src\ is shared by every gathering add-on and takes
-- the profession from here, from the strings in locales\ and from the tables in data\.
local ADDON, ns = ...

ns.profession = {
	skillLine = 182, -- Herbalism, as the skill list numbers it
	spell = 2366, -- Herbalism's first rank, for the icon the client gives it
	saved = "HerbForeverDB", -- the global the client saves the settings in
	link = "herbf", -- the first word of the add-on's own links in chat
	commands = { "/herbf", "/herbforever" }, -- the command, and the same at full length
}
