-- The engine's strings, English: what every gathering add-on says the same way. The add-on's
-- own file for this language is read first: it holds L.profession, the words of its profession,
-- and what is said of them.
local ADDON, ns = ...

local L = ns.Locales.enUS
local p = L.profession
local command = p.command

L.zonesUnresolved = "These zones are not on this client, so their patches are hidden: %s"
L.noLibrary = "The map library (HereBeDragons-Pins) did not load. Icons stay off until the add-on is re-installed."
-- Said on loading while the icons are switched off: the map is empty then, and
-- nothing else on it says why.
L.switchedOff = "The icons are switched off. Right-click the add-on's button on the map, or type |cff6ed1ff" .. command .. "|r show, and they are back."

L.levelUnknown = "?"
L.statusMissing = "not loaded"
L.gives = "Gives"
L.noLoot = "nothing on record"
L.needSkill = "%d more skill needed"
L.skillUp = {
	best = "Best skill-up",
	some = "Some skill-up",
	little = "Little or no skill-up",
}

L.spawns = "%d spawn points"
L.kindsHeading = "FOUND THERE"
L.clickKind = "Click one: where it lives"
L.moreKinds = "and %d more - left-click to see them all"
L.spotHint = "Left-click: details    Right-click: waypoint    Shift-right-click: share"
L.waypoint = "Waypoint"
L.waypointSet = "Waypoint set: %s (%d, %d)"
L.guideDone = "Route complete."
L.guideStopped = "Guidance stopped."
L.guideIdle = "No guided route is active."
L.guideWait = "Guidance is paused. Try again in a moment."
L.guideUsage = "Choose 3 to 12 stops."
L.waypointArrived = "Waypoint removed: you have arrived."
L.waypointUnavailable = "This client does not let add-ons set map waypoints."

L.discoveredSpot = "Found by the mouse"
L.showAll = "Show all (%d)"
L.showLess = "Show less"

-- What is said in chat about a place that is shared.
L.place = "%s (%d, %d)"

-- The add-on's button on the map: what it does, and what it says of a zone.
L.button = L.button or {}
L.button.click = "Click: the add-on's settings."
L.button.rightClick = "Right-click: map icons on or off."
L.button.off = "Switched off. Right-click: the icons on."
L.button.controlClick = "Ctrl-click: a waypoint to the nearest patch in your zone."
L.button.zoneAreas = "%s: %d of %d patches within your skill"

-- The add-on's page in the game's options: three parts, and what each setting does.
L.options = L.options or {}
L.options.map = "Map"
L.options.route = "Route"
L.options.messages = "Messages"
L.options.icons = "Icons on the map"
L.options.iconSize = "Icon size"
L.options.opacity = "Icon opacity"
L.options.minimap = "Icons on the minimap"
L.options.zoomedOut = "Also on continent and world maps"
L.options.routeOff = "Off"
L.options.routeSkill = "To raise your skill"
L.options.kindAuto = "Best available"
L.options.announce = "Say a zone's patches on entering it"
L.options.learn = "Remember the nodes the mouse finds"
L.options.hints = L.options.hints or {}
L.options.hints.icons = "One icon for each patch of the zone.\nThe ring's colour is the rank its nodes need:\npale for skill 1-49, green 50-124, blue 125-199, orange 200 and more.\nGrey is above your skill. Off, nothing is drawn\non the map or on the minimap."
L.options.hints.onlyWithin = "Hide the patches whose nodes need more skill than you have.\nOff, they are shown too, greyed out."
L.options.hints.iconSize = "How large the icons are, on the map and on the minimap."
L.options.hints.opacity = "How solid the icons are, on the map and on the minimap."
L.options.hints.minimap = "The patches of the zone you are in."
L.options.hints.zoomedOut = "On a continent's map and on the world map,\nthe same patches as small coloured dots."
L.options.hints.route = "A line on the map through the patches of a zone.\nTo raise your skill joins the hardest nodes you can gather.\nTo one kind joins the patches of that kind."
L.options.hints.kind = "The kind of node that a route follows when the route is To one kind.\nBest available is the kind that takes the most skill in the zone."
L.options.hints.announce = "One line in chat on entering a zone that has patches:\nhow many are within your skill, and what is found there."
L.options.hints.learn = "The game shows a node's name when the mouse is over it.\nWhere the map has no patch there, one is put there and kept,\nin every session after."
L.noOptions = "This client has no settings window for add-ons. The commands are:"
L.routeNone = "Nothing in this zone matches the current route."

L.find = L.find or {}
L.find.line = "%d. %s   %d%%   %s"
L.find.more = "... and %d more zones"
L.find.andMore = "and %d more"
L.find.zoneHeading = 'Zones with "%s" in their name: their patches, and how many are within your skill'
L.find.placeLine = "%d. %s   %s, %d within your skill"
L.find.patchOne = "1 patch"
L.find.patches = "%d patches"
L.find.showing = "Showing %s on the map."
L.find.locked = "None of the nodes that give it are within your skill yet, so all are counted here."
L.find.several = '%d items with "%s" in their name'
L.find.skillLine = "%d. %s   %s"
L.find.skillSome = " (%d at your level)"
L.find.beyond = "From skill %d on, also: %s in %s"
L.find.trainerNextSkill = "Your %s is %d. %s is learned; %s needs %d skill."
L.find.trainerNextLevel = "Your %s is %d. %s is learned; %s needs %d skill and level %d."
L.find.trainerAll = "Your %s is %d, and every rank is learned: no trainer has more to teach."
L.find.trainerHidden = "... and %d of the other side, not listed."
L.find.trainerLine = "%d. %s"

L.chat = L.chat or {}
L.chat.shown = "icons enabled."
L.chat.hidden = "icons disabled."
L.chat.mapShown = "Map icons on."
L.chat.mapHidden = "Map icons off. Nothing is drawn on the map or on the minimap."
L.chat.minimapOn = "Minimap icons on."
L.chat.minimapUnseen = "The minimap's icons are on, but the icons are off, so nothing is on the minimap. " .. command .. " map brings them back."
L.chat.minimapOff = "Minimap icons off."
L.chat.refreshed = "Refreshed."
L.chat.inCombat = "In combat the game keeps an add-on's windows closed, the map and the settings among them. Ask again after the fight."
L.chat.routeOff = "Route off."
L.chat.routeUnseen = "The route is on, but the icons are off, so nothing is drawn. " .. command .. " map brings them back."
L.chat.kindChosen = "Routes to one kind will follow %s."
L.chat.worldMapUnavailable = "The client would not say how its world map is laid out, so patches are shown on zone and continent maps only."
L.chat.errorsNone = "No errors on record."
L.chat.errorsCleared = "The error log is cleared."

L.zone = L.zone or {}
L.zone.entered = "%s: %d of %d patches within your skill"

L.status = L.status or {}
L.status.version = "Version %s, client locale %s"
L.status.skill = "Your %s skill: %d"
L.status.zones = "Zones: %d loaded with %d patches, %d not found on this client"
L.status.spots = "This map: %d of %d patches shown"
L.status.switches = "Icons on the map: %s   Icons on the minimap: %s   Dots on continent and world maps: %s"
L.status.on = "on"
L.status.off = "off"
L.status.libraries = "Libraries: %s"
L.status.discoveries = "Discoveries saved: %d"
L.status.errors = "Errors on record: %d, %d of them from this version. " .. command .. " errors reads them."

L.unknownCommand = "Unknown command. Type |cff6ed1ff" .. command .. "|r help for the list."
