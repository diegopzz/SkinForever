-- Scenario plumbing. Each scenario file adds tests; the runner calls RUN_TESTS last.
TESTS = {}
local failures = {}
local function say(line) PY_PRINT(line) end

local function check(condition, message)
	if not condition then
		error("CHECK FAILED: " .. tostring(message), 2)
	end
	return condition
end
CHECK = check

local function equal(actual, expected, message)
	if actual ~= expected then
		error(string.format("CHECK FAILED: %s (expected %s, got %s)", tostring(message), tostring(expected), tostring(actual)), 2)
	end
end
EQUAL = equal

local function test(name, body)
	TESTS[#TESTS + 1] = { name, body }
end
TEST = test

function RUN_TESTS()
	local passed, failed = 0, 0
	for _, entry in ipairs(TESTS) do
		local ok, err = xpcall(entry[2], function(e) return debug.traceback(tostring(e), 2) end)
		if ok then
			passed = passed + 1
			say("  PASS  " .. entry[1])
		else
			failed = failed + 1
			failures[#failures + 1] = entry[1]
			say("  FAIL  " .. entry[1])
			say("        " .. tostring(err):gsub("\n", "\n        "))
		end
	end
	say(string.format("%d passed, %d failed", passed, failed))
	return failed
end
