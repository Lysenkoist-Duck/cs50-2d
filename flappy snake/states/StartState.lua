StartState = Class{__includes = BaseState}

-- Flag for deciding whether or not to render blinking text
local f = true
local c = 0

function StartState:update(dt)
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') or love.mouse.wasPressed(1) then
        gStateMachine:change("countdown")
    end

    -- 3/4 of a sec it's being rendered, 1/4 of a sec if it's not
    if c >= .75 and f or c >= .25 and not f then
        c = 0
        f = not f
    else
        c = c + dt
    end
end

function StartState:render()
    love.graphics.setFont(lg_flappy_font)
    love.graphics.printf("Flappy Snake", 0, 64, VIRTUAL_WIDTH, "center")

    -- TODO: Make it blink
    love.graphics.setFont(md_flappy_font)

    if f then
        love.graphics.printf("PRESS ENTER", 0, 140, VIRTUAL_WIDTH, "center")
    end
end
