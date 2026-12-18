-- Sammy's Toolbox

local Toolbox = {}

function Toolbox.wait(reference_time, wait_time)
    reference_time = reference_time
    local time_diff  = now - reference_time
    return time_diff >= wait_time
end

function Toolbox.clamp(inp, min, max)
    return math.max(math.min(inp, max), min)
end

function Toolbox.random_between(range)
    return range[1] + math.random() * (range[2] - range[1])
end

function Toolbox.round(n, d)
    local mult = 10^(d or 0) -- If no d is provided, mult would be 1
    return math.floor(n * mult + 0.5) / mult
end


return Toolbox