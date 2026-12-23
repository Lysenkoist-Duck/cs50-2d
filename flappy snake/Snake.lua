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
    -- AABB with an offset of 2 to give a margin of error 
    if (self.x + 2) + (self.width - 4) >= pipe.x and self.x + 2 <= pipe.x + PIPE_WIDTH then
        if (self.y + 2) + (self.height - 4) >= pipe.y and self.y + 2 <= pipe.y + PIPE_HEIGHT then
            return true
        end
    end

    return false
end

function Snake:update(dt)
    -- TODO: Clamp dy & y for performance reasons
    -- Apply gravity to vertical speed
    self.dy = self.dy + GRAVITY * dt

    local base

    -- TODO: Add flapping sounds for each jump perhaps
    -- TODO: Input configuration
    -- Apply negative vertical acceleration on SPACE
    if love.keyboard.wasPressed('x') or love.keyboard.wasPressed('space') or love.mouse.wasPressed(2) then
        base = X_STR
    elseif love.keyboard.wasPressed('z') or love.mouse.wasPressed(1) then
        base = Z_STR
    end

    if base then
        local proximity = 1 - math.min(math.abs(self.dy) / RANGE, 1)
        proximity = math.max(proximity, MIN_FACTOR)
        self.dy = -base * proximity

        -- TODO: Adjust pitch by actual jump strength (effect dy?)
        gSounds[base == X_STR and "jump" or "lil_jump"]()
    end
    -- TODO: Add dashes, and other movement options, aside from power up and foods that give you more health and attach tails onto the snake

    -- Apply vertical speed to vertical position
    self.y = self.y + self.dy * dt
end

function Snake:render()
    love.graphics.draw(self.image, self.x, self.y)
end