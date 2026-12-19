"""Compares a language's strings of an add-on with the English ones, key by key.

Usage: python -I check_strings.py <addon-folder> [<locale> ...]

With no locale named, every language the add-on has a file for is checked, other than English.
A language must have every key English has, in its own words or, for Mexican Spanish, in the
Spanish ones; it must have no key English has not; each of its strings must carry the English
string's placeholders, in the same order; and no sentence of it may be left in English. The
add-on's name and its command may be English, and what the file lists as left so on purpose. Nothing
is printed but what is wrong, and one line when all is well. Files the .toc names that are not
there yet are passed over, so one language can be checked while others are being written.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '_vendor'))
import lupa.lua51 as lua51  # noqa: E402

# What a language may leave to English: the add-on's name and its command.
SAME_ALLOWED = ('title', 'profession.command')

# What one add-on leaves to English in one language on purpose, with the reason:
# - Skin Forever, Italian: the game's own Italian table leaves the four ranks of Skinning
#   nameless, so the strings leave them to English too, as tools/check_game_names.py holds; and
#   "1 area" is Italian as it is English.
ON_PURPOSE = {'SkinForever': {'itIT': ('rank', 'find.areaOne')}}

# The keys a language lacks, the keys it has that English has not, its strings whose placeholders
# are not the English ones in the English order, and its sentences still in English.
DIFF = """function(mine, english, borrow, allowed)
	local missing, extra, wrong, same = {}, {}, {}, {}
	local function marks(text)
		local found = {}
		for mark in text:gmatch("%%[sd%%]") do found[#found + 1] = mark end
		return table.concat(found, " ")
	end
	local function permitted(here, allowed)
		for _, start in ipairs(allowed) do
			if here:sub(1, #start + 1) == "." .. start then
				return true
			end
		end
		return false
	end
	local function walk(mine, english, borrow, path)
		for key, value in pairs(english) do
			local own, here = rawget(mine, key), path .. "." .. key
			local other = type(borrow) == "table" and rawget(borrow, key) or nil
			if own == nil then
				if type(other) == type(value) then
					-- taken whole from the language next to it: from here on it must be all there
					if type(value) == "table" then walk(other, value, nil, here) end
				elseif not permitted(here, allowed) then
					missing[#missing + 1] = here
				end
			elseif type(value) == "table" then
				if type(own) ~= "table" then
					wrong[#wrong + 1] = here .. " is not a table"
				else
					walk(own, value, other, here)
				end
			elseif type(own) ~= "string" then
				wrong[#wrong + 1] = here .. " is not a string"
			elseif marks(own) ~= marks(value) then
				wrong[#wrong + 1] = here .. " has " .. marks(own) .. " where English has " .. marks(value)
			else
				-- a line of placeholders only is the same in every language, and so may one short word
				local words = (value:gsub("%%[sd%%]", ""))
				if own == value and #words >= 6 and words:find("%a") and (words:find("%s") or #words > 12) then
					if not permitted(here, allowed) then same[#same + 1] = here end
				end
			end
		end
		for key in pairs(mine) do
			if rawget(english, key) == nil then extra[#extra + 1] = path .. "." .. key end
		end
	end
	walk(mine, english, borrow, "")
	table.sort(missing)
	table.sort(extra)
	table.sort(wrong)
	table.sort(same)
	return missing, extra, wrong, same
end"""


def check(addon, locale):
    """What is wrong with `locale`'s strings in `addon`, as lines; nothing when all is well."""
    import run_tests
    problems = []
    try:
        lua = run_tests.session(addon, locale, False, (), stack=False, window=False, existing_only=True)
    except lua51.LuaError as error:
        return ['%s: does not load: %s' % (locale, error)]
    locales = lua.globals().NS.Locales
    if locales[locale] is None:
        return ['%s: has no table of its own' % locale]
    # A language may leave the add-on's name and its command to English, and what is on purpose.
    allowed = SAME_ALLOWED + ON_PURPOSE.get(run_tests.addon_name(addon), {}).get(locale, ())
    diff = lua.eval(DIFF)(locales[locale], locales.enUS, locales.esES if locale == 'esMX' else None, lua.table_from(list(allowed)))
    for kind, table in zip(('lacks', 'has and English has not', 'placeholders', 'left in English'), diff):
        # A Lua list is read by its numbers, from one.
        lines = [table[index] for index in range(1, len(table) + 1)]
        if lines:
            problems.append('%s %s: %s' % (locale, kind, ', '.join(lines)))
    return problems


def main(addon, *locales):
    sys.stdout.reconfigure(encoding='utf-8', errors='backslashreplace')
    # Run isolated, this file's folder is not on the path: the runner beside it is reached by name.
    sys.path.insert(0, HERE)
    import run_tests
    if not locales:
        locales = tuple(locale for locale in run_tests.locales_of(addon) if locale != 'enUS')
    problems = []
    for locale in locales:
        found = check(addon, locale)
        problems += found
        if not found:
            print('%s %s: every string is there, in its own words, with its placeholders in order' % (run_tests.addon_name(addon), locale))
    for problem in problems:
        print('  ERROR ' + problem)
    print('TOTAL PROBLEMS: %d' % len(problems))
    return 0 if not problems else 1


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:]) or 0)
