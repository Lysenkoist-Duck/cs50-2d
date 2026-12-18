Pipe = Class{}

-- Load the image externally and only once, and not per instantation(typo?)
local PIPE_IMAGE = love.graphics.newImage("imgs/pipe.png")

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
