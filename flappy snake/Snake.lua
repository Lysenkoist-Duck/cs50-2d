Snake = Class{}

function Snake:init()
    -- Load the snake img and assign its dimensions
    self.image = love.graphics.newImage("imgs/cobrinha_cabeça0.png")
    self.width = self.image:getWidth() -- 28
    self.height = self.image:getHeight() -- 18

    -- Place snake in the middle of the screen
    self.x = VIRTUAL_WIDTH / 2 - (self.width / 2)
    self.y = VIRTUAL_HEIGHT / 2 - (self.height / 2)

    -- Vertical Velocity
    self.dy = 0
end

function Snake:collides(pipe)
    -- AABB with an offset of 2 to give some margin of error 
    if (self.x + 2) + (self.width - 2) >= pipe.x and self.x + 2 <= pipe.x + PIPE_WIDTH then
        if (self.y + 2) + (self.height - 2) >= pipe.y and self.y + 2 <= pipe.y + PIPE_HEIGHT then
            return true
        end
    end

    return false
end

function Snake:update(dt)
    -- TODO: Clamp dy & y for performance reasons
    -- Apply gravity to vertical speed
    self.dy = self.dy + GRAVITY * dt

    -- TODO: Improve jump mechanics
    -- TODO: Add flapping sounds for each jump perhaps

    -- TODO: Input config
    -- TODO: Decide wether to make its jump strength related to how long/hard the button was pressed, I could instead of track time make each frame in which the button as pressed deduct some amount from dy up to a limit and it'd only start deducting again after release and/or falling a bit
    --  Alternatively, make different buttons for different jumps
    -- Apply negative vertical acceleration on SPACE
    if love.keyboard.wasPressed('x') or love.keyboard.wasPressed('space') or love.mouse.wasPressed(2) then
        self.dy = -320
        gSounds["jump"]()
    elseif love.keyboard.wasPressed('z') or love.mouse.wasPressed(1) then
        self.dy = -160
        gSounds["lil_jump"]()
    -- TODO: Ponder wether deducting a value from dy wouldn't be more interesting sometimes at least

    -- TODO: Ponder about more interesting ways to tweak the gameplay, like cooldown for the different jumps, dashes, and other movement options, aside from power up and foods that give you more health and attach tails onto the snake
    end

    -- Apply vertical speed to vertical position
    self.y = self.y + self.dy * dt
end

function Snake:render()
    love.graphics.draw(self.image, self.x, self.y)
end