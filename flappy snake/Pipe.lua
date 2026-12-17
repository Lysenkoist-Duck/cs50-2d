-- Load the image externally and only once, and not per instantation(typo?)
local PIPE_IMAGE = love.graphics.newImage("imgs/pipe.png")

local PIPE_SCROLL = -60

PipePair = Class{}

function PipePair:init()
    self.x = VIRTUAL_WIDTH

    -- Random place halfway below the screen
    self.y = math.random(VIRTUAL_HEIGHT / 2, VIRTUAL_HEIGHT - 50) -- if it's too big it's close to the ground

    self.width = PIPE_IMAGE:getWidth()
end

function PipePair:update(dt)
    self.x = self.x + PIPE_SCROLL * dt
end

function PipePair:render()
    love.graphics.draw(PIPE_IMAGE, self.x, self.y)
end
