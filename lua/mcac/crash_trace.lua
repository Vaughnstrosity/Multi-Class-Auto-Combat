--[[
mcac/crash_trace.lua -- last-step trace for crashes Lua cannot catch

"Abnormal exception thrown from coroutine!" comes from native code: MacroQuest
ends the script without saying where it was. While this trace is on, each step
and game command is written and flushed *before* it runs, so the last line of
the file is where the script stopped.

"> name" is entering a function, "< name" is coming back out of it.
--]]

local M = {}

local MAX_LINES = 50000 -- start the file over beyond this (a few MB)
local END_MARK = '-- trace ended'

-- runtime functions logged on the way in and out
local RUNTIME_FNS = {
    'setTarget', 'clearTarget', 'moveToward', 'moveTowardLoc', 'resolveTargetId', 'conditionMet',
    'castGem', 'fireAA', 'fireDisc', 'fireSkill', 'useClickie', 'tryMem',
    'processHealPriority', 'processDowntimeBuffing', 'checkAggroSwitch', 'checkStuck',
    'checkCombatStall', 'checkMeshIsolation', 'checkGemMemSync', 'decayZoneHazards',
    'syncStickAutoPause', 'observeTarget', 'pullerTick', 'findRoamTarget', 'chaseMA', 'idleReturn',
}
local MQ_FNS = { 'cmd', 'cmdf', 'delay', 'doevents' }

local st = { file = nil, path = nil, lines = 0, restore = {} }

function M.active() return st.file ~= nil end

function M.path() return st.path end

function M.mark(text)
    local f = st.file
    if not f then return end
    st.lines = st.lines + 1
    if st.lines > MAX_LINES then
        f:close()
        f = io.open(st.path, 'w')
        st.file, st.lines = f, 1
        if not f then return end
    end
    f:write(os.date('%H:%M:%S '), string.format('%.3f ', os.clock()), tostring(text), '\n')
    f:flush()
end

-- A short description of the first few arguments.
local function describe(...)
    local out = {}
    for i = 1, math.min(select('#', ...), 3) do
        local v = select(i, ...)
        if type(v) == 'table' then
            v = v.spell or v.name or '{}'
        elseif type(v) == 'function' then
            v = 'fn'
        end
        out[#out + 1] = tostring(v)
    end
    return table.concat(out, ', ')
end

local function returned(name, ...)
    M.mark('< ' .. name)
    return ...
end

local function wrap(tbl, key, label)
    local fn = tbl[key]
    if type(fn) ~= 'function' then return end
    local function traced(...)
        M.mark('> ' .. label .. '(' .. describe(...) .. ')')
        return returned(label, fn(...))
    end
    tbl[key] = traced
    st.restore[#st.restore + 1] = { tbl = tbl, key = key, fn = fn, traced = traced }
end

-- A trace with no end mark is from a run that crashed or was killed: keep it
-- under its own name so the next run does not overwrite it.
local function keepUnfinished(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local size = f:seek('end') or 0
    f:seek('set', math.max(0, size - 200))
    local tail = f:read('*a') or ''
    f:close()
    if size == 0 or tail:find(END_MARK, 1, true) then return nil end
    local kept = path:gsub('%.log$', '') .. '_crash_' .. os.date('%Y%m%d_%H%M%S') .. '.log'
    if os.rename(path, kept) then return kept end
    return nil
end

-- Returns ok, and the name an unfinished earlier trace was saved under.
function M.start(path, mq, runtime)
    if st.file then return true end
    local kept = keepUnfinished(path)
    local f = io.open(path, 'w')
    if not f then return false, kept end
    st.file, st.path, st.lines, st.restore = f, path, 0, {}
    for _, key in ipairs(MQ_FNS) do wrap(mq, key, 'mq.' .. key) end
    for _, key in ipairs(RUNTIME_FNS) do wrap(runtime, key, key) end
    M.mark('-- trace started')
    return true, kept
end

function M.stop()
    if not st.file then return end
    for _, r in ipairs(st.restore) do
        if r.tbl[r.key] == r.traced then r.tbl[r.key] = r.fn end
    end
    st.restore = {}
    M.mark(END_MARK)
    if st.file then st.file:close() end
    st.file = nil
end

return M
