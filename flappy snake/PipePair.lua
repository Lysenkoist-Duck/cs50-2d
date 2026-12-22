PipePair = Class{}

function PipePair:init(y)
    -- Spawn the pipes after the right edge of the screen
    self.x = VIRTUAL_WIDTH + 32

    self.y = y

    local cur_gap = GAP_BASE + Toolbox.random(GAP_JITTER[1], GAP_JITTER[2])

    self.pipes = {
        ["upper"] = Pipe("upper", self.y),
        ["lower"] = Pipe("lower", self.y + PIPE_HEIGHT + cur_gap)
    }

    -- Removal flag
    self.remove = false
end

function PipePair:update(dt)
    if self.x > -PIPE_WIDTH then
        self.x = self.x - PIPE_SPEED * dt
        self.pipes["upper"].x = self.x
        self.pipes["lower"].x = self.x
    else
        self.remove = true
    end
end

function PipePair:render()
    for k, pipe in pairs(self.pipes) do
        pipe:render()
    end
end