-- ASHEN FRONT: عدو يطارد اللاعب ويطلق النار عند الرؤية
local NAME = self:get_name()
local KEY = 'hp_' .. NAME
local home = nil
local cd = 1.0 + hind.random() * 1.0
local dead, deadT = false, 0
local myRound = 0
local alert = false
local wob = hind.random() * 6.28

local function resetBot()
    dead, deadT, alert = false, 0, false
    hind.set(KEY, 100)
    self:set_position(home[1], home[2], home[3]); self:set_rotation(0, 0, 0)
end

function update(dt)
    if not home then local a, b, c = self:get_position(); home = {a, b, c}; hind.set(KEY, 100) end
    if hind.get('round', 0) ~= myRound then myRound = hind.get('round', 0); resetBot() end
    local hp = hind.get(KEY, 100)
    local x, y, z = self:get_position()

    if hp <= 0 then
        if not dead then dead = true; deadT = 0; self:set_rotation(-85, select(2, self:get_rotation()), 0); self:set_position(x, 0.25, z) end
        deadT = deadT + dt
        if deadT > 3 then self:set_position(x, -50, z) end   -- يختفي ومعه مصادمه
        return
    end

    local player = hind.find('Player')
    if not player then return end
    local px, py, pz = player:get_position()
    local dx, dz = px - x, pz - z
    local flat = math.sqrt(dx * dx + dz * dz)
    if flat < 0.01 then return end
    local state = hind.get('state', 0)

    if hind.get('shot_' .. NAME, 0) == 1 then hind.set('shot_' .. NAME, 0); alert = true end

    -- رؤية: شعاع من العين إلى صدر اللاعب
    local ex, ey, ez = x, y + 0.6, z
    local tx, ty, tz = px - ex, (py + 0.3) - ey, pz - ez
    local td = math.sqrt(tx * tx + ty * ty + tz * tz)
    local los = false
    if td < 60 then
        local h = hind.raycast(ex, ey, ez, tx / td, ty / td, tz / td, td)
        los = (h == nil) or (h.distance >= td - 0.6)
    end
    if los and td < 32 then alert = true end
    if state ~= 0 then alert = false end

    -- مواجهة اللاعب عند الانتباه
    if alert then
        self:set_rotation(0, math.deg(math.atan(-dx, -dz)), 0)
        local want = 8.0
        if flat > want then
            -- حركة مع تفادي الجدران
            local base = math.atan(dx, dz)
            local tries = {0, 0.8, -0.8, 1.6, -1.6}
            for i = 1, #tries do
                local a = base + tries[i]
                local mx, mz = math.sin(a), math.cos(a)
                local h = hind.raycast(x, y - 0.1, z, mx, 0, mz, 1.0)
                if h == nil then
                    local sp = 3.0 * dt
                    self:set_position(x + mx * sp, y, z + mz * sp); break
                end
            end
        else
            wob = wob + dt * 1.5
            local sx, sz = math.cos(wob) * 0.8 * dt, -math.sin(wob) * 0.8 * dt
            local h = hind.raycast(x, y - 0.1, z, sx, 0, sz, 0.8)
            if h == nil then self:set_position(x + sx, y, z + sz) end
        end
        -- إطلاق نار
        cd = cd - dt
        if cd <= 0 and los and td < 38 then
            cd = 0.9 + hind.random() * 0.9
            local chance = 0.6 - td * 0.011
            if hind.random() < chance then hind.set('dmg_player', hind.get('dmg_player', 0) + 7) end
        end
    end
end
