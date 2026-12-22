-- Runs an original program (atmos 0.7/0.8 over pico-sdl, in Lua) with the
-- same script that the port runs with `PICO_ATM_*`: frames of a fixed length,
-- keys, mouse, screenshots, and random numbers from a fixed seed.
-- The program itself is not changed: only its environment `atmos.env.pico`
-- is replaced by this file (see `compare.sh`).
--
--      lua5.4 ref.lua <bin/atmos> <main.atm>

local bin = table.remove(arg, 1)
arg[0] = bin

local function env (name)
    local v = os.getenv(name)
    return v and v~="" and v or nil
end

-- "f:x,f:y" -> { [f]={x,y} }
local function script (name)
    local ret = {}
    for f, v in (env(name) or ""):gmatch("(%d+):([^,]+)") do
        f = tonumber(f)
        ret[f] = ret[f] or {}
        table.insert(ret[f], v)
    end
    return ret
end

local FRAMES, MS = env("PICO_ATM_FRAMES"):match("(%d+):(%d+)")
FRAMES, MS = tonumber(FRAMES), tonumber(MS)
local KEYS  = script "PICO_ATM_KEYS"
local MOUSE = script "PICO_ATM_MOUSE"
local SHOTS = script "PICO_ATM_SHOT"

-- the generator of the new `math.random` (xorshift32)
do
    local M32 = 0xFFFFFFFF
    local RNG
    function math.randomseed ()
        local x = (tonumber(env "SEED" or 1) + 0x9E3779B9) & M32
        x = x ~ (x >> 16)
        x = (x * 0x85EBCA6B) & M32
        x = x ~ (x >> 13)
        x = (x * 0xC2B2AE35) & M32
        x = x ~ (x >> 16)
        RNG = x
    end
    math.randomseed()
    function math.random (a, b)
        RNG = RNG ~ ((RNG << 13) & M32)
        RNG = RNG ~ (RNG >> 17)
        RNG = RNG ~ ((RNG << 5) & M32)
        local r = RNG / 4294967296.0
        if not a then
            return r
        elseif not b then
            a, b = 1, a
        end
        return a + math.floor(r * (b - a + 1))      -- [a,b], as in Lua
    end
end

package.preload["atmos.env.pico"] = function ()
    local atmos = require "atmos"
    local pico  = require "pico"

    -- In the new environment, a frame that starts with no timer pending (a
    -- screen that only waits for a key) counts no time: here, it counts the
    -- awaits of time that are pending.
    local run = require "atmos.run"
    local timers = 0
    local await = run.await
    function run.await (time, awt, ...)
        local tag = (type(awt)=='table' and awt.tag) or awt
        if type(awt)=='number' or tag=='clock' then
            timers = timers + 1
            local _ <close> = setmetatable({}, { __close=function ()
                timers = timers - 1
            end })
            local ret = table.pack(await(time, awt, ...))
            return table.unpack(ret, 1, ret.n)
        end
        return await(time, awt, ...)
    end

    local M = { now=0 }
    local frame = 0

    pico.init(true)
    pico.set.expert(true, 30)

    -- In pico-sdl 0.6, `h` of a text is the height of its line; from 0.7 on, it
    -- is the size of the font (about 15% larger), and so is it in Phaser.
    -- TEXT=font draws the texts of a 0.6 program as 0.7 does, such that the
    -- rest of the screen can be compared.
    if env "TEXT" == "font" then
        local text = pico.output.draw.text
        pico.output.draw.text = function (s, rect)
            if rect.w then
                return text(s, rect)
            end
            local scene = pico.get.scene()
            local h = rect.h
            if rect[1] == '%' then
                h = h * scene.dim.h
            elseif rect[1] == '#' then
                h = h * scene.tile.h
            end
            h = math.floor(h + 1e-6)
            if h <= 0 then
                return
            end
            local c = pico.get.pencil().color
            local key = table.concat({"text", h, c.r, c.g, c.b, tostring(s)}, "-")
            pico.layer.text('=', nil, key, h, tostring(s))
            pico.output.draw.layer(key, { rect[1], x=rect.x, y=rect.y, anchor=rect.anchor })
        end
    end

    function M.quit ()
        pico.init(false)
    end

    -- "dn:Arrow.Up" -> { tag="key.dn", key="Up" }
    local function key (s)
        local tp, k = s:match("^(%a+):(.+)$")
        k = k:gsub("^Arrow%.", "")
        if #k == 1 then
            k = k:upper()       -- as SDL_GetKeyName
        end
        return { tag="key."..tp, key=k, ctrl=false, shift=false, alt=false }
    end

    local left = false
    local function mouse (s)
        local tp, x, y = s:match("^(%a+):(%d+):(%d+)$")
        if tp ~= 'mv' then
            left = (tp == 'dn')
        end
        return {
            tag = (tp=='mv' and "mouse.motion") or ("mouse.button."..tp),
            '!', x=x+0.5, y=y+0.5, anchor={x=0.5,y=0.5},
            left=left, right=false, middle=false,
        }
    end

    function M.step ()
        frame = frame + 1
        local timed = (timers > 0)
        M.now = M.now + MS
        pico.input.event(0)         -- only pumps SDL
        for _, s in ipairs(KEYS[frame] or {}) do
            emit(key(s))
        end
        for _, s in ipairs(MOUSE[frame] or {}) do
            emit(mouse(s))
        end
        if timed then
            emit(MS * 1000)
        end
        pico.output.clear()
        emit('draw')
        pico.output.present()
        for _, s in ipairs(SHOTS[frame] or {}) do
            pico.output.screenshot("window", s)
        end
        return frame >= FRAMES
    end

    atmos.env(M)
    return M
end

assert(loadfile(bin))(table.unpack(arg))
