"""Smoke test: confirm the vendored Lua 5.1 runtime works from an isolated Python."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '_vendor'))
import lupa.lua51 as lua51
lua = lua51.LuaRuntime(unpack_returned_tuples=True)
print(lua.eval('_VERSION'))
print(lua.execute('return 7 / 2, 3 * 0.1 == 0.3, #"abc", select("#", 1, 2, 3)'))
# syntax that WoW's 5.1 client must reject
for label, code in (('integer division //', 'return 7 // 2'), ('bitwise or', 'return 1 | 2'),
                    ('goto', 'goto done ::done::'), ('table.unpack', 'return table.unpack({1}) exists')):
    try:
        lua.execute(code)
        print('ACCEPTED (bad):', label)
    except Exception as error:
        print('rejected (good):', label, '->', str(error).splitlines()[0][:70])
