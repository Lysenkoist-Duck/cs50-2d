Pipe = Class{}

-- Load the image externally and only once, and not per instantation(typo?)
local PIPE_IMAGE = love.graphics.newImage("imgs/pipe.png")

-- Inverted scroll, aka the speed at which the pipe goes right to left
PIPE_SPEED = 60

-- Global pipe dimensions
PIPE_HEIGHT = PIPE_IMAGE:getHeight() -- 144
PIPE_WIDTH = PIPE_IMAGE:getWidth() -- 41

function Pipe:init(side, y)
    self.x = VIRTUAL_WIDTH
    self.y = y

    self.side = side
end

function Pipe:update(dt)

end

function Pipe:render()
    love.graphics.draw(
        PIPE_IMAGE,
        self.x,
        (self.side == "upper" and self.y + PIPE_HEIGHT or self.y),
        0,
        1,
        self.side == "upper" and -1 or 1
    )
end
