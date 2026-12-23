StartState = Class{__includes = BaseState}

StartState["name"] = "start"

function StartState:init()
    -- TODO: Make a blinking text object in Toolbox
    self.blink = true -- Whether or not to render the blinking text
    self.counter = 0  -- Counter for controlling the blinking time

    -- 3/4 of a sec it's being rendered, 1/4 of a sec if it's not
    self.render_time = .75 -- Time spent being rendered
    self.blink_time = .25  -- Time spent not being rendered
end

function StartState:enter()
    scrolling = true -- Starts the bg scrolling both in the game's boot and after a player's defeat
end

function StartState:update(dt)
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') or love.mouse.wasPressed(1) then
        gStateMachine:change("countdown")
    end

    local threshold = self.blink and self.render_time or self.blink_time
    if self.counter >= threshold then
        self.counter = 0
        self.blink = not self.blink
    else
        self.counter = self.counter + dt
    end
end

function StartState:render()
    love.graphics.setFont(lg_flappy_font)
    love.graphics.printf("Flappy Snake", 0, 64, VIRTUAL_WIDTH, "center")

    -- TODO: Make it blink
    love.graphics.setFont(md_flappy_font)

    if self.blink then
        love.graphics.printf("PRESS ENTER", 0, 140, VIRTUAL_WIDTH, "center")
    end
end
