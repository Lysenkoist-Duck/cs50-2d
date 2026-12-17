Snake = Class{}

local GRAVITY = 980

function Snake:init()
    -- Load the snake img and assign its dimensions
    self.image = love.graphics.newImage("imgs/cobrinha_cabeça0.png")
    self.width = self.image:getWidth()
    self.height = self.image:getHeight()

    -- Place snake in the middle of the screen
    self.x = VIRTUAL_WIDTH / 2 - (self.width)
    self.y = VIRTUAL_HEIGHT / 2 - (self.height)

    -- Vertical Velocity
    self.dy = 0
end

function Snake:update(dt)
    -- TODO: Limit dy & y for performance reasons
    -- Apply gravity to vertical speed
    self.dy = self.dy + GRAVITY * dt

    -- TODO: Make its jump strength related to how long/hard the button was pressed
    --  Alternatively, make different buttons for different jumps
    -- Apply negative vertical acceleration on SPACE
    if love.keyboard.wasPressed('space') then
        self.dy = -300 -- TODO: Ponder wether deducting a value from dy wouldn't be more interesting sometimes at least
    end

    -- Apply vertical speed to vertical position
    self.y = self.y + self.dy * dt
end

function Snake:render()
    love.graphics.draw(self.image, self.x, self.y)
end