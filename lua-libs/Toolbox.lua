-- Sammy's Toolbox

love.math.setRandomSeed(os.time())

local Toolbox = {}

function Toolbox.clamp(inp, min, max)
    return math.max(math.min(inp, max), min)
end

function Toolbox.round(n, d)
    local mult = 10^(d or 0) -- If no d is provided, mult would be 1
    return math.floor(n * mult + 0.5) / mult
end

function Toolbox.random(min, max, d)
    -- Set d to something other than 0 to make floaties
    local r = min + love.math.random() * (max - min)
    if not d then
        d = 0
    end
    r = Toolbox.round(r, d)
    r = Toolbox.clamp(r, min, max)
    return r
end

function Toolbox.symmetric_random(v, d)
    return Toolbox.random(-v, v, d)
end

return Toolbox