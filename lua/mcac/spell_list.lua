--[[
mcac/spell_list.lua -- spell list from the client's own spells_us.txt

The built-in list (config/mcac_data.lua) stops at level 65. The client file lists
every spell with its level for each of the 16 classes, so reading it gives any
server's real spells, new expansions included, with no file to publish.

Fields are '^' separated, 0-based: 0 id, 1 name, 83 goodEffect, 104-119 level
for War, Clr, Pal, Rng, Shd, Dru, Mnk, Brd, Rog, Shm, Nec, Wiz, Mag, Enc, Bst,
Ber (255 = the class cannot use it, 254 = an AA or item effect).
--]]

local M = {}

-- class index 1..16 -> the key MCAC's spell data uses
M.CLASS_KEYS = { 'War', 'Clr', 'Pal', 'Rng', 'SK', 'Dru', 'Mnk', 'Brd', 'Rog', 'Shm', 'Nec', 'Wiz', 'Mag', 'Enc', 'Bst', 'Ber' }

M.MAX_LEVEL = 125 -- 254 marks AA and item effects that cannot be memorized

local F_GOOD, F_LEVEL, LAST_FIELD = 83, 104, 119

-- Returns name, bene (1/0), levels ({ [classIndex] = level }) or nil.
function M.parseLine(line)
    local id, name, pos = line:match('^(%d+)%^([^%^]*)%^()')
    if not id or name == '' then return nil end
    local good, levels = 0, nil
    local field = 2
    local find = string.find
    while field <= LAST_FIELD do
        local nxt = find(line, '^', pos, true)
        local value = line:sub(pos, (nxt or 0) - 1)
        if not nxt then value = line:sub(pos) end
        if field == F_GOOD then
            good = (value == '1') and 1 or 0
        elseif field >= F_LEVEL then
            local lv = tonumber(value)
            if lv and lv >= 1 and lv <= M.MAX_LEVEL then
                levels = levels or {}
                levels[field - F_LEVEL + 1] = lv
            end
        end
        if not nxt then break end
        pos = nxt + 1
        field = field + 1
    end
    if not levels then return nil end
    return name, good, levels
end

function M.fileSize(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local size = f:seek('end')
    f:close()
    return size
end

-- Reads the file; returns { [classKey] = { {name, level, bene}, ... } } (lowest
-- level kept for a repeated name) or nil, error. `yield` is called now and then.
function M.build(path, yield)
    local f, err = io.open(path, 'r')
    if not f then return nil, err end
    local byClass, seen = {}, {}
    local n = 0
    for line in f:lines() do
        local name, good, levels = M.parseLine(line)
        if name then
            for ci, lv in pairs(levels) do
                local key = M.CLASS_KEYS[ci]
                if key then
                    local list = byClass[key]
                    if not list then list = {}; byClass[key] = list; seen[key] = {} end
                    local at = seen[key][name]
                    if not at then
                        list[#list + 1] = { name, lv, good }
                        seen[key][name] = #list
                    elseif lv < list[at][2] then
                        list[at][2] = lv
                    end
                end
            end
        end
        n = n + 1
        if yield and n % 2000 == 0 then yield() end
    end
    f:close()
    return byClass
end

function M.save(cachePath, size, byClass)
    local f = io.open(cachePath, 'w')
    if not f then return false end
    local out = { 'return {size=' .. tostring(size) .. ',classes={' }
    for key, list in pairs(byClass) do
        out[#out + 1] = string.format('[%q]={', key)
        for _, r in ipairs(list) do
            out[#out + 1] = string.format('{%q,%d,%d},', r[1], r[2], r[3])
        end
        out[#out + 1] = '},'
    end
    out[#out + 1] = '}}'
    f:write(table.concat(out, '\n'))
    f:close()
    return true
end

-- The saved list, if it was built from a file of this size.
function M.load(cachePath, size)
    local chunk = loadfile(cachePath)
    if not chunk then return nil end
    local ok, t = pcall(chunk)
    if ok and type(t) == 'table' and t.size == size and type(t.classes) == 'table' then return t.classes end
    return nil
end

-- Adds spells the built-in list lacks to dataSpells ({ [classKey] = rows }).
-- Rows are { name, level, bene }, kept in level then name order. Safe to repeat.
-- Returns the number added and the highest level in the list.
function M.merge(dataSpells, byClass)
    local added, maxLevel = 0, 65
    for key, list in pairs(byClass) do
        local rows = dataSpells[key]
        if not rows then rows = {}; dataSpells[key] = rows end
        local have = {}
        for _, r in ipairs(rows) do have[r[1]] = true end
        local grew = false
        for _, r in ipairs(list) do
            if r[2] > maxLevel then maxLevel = r[2] end
            if not have[r[1]] then
                rows[#rows + 1] = { r[1], r[2], r[3] }
                have[r[1]] = true
                added = added + 1
                grew = true
            end
        end
        if grew then
            -- Sort by level, then name. A Lua comparator costs ~10 VM
            -- instructions per comparison and MQ2Lua pauses a script every N
            -- instructions, so sorting tens of thousands of rows that way took
            -- seconds. Sorting plain string keys runs in C.
            local keyed, keys = {}, {}
            for i, r in ipairs(rows) do
                local k = string.format('%03d', r[2]) .. r[1]
                keyed[k] = r
                keys[i] = k
            end
            table.sort(keys)
            for i, k in ipairs(keys) do rows[i] = keyed[k] end
        end
    end
    return added, maxLevel
end

return M
